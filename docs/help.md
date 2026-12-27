taf-bioconductor-rnaseq 3.24-r2
  R/Bioconductor statistics and offline annotation. Rscript is the default.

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
  taf-bioconductor-rnaseq-v3.24-r2 rnaseq-dexseq --gtf parts.gtf \
    --samples bam.tsv --contrast condition:B:A --gene G1 --outdir deu

Required inputs:
  DESeq2/PCA: matrix columns are sample names. Metadata has a sample column.
  DEXSeq requires GTF exons with gene_id and transcript_id and a TSV with
  sample, condition and file columns (BAM paths relative to the TSV).
  Use two groups with at least two independent samples each, unstranded
  single-end BAMs and matching sequence names. B:A means B relative to A.
  tximport: sample/file table plus tx_id/gene_id mapping.
  tximeta: keep Salmon quant.sf with aux_info/meta_info.json. Select a prepared
  member matching the index digest. Missing or invalid resources fail.

Resources:
  taf-bioconductor-rnaseq rnaseq-resources --help
  TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 taf-bioconductor-rnaseq rnaseq-resources \
    --db-root ./annotations --recipe reference.json --dry-run
  For setup use --archive-dir DIR or --allow-network (HTTPS) without --dry-run.
  Offline imports skip downloads, remote chromosome lengths and FASTA lookup.
  TAFFISH_RNASEQ_DB_PATH selects a host root mounted read-only at
  /rnaseq-resources. TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 disables discovery.
  rnaseq-resources --force may discard a resumable .partial even if setup fails.
  Back it up or omit --force. The flag never clears an install.active lock.
  Later failures leave earlier members installed. Use --verify with --db-root
  and check each ID. --verify takes precedence over --dry-run and recipes.

Key outputs:
  DESeq2: results.tsv, normalized_counts.tsv, vst_matrix.tsv, PCA/MA PDFs.
  tximport: counts.tsv, abundance.tsv, length.tsv, tximport.rds.
  PCA: pca_scores.tsv, pca_variance.tsv, top_variable_matrix.tsv, pca_plot.pdf.
  DEXSeq: parts.tsv (1-based, closed), counts.tsv, results.tsv with log2fold
  and BH padj, dexseq.rds and gene.pdf for the named gene.
  tximeta: tximeta.rds, assay TSVs, ranges.tsv, resource.json, sessionInfo.txt.

Output checks:
  Use a new --outdir. DESeq2, PCA and tximport can overwrite their own files
  with --force in separate steps. Unrelated files remain. rnaseq-tximeta and
  rnaseq-dexseq refuse existing output paths. Check for partial files on error.
  DEXSeq counts single-gene parts using Union, excluding reads that hit several
  parts. Use a gene with at least two counted parts. Retry in a new directory.
  With a nonparametric dispersion fit, DEXSeq 1.60.0 warns of log2(x+1)
  but uses log10(x+1) for display. Use results.tsv for log2fold and padj,
  and counts.tsv for raw counts. Do not infer effects from plot distances.
  rnaseq-deseq2 can warn yet exit 0 with -2147483648 as text for --min-count
  or --min-samples. Use small integers. Check run.manifest.json and result rows.
  rnaseq-tximport accepts --version as --ignore-tx-version and can write output.
  Query versions with rnaseq-runtime-info. Sparse alevin counts can fail before
  counts.tsv. Use the R API via Rscript for sparse input, --type none and
  --counts-from-abundance dtuScaledTPM. The helper lacks needed controls.

Rscript and quoting:
  A bare first name selects a command. Use Rscript and trusted inputs. Preserve
  inner shell quotes for spaces and metacharacters to prevent path splitting:
    taf-bioconductor-rnaseq Rscript '"my analysis.R"'
  Even when quoted, ~+~, ~n~ and ~t~ can run the wrong script or alter -e code.
  Long -e input (even across options) can lose code. Empty --encoding= or
  --gui= can consume -e. The GUI case may run stdin. Verify output on exit 0.
  Omit empty options. Use a script path free of the sequences or trusted stdin.
  Leading --args or --interactive can select stdin. --file= can override -.
  Choose one source. Limit stdin to finite input. See README for recovery.

More help:
  Append --help after the helper name.
    taf-bioconductor-rnaseq rnaseq-dexseq --help
  Use -- --help for Rscript help.
  https://github.com/taffish/bioconductor-rnaseq

Wrapper options:
  --help       Show this TAFFISH help.
  --version    Show the TAFFISH package version.
  --compile    Print the generated wrapper shell without running it.
  --           End wrapper options. Command mode still applies.
