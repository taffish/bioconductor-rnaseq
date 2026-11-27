suppressPackageStartupMessages({
  library(optparse)
  library(tximport)
  source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
})

option_list <- list(
  make_option("--samples", type = "character",
              help = "Sample table with sample ids and quantification files."),
  make_option("--tx2gene", type = "character",
              help = "Transcript-to-gene table."),
  make_option("--outdir", type = "character",
              help = "Output directory."),
  make_option("--type", type = "character", default = "salmon",
              help = "Quantifier type for tximport [default %default]."),
  make_option("--sample-column", type = "character", default = "sample",
              help = "Sample id column in --samples [default %default]."),
  make_option("--file-column", type = "character", default = "file",
              help = "Quantification file column in --samples [default %default]."),
  make_option("--tx-column", type = "character", default = "tx_id",
              help = "Transcript id column in --tx2gene [default %default]."),
  make_option("--gene-column", type = "character", default = "gene_id",
              help = "Gene id column in --tx2gene [default %default]."),
  make_option("--counts-from-abundance", type = "character", default = "no",
              help = "tximport countsFromAbundance value [default %default]."),
  make_option("--ignore-tx-version", action = "store_true", default = FALSE,
              help = "Ignore transcript version suffixes."),
  make_option("--force", action = "store_true", default = FALSE,
              help = "Allow writing into a non-empty output directory.")
)

parser <- OptionParser(
  option_list = option_list,
  usage = "rnaseq-tximport --samples samples.tsv --tx2gene tx2gene.tsv --outdir out [options]",
  description = "tximport helper for RNA-seq transcript quantification files."
)
opt <- normalize_options(parse_args(parser))

if (is.null(opt$samples) || is.null(opt$tx2gene) || is.null(opt$outdir)) {
  print_help(parser)
  quit(status = 2)
}

outdir <- prepare_outdir(opt$outdir, opt$force)
samples <- read_table_auto(opt$samples)
if (!opt$sample_column %in% names(samples)) {
  stop("--samples is missing sample column: ", opt$sample_column, call. = FALSE)
}
if (!opt$file_column %in% names(samples)) {
  stop("--samples is missing file column: ", opt$file_column, call. = FALSE)
}
samples[[opt$sample_column]] <- as.character(samples[[opt$sample_column]])
if (anyDuplicated(samples[[opt$sample_column]])) {
  stop("sample ids are duplicated", call. = FALSE)
}
sample_base <- dirname(normalizePath(opt$samples, mustWork = TRUE))
files <- resolve_relative_paths(as.character(samples[[opt$file_column]]), sample_base)
missing_files <- files[!file.exists(files)]
if (length(missing_files)) {
  stop("quantification files do not exist: ",
       paste(missing_files, collapse = ", "), call. = FALSE)
}
names(files) <- samples[[opt$sample_column]]

tx2gene <- read_table_auto(opt$tx2gene)
if (!all(c(opt$tx_column, opt$gene_column) %in% names(tx2gene))) {
  if (ncol(tx2gene) < 2) {
    stop("--tx2gene needs transcript and gene columns", call. = FALSE)
  }
  tx2gene <- tx2gene[, seq_len(2), drop = FALSE]
  names(tx2gene) <- c(opt$tx_column, opt$gene_column)
}
tx2gene <- tx2gene[, c(opt$tx_column, opt$gene_column), drop = FALSE]

txi <- tximport::tximport(
  files,
  type = opt$type,
  tx2gene = tx2gene,
  countsFromAbundance = opt$counts_from_abundance,
  ignoreTxVersion = opt$ignore_tx_version
)

write_matrix_tsv(txi$counts, file.path(outdir, "counts.tsv"), row_name = opt$gene_column)
write_matrix_tsv(txi$abundance, file.path(outdir, "abundance.tsv"), row_name = opt$gene_column)
write_matrix_tsv(txi$length, file.path(outdir, "length.tsv"), row_name = opt$gene_column)
saveRDS(txi, file.path(outdir, "tximport.rds"))
resolved_samples <- samples
resolved_samples[[opt$file_column]] <- unname(files)
write_tsv(resolved_samples, file.path(outdir, "samples.resolved.tsv"))

write_versions(outdir, "tximport")
write_manifest(
  outdir,
  tool = "rnaseq-tximport",
  inputs = list(samples = opt$samples, tx2gene = opt$tx2gene, files = unname(files)),
  outputs = list(
    counts = "counts.tsv",
    abundance = "abundance.tsv",
    length = "length.tsv",
    tximport_rds = "tximport.rds",
    samples_resolved = "samples.resolved.tsv"
  ),
  parameters = list(
    type = opt$type,
    sample_column = opt$sample_column,
    file_column = opt$file_column,
    tx_column = opt$tx_column,
    gene_column = opt$gene_column,
    counts_from_abundance = opt$counts_from_abundance,
    ignore_tx_version = opt$ignore_tx_version
  )
)
write_session_info(outdir)
