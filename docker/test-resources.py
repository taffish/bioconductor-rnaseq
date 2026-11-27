"""Independent offline integration smoke of the public resource entry points."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
from resource_fixture import create


def run(args, success=True):
    p = subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(p.stdout, end="", flush=True)
    if (p.returncode == 0) != success:
        raise AssertionError((args, p.returncode))
    return p.stdout


with tempfile.TemporaryDirectory(prefix="rnaseq-resources-") as tmp:
    base = Path(tmp)
    rec = create(base)
    root = base / "library"
    args = ["rnaseq-resources", "--db-root", str(root), "--recipe", str(base / "recipe.json")]
    plan = json.loads(run(args + ["--dry-run"]))
    assert plan["resources"][0]["license"] == "CC0-1.0" and not root.exists()
    assert "network disabled" in run(args, False)
    run(args + ["--archive-dir", str(base / "archive")])
    before = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in (root / rec["id"]).iterdir()}
    assert "ALREADY_READY" in run(args)
    run(["rnaseq-resources", "--db-root", str(root), "--verify"])
    run(["rnaseq-tximeta", "--db-root", str(root), "--resource", rec["id"],
         "--samples", str(base / "samples.tsv"), "--outdir", str(base / "result")])
    run(["Rscript", "-e", "x<-readRDS(commandArgs(TRUE)[1]); stopifnot(inherits(x,'RangedSummarizedExperiment'),nrow(x)==3,ncol(x)==2,all(SummarizedExperiment::assay(x,'counts')[,1]==c(40,20,10))); cat('ANNOTATED_COUNTS_PASS\\n')", str(base / "result/tximeta.rds")])
    (root / "bad-old").mkdir()
    assert "ERROR" in run(args, False)
    assert "ERROR" in run(["rnaseq-resources", "--db-root", str(root), "--verify"], False)
    (root / "bad-old").rmdir()
    assert before == {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in (root / rec["id"]).iterdir()}
    print("RNASEQ_RESOURCE_SMOKE_PASS", flush=True)
