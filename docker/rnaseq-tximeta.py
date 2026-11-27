#!/usr/bin/env python3
"""Import Salmon results offline with an explicit, verified annotation member."""
import argparse
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
sys.path.insert(0, "/opt/bioconductor-rnaseq/share")
from resource_validation import SAFE, _open_file, digest, verify_fd, verify_root


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--db-root", type=Path, default=Path("/rnaseq-resources"),
                        help="prepared shared root (default: /rnaseq-resources)")
    parser.add_argument("--resource", required=True, help="explicit annotation member ID")
    parser.add_argument("--samples", type=Path, required=True,
                        help="TSV with sample and file columns; quant.sf paths relative to this TSV")
    parser.add_argument("--outdir", type=Path, required=True, help="new output directory; never overwritten")
    parser.add_argument("--gene-level", action="store_true", help="call upstream summarizeToGene (default: transcript-level)")
    args = parser.parse_args()
    if not SAFE.fullmatch(args.resource):
        parser.error("invalid resource ID")
    root = args.db_root.resolve(strict=True)
    verify_root(root)  # A selected good member never masks a damaged sibling.
    fd = os.open(root / args.resource, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        rec = verify_fd(fd, args.resource)
        with tempfile.TemporaryDirectory(prefix="rnaseq-tximeta-") as work:
            work = Path(work)
            with os.fdopen(_open_file("SHA256SUMS", fd), "r") as inp:
                sums = dict(line.rstrip("\n").split("  ", 1)[::-1] for line in inp)
            for name in ("annotation.sqlite", "recipe.json"):
                with os.fdopen(_open_file(name, fd), "rb") as inp, open(work / name, "xb") as out:
                    shutil.copyfileobj(inp, out, 1024 * 1024)
                if digest(work / name) != sums[name]:
                    raise ValueError("resource changed while making private cache snapshot")
            verify_fd(fd, args.resource, rec)
            env = dict(os.environ, R_USER_CONFIG_DIR=str(work / "config"),
                       XDG_CONFIG_HOME=str(work / "config"),
                       TXIMETA_HUB_CACHE=str(work / "bfc"))
            argv = ["Rscript", "/opt/bioconductor-rnaseq/R/tximeta_offline.R",
                    str(work), str(args.samples.resolve(strict=True)),
                    str(args.outdir.absolute()), "gene" if args.gene_level else "transcript"]
            child = None
            try:
                child = subprocess.Popen(argv, env=env, start_new_session=True)
                code = child.wait()
                if code:
                    raise SystemExit(code if code > 0 else 128 - code)
            finally:
                if child is not None and child.poll() is None:
                    os.killpg(child.pid, signal.SIGTERM)
                    try:
                        child.wait(timeout=10)
                    except subprocess.TimeoutExpired:
                        os.killpg(child.pid, signal.SIGKILL)
                        child.wait()
    finally:
        os.close(fd)


def interrupted(signum, _frame):
    raise SystemExit(128 + signum)


if __name__ == "__main__":
    for sig in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
        signal.signal(sig, interrupted)
    try:
        main()
    except (ValueError, OSError) as exc:
        print("RNASEQ_TXIMETA_ERROR " + str(exc), file=sys.stderr)
        sys.exit(2)
