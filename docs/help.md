taf-bioconductor-rnaseq 3.24-r4
  Rscript is the default. Use Docker, Podman or Apptainer on Linux.
Usage:
  taf-bioconductor-rnaseq Rscript --vanilla analysis.R
  taf-bioconductor-rnaseq rnaseq-runtime-info
  taf-bioconductor-rnaseq rnaseq-deseq2 --counts counts.tsv \
    --metadata samples.tsv --design '"~ condition"' \
    --contrast condition:treated:control --outdir deseq2
  taf-bioconductor-rnaseq rnaseq-tximport --samples quant_samples.tsv \
    --tx2gene tx2gene.tsv --type salmon --outdir tximport
  taf-bioconductor-rnaseq rnaseq-pca --matrix vst_matrix.tsv \
    --metadata samples.tsv --group-column condition --outdir pca
  taf-bioconductor-rnaseq rnaseq-tximeta --samples quant_samples.tsv \
    --resource reference-v1 --gene-level --outdir annotated
  taf-bioconductor-rnaseq-v3.24-r4 rnaseq-dexseq --gtf parts.gtf \
    --samples pair-samples.tsv --contrast condition:B:A --paired --outdir deu
  taf-bioconductor-rnaseq-v3.24-r4 rnaseq-dexseq --plot-from deu/dexseq.rds \
    --gene G2 --outdir plot
Inputs:
  DESeq2/PCA: matrix columns are sample names. Metadata has a sample column.
  DEXSeq requires GTF exons with gene_id and transcript_id and a TSV with
  sample, condition and file columns (BAM paths relative to the TSV).
  Use matching sequence names and two groups of at least two independent
  samples each. B:A compares B to A. Default single-end, --strand unstranded.
  Use --strand forward for the read or mate 1 strand, reverse for its opposite.
  --paired counts each complete proper primary pair once. It skips orphans,
  ambiguous pairs, same-strand and cross-sequence pairs. Check run.manifest.json.
  tximport: sample/file table plus tx_id/gene_id mapping.
  tximeta: keep Salmon quant.sf with aux_info/meta_info.json. Select a prepared
  member matching the index digest. Missing or invalid resources fail.
Native packages:
  Use Rscript for corto (example data omitted), GENIE3, GOplot and EBSeq.
  pathview can fetch missing XML/PNG or overwrite plots. Use authorized local
  files in kegg.dir and a fresh working directory. Check the return value
  and PNG. Too few nodes can skip output and still exit 0.
  STRINGdb may contact STRING. Set a known version and prefill input_directory.
  Check KEGG and example data rights. GENIE3 C code requests permission
  before distribution. Consult the original notices before sharing.
Resources:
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
  and BH padj, dexseq.rds and, with --gene, gene.pdf. Use only trusted RDS.
  Plot-only needs no BAM. If a combined plot fails, check the saved statistics
  and retry --plot-from under a new path for gene.pdf alone.
  tximeta: tximeta.rds, assay TSVs, ranges.tsv, resource.json, sessionInfo.txt.
Output checks:
  Use a new --outdir. DESeq2, PCA and tximport can overwrite their own files
  with --force in separate steps. Unrelated files remain. rnaseq-tximeta and
  rnaseq-dexseq refuse existing output paths. Check for partial files on error.
  DEXSeq Union skips units hitting multiple parts. Use an exact gene ID with
  at least two counted parts. Omit --gene to run statistics alone.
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
  A bare first name selects a command. Keep inner quotes for ordinary spaces.
    taf-bioconductor-rnaseq Rscript '"my analysis.R"'
  TAFFISH 0.13.0 joins shell text. With Rscript -e or default -e, even quoted
  <- or ; can trigger bash <<EOF. The host can expand $x in d$x despite inner
  single quotes, changing results on exit 0. Check --compile and actual output.
  Use only trusted inputs. Prefer scripts. Use Rscript - with finite stdin on a
  direct command. A heredoc takes over stdin. Choose one source.
  Avoid ~+~, ~n~ and ~t~ in paths or -e code. R can run the wrong script
  or alter code. Long -e input can lose code even across options. Omit empty
  --encoding= or --gui= values. Both can consume -e. The GUI case, leading
  --args or --interactive may run stdin. --file= can override -. See README.
Help and wrapper options:
  Append --help after a helper. Use -- --help for Rscript.
  --help shows this text. --version reports the wrapper version.
  --compile prints the generated shell. -- ends wrapper options only.
  https://github.com/taffish/bioconductor-rnaseq
