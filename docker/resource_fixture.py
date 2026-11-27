"""Tiny synthetic annotations and quantifications, never production references."""
import hashlib
import json
from pathlib import Path


def create(base, source="LocalGENCODE"):
    base = Path(base)
    archive = base / "archive"
    archive.mkdir(parents=True, exist_ok=True)
    rows = []
    for gene, tx, start, end in [("geneA","tx1",1,1000), ("geneA","tx2",2001,2900), ("geneB","tx3",4001,4800)]:
        attr = f'gene_id "{gene}"; transcript_id "{tx}"; gene_name "{gene}"; gene_biotype "protein_coding"; transcript_biotype "protein_coding";'
        for kind in ("transcript", "exon"):
            rows.append(f"1\ttest\t{kind}\t{start}\t{end}\t.\t+\t.\t{attr}\n")
    content = "".join(rows).encode()
    (archive / "tiny.gtf").write_bytes(content)
    rec = dict(id="synthetic-v1", version="v1", filename="tiny.gtf", size=len(content),
               sha256=hashlib.sha256(content).hexdigest(), url="https://example.invalid/tiny.gtf",
               fasta_url="https://example.invalid/tiny.fa", license="CC0-1.0",
               attribution="TAFFISH synthetic software fixture; not research data",
               digest=hashlib.sha256(b"synthetic-salmon-index").hexdigest(),
               index_name="synthetic-index", source=source, organism="Homo sapiens",
               release="1", genome="synthetic", prepare_bytes=16*1024*1024)
    (base / "recipe.json").write_text(json.dumps(rec, indent=2)+"\n")
    for sample, counts in [("s1", (40,20,10)), ("s2", (60,30,4))]:
        quant = base / sample
        (quant / "aux_info").mkdir(parents=True, exist_ok=True)
        (quant / "quant.sf").write_text("Name\tLength\tEffectiveLength\tTPM\tNumReads\n" + "".join(
            f"tx{i}\t{length}\t{length-100}\t{tpm}\t{n}\n"
            for i,length,tpm,n in zip((1,2,3),(1000,900,800),(20,10,5),counts)))
        (quant / "aux_info/meta_info.json").write_text(json.dumps(dict(
            index_seq_hash=rec["digest"], index_name_hash=rec["digest"], salmon_version="1.10.3",
            num_bootstraps=0, num_gibbs_samples=0, num_processed=100, num_mapped=70,
            percent_mapped=70, library_types=["IU"])))
        (quant / "cmd_info.json").write_text(json.dumps({"libType":"A"}))
    (base / "samples.tsv").write_text("sample\tfile\tcondition\ns1\ts1/quant.sf\tcontrol\ns2\ts2/quant.sf\ttreated\n")
    return rec
