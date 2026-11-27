taf-bioconductor-rnaseq 3.24-r1

Purpose:
  Run R/Bioconductor RNA-seq statistics and explicit offline annotation.
  The default command is Rscript; helpers also run in command mode.

Usage:
  taf-bioconductor-rnaseq Rscript analysis.R
  taf-bioconductor-rnaseq -- --help
  taf-bioconductor-rnaseq rnaseq-runtime-info

Common tasks:
  taf-bioconductor-rnaseq rnaseq-deseq2 --counts counts.tsv \
    --metadata samples.tsv --design '"~ condition"' \
    --contrast condition:treated:control --outdir deseq2
  taf-bioconductor-rnaseq rnaseq-tximport --samples quant_samples.tsv \
    --tx2gene tx2gene.tsv --type salmon --outdir tximport
  taf-bioconductor-rnaseq rnaseq-pca --matrix vst_matrix.tsv \
    --metadata samples.tsv --group-column condition --outdir pca
  taf-bioconductor-rnaseq rnaseq-tximeta --samples quant_samples.tsv \
    --resource reference-v1 --gene-level --outdir annotated

Required inputs:
  DESeq2/PCA: matrix columns are sample names; metadata has a sample column.
  tximport: sample/file table plus tx_id/gene_id mapping.
  tximeta: Salmon quant.sf with aux_info/meta_info.json and a prepared
  annotation member matching the Salmon index digest. Select it explicitly.

Resources:
  taf-bioconductor-rnaseq rnaseq-resources --help
  TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 taf-bioconductor-rnaseq rnaseq-resources \
    --db-root ./annotations --recipe reference.json --dry-run
  Setup is explicit; add --archive-dir DIR for local files or --allow-network
  for the fixed HTTPS source. No automatic download occurs during offline import.
  TAFFISH_RNASEQ_DB_PATH selects a prepared host root, mounted read-only at
  /rnaseq-resources. TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 disables discovery for setup
  or manual binds. See README for personal/site installation and recipe fields.

Key outputs:
  DESeq2: results.tsv, normalized_counts.tsv, vst_matrix.tsv, PCA/MA PDFs.
  tximport: counts.tsv, abundance.tsv, length.tsv, tximport.rds.
  PCA: pca_scores.tsv, pca_variance.tsv, top_variable_matrix.tsv, pca_plot.pdf.
  tximeta: tximeta.rds, assay TSVs, ranges.tsv, resource.json, sessionInfo.txt.

Immediate notes:
  Use a new --outdir. The first three helpers allow --force to overwrite their
  own output names (not transactionally); unrelated files are not deleted.
  rnaseq-tximeta never overwrites an existing output path.
  A crash lock needs inspection; --force never removes install.active.
  Keep quant.sf and its aux_info directory together. Missing/bad resources fail.
  Offline annotation skips remote chromosome-length lookup; no FASTA is fetched.
  For spaces or shell metacharacters, preserve quoting for the generated shell:
    taf-bioconductor-rnaseq Rscript '"my analysis.R"'
  Programs and inputs must be trusted; this is not a shell sandbox.

More help:
  taf-bioconductor-rnaseq rnaseq-deseq2 --help
  taf-bioconductor-rnaseq rnaseq-tximport --help
  taf-bioconductor-rnaseq rnaseq-pca --help
  taf-bioconductor-rnaseq rnaseq-tximeta --help
  https://github.com/taffish/bioconductor-rnaseq

Wrapper options:
  --help       Show this TAFFISH help.
  --version    Show the TAFFISH package version.
  --compile    Print the generated wrapper shell without running it.
  --           End wrapper options; pass the rest to Rscript.
