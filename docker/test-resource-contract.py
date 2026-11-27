"""Real installer interruption, recovery and identity tests on synthetic inputs."""
import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import selectors
import signal
import subprocess
from resource_fixture import create

p = argparse.ArgumentParser()
p.add_argument("root", type=Path)
a = p.parse_args()
a.root.mkdir(parents=True, exist_ok=False)
base = a.root.resolve()
rec = create(base)
recipe = base / "recipe.json"
source = base / "archive"
rows = []


def snapshot(root):
    return {str(p.relative_to(root)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in root.rglob("*") if p.is_file() and not p.is_symlink()}


def args(root, offline=True):
    return ["rnaseq-resources", "--db-root", str(root), "--recipe", str(recipe)] + (
        ["--archive-dir", str(source)] if offline else [])


def run(label, command, success=True, marker=None):
    proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          text=True, timeout=300)
    (base / (label + ".log")).write_text(proc.stdout)
    good = (proc.returncode == 0) == success and (marker is None or marker in proc.stdout)
    rows.append(dict(label=label, argv=command, exit=proc.returncode, passed=good))
    (base / "receipt.json").write_text(json.dumps(rows, indent=2)+"\n")
    print(label, "PASS" if good else "FAIL", proc.returncode, flush=True)
    if not good:
        raise AssertionError(proc.stdout[-10000:])
    return proc.stdout


old_root = base / "old"
run("install", args(old_root))
old = snapshot(old_root)
cache = base / ".old.bioconductor-rnaseq-cache"
(cache / ".stage-previous").mkdir()
(cache / ".stage-previous/keep").write_text("KEEP OLD RECOVERY\n")
run("idempotent", args(old_root), marker="ALREADY_READY")
assert old == snapshot(old_root)
assert all(p.stat().st_mode & 0o777 == (0o755 if p.is_dir() else 0o644)
           for p in old_root.rglob("*"))

for stage, sig in (("locked", signal.SIGINT), ("staging", signal.SIGTERM)):
    other = dict(rec, id="new-"+stage)
    recipe.write_text(json.dumps(other))
    log = base / ("interrupt-"+stage+".log")
    proc = subprocess.Popen(args(old_root), stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            bufsize=0)
    output = []
    with selectors.DefaultSelector() as selector:
        selector.register(proc.stdout, selectors.EVENT_READ)
        try:
            while True:
                if not selector.select(60):
                    raise AssertionError("installer progress timeout")
                line = os.read(proc.stdout.fileno(), 65536).decode("utf-8", errors="replace")
                if not line:
                    raise AssertionError("installer exited before interrupt stage: " + "".join(output))
                output.append(line)
                if "RESOURCE_STAGE " + stage in "".join(output):
                    if stage == "locked":
                        proc.send_signal(signal.SIGSTOP)
                        try:
                            run("concurrent-install-refused", args(old_root), False, "lock is held")
                        finally:
                            proc.send_signal(signal.SIGCONT)
                    proc.send_signal(sig)
                    break
            rest, _ = proc.communicate(timeout=30)
            output.append(rest.decode("utf-8", errors="replace"))
        finally:
            if proc.poll() is None:
                proc.kill(); proc.wait()
    log.write_text("".join(output))
    assert proc.returncode == 128 + sig, (stage, proc.returncode, output)
    assert not (old_root / other["id"]).exists()
    assert sorted(x.name for x in cache.glob(".stage-*")) == [".stage-previous"]
    assert not (cache / "install.active").exists()
    assert old == {k:v for k,v in snapshot(old_root).items() if k.startswith("synthetic-v1/")}
    rows.append(dict(label="interrupt-"+stage, exit=proc.returncode, passed=True))
    run("recover-"+stage, args(old_root))
    run("idem-"+stage, args(old_root), marker="ALREADY_READY")
    assert (cache / ".stage-previous/keep").read_text() == "KEEP OLD RECOVERY\n"

recipe.write_text(json.dumps(rec))
for kind in ("zero", "complete", "bad", "locked", "symlink"):
    root = base / ("case-" + kind)
    c = base / ("." + root.name + ".bioconductor-rnaseq-cache")
    c.mkdir(mode=0o700)
    partial = c / (rec["sha256"] + ".partial")
    original = source / rec["filename"]
    if kind == "zero":
        partial.touch()
    elif kind == "complete":
        partial.write_bytes(original.read_bytes())
    elif kind == "bad":
        partial.write_bytes(b"X" * rec["size"])
        run("bad-partial-refused", args(root), False, "invalid completed partial")
    elif kind == "symlink":
        partial.symlink_to(original)
        run("symlink-partial-refused", args(root)+["--force"], False, "unsafe cache entry")
        assert partial.is_symlink() and hashlib.sha256(original.read_bytes()).hexdigest() == rec["sha256"]
        continue
    elif kind == "locked":
        claim = c / "install.active"
        claim.write_text("retained crash diagnostic\n")
        run("stale-claim-refused", args(root)+["--force"], False, "lock is held")
        assert claim.read_text() == "retained crash diagnostic\n"
        # Explicitly move the synthetic crash claim; the helper never reclaims it.
        claim.rename(c / "previous-install.active")
    run("recover-"+kind, args(root, offline=kind != "complete") + (["--force"] if kind == "bad" else []))
    run("idem-"+kind, args(root), marker="ALREADY_READY")
    assert not list(c.glob(".stage-*"))
    assert not (c / "install.active").exists()

alias = base / "alias"
alias.symlink_to(old_root, target_is_directory=True)
run("valid-root-link", args(alias), marker="ALREADY_READY")
dangling = base / "dangling"
dangling.symlink_to(base / "absent")
run("dangling-root", args(dangling), False, "symlink")
run("dangling-parent", args(dangling / "child"), False, "symlink")
assert dangling.is_symlink() and not dangling.exists()
for kind in ("empty", "symlink", "bad-ready", "extra-file"):
    saved = snapshot(old_root)
    sibling = old_root / "unselected"
    if kind == "empty": sibling.mkdir()
    elif kind == "symlink": sibling.symlink_to(base / "outside")
    elif kind == "bad-ready":
        ready = old_root / rec["id"] / "READY"
        original_ready = ready.read_bytes(); ready.write_text("corrupt\n")
    else:
        (old_root / rec["id"] / "foreign").write_text("KEEP FOREIGN\n")
    run("bad-root-"+kind, args(old_root)+["--force"], False)
    run("verify-bad-"+kind, ["rnaseq-resources","--db-root",str(old_root),"--verify"], False)
    if kind == "empty": sibling.rmdir()
    elif kind == "symlink": sibling.unlink()
    elif kind == "bad-ready": ready.write_bytes(original_ready)
    else:
        assert (old_root / rec["id"] / "foreign").read_text() == "KEEP FOREIGN\n"
        (old_root / rec["id"] / "foreign").unlink()
    assert saved == snapshot(old_root)
run("final-verify", ["rnaseq-resources","--db-root",str(old_root),"--verify"])
assert old == {k:v for k,v in snapshot(old_root).items() if k.startswith("synthetic-v1/")}
print("RNASEQ_RESOURCE_CONTRACT_PASS", len(rows), flush=True)
