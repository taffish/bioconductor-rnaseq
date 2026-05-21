suppressPackageStartupMessages({
  library(optparse)
  library(ggplot2)
  library(matrixStats)
  source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
})

option_list <- list(
  make_option("--matrix", type = "character",
              help = "Expression matrix TSV/CSV with features in rows."),
  make_option("--metadata", type = "character", default = NULL,
              help = "Optional sample metadata table."),
  make_option("--outdir", type = "character",
              help = "Output directory."),
  make_option("--gene-column", type = "character", default = "gene_id",
              help = "Feature id column in --matrix [default %default]."),
  make_option("--sample-column", type = "character", default = "sample",
              help = "Sample id column in --metadata [default %default]."),
  make_option("--group-column", type = "character", default = NULL,
              help = "Metadata column used to color the PCA plot."),
  make_option("--top-var", type = "integer", default = 500,
              help = "Use the top N most variable features [default %default]."),
  make_option("--log2", action = "store_true", default = FALSE,
              help = "Transform matrix values with log2(x + 1) before PCA."),
  make_option("--scale", action = "store_true", default = FALSE,
              help = "Scale features before PCA."),
  make_option("--force", action = "store_true", default = FALSE,
              help = "Allow writing into a non-empty output directory.")
)

parser <- OptionParser(
  option_list = option_list,
  usage = "rnaseq-pca --matrix matrix.tsv --outdir out [options]",
  description = "PCA helper for RNA-seq expression matrices."
)
opt <- normalize_options(parse_args(parser))

if (is.null(opt$matrix) || is.null(opt$outdir)) {
  print_help(parser)
  quit(status = 2)
}

outdir <- prepare_outdir(opt$outdir, opt$force)
mat <- read_feature_matrix(opt$matrix, opt$gene_column)
if (isTRUE(opt$log2)) {
  mat <- log2(mat + 1)
}
if (ncol(mat) < 2 || nrow(mat) < 2) {
  stop("PCA needs at least two samples and two features", call. = FALSE)
}

metadata <- NULL
if (!is.null(opt$metadata)) {
  metadata <- read_metadata(opt$metadata, opt$sample_column)
  aligned <- align_matrix_and_metadata(mat, metadata, opt$sample_column)
  mat <- aligned$matrix
  metadata <- aligned$metadata
}

vars <- matrixStats::rowVars(mat)
names(vars) <- rownames(mat)
top_n <- min(opt$top_var, length(vars))
keep <- names(sort(vars, decreasing = TRUE))[seq_len(top_n)]
mat_top <- mat[keep, , drop = FALSE]

pca <- prcomp(t(mat_top), center = TRUE, scale. = isTRUE(opt$scale))
variance <- 100 * (pca$sdev^2 / sum(pca$sdev^2))
scores <- data.frame(
  sample = rownames(pca$x),
  PC1 = pca$x[, 1],
  PC2 = if (ncol(pca$x) >= 2) pca$x[, 2] else 0,
  check.names = FALSE
)
if (!is.null(metadata)) {
  scores <- merge(scores, metadata, by.x = "sample", by.y = opt$sample_column,
                  all.x = TRUE, sort = FALSE)
}

variance_df <- data.frame(
  PC = paste0("PC", seq_along(variance)),
  percent_variance = variance,
  check.names = FALSE
)

write_tsv(scores, file.path(outdir, "pca_scores.tsv"))
write_tsv(variance_df, file.path(outdir, "pca_variance.tsv"))
write_matrix_tsv(mat_top, file.path(outdir, "top_variable_matrix.tsv"),
                 row_name = opt$gene_column)

plot_df <- scores
color_mapping <- NULL
if (!is.null(opt$group_column) && opt$group_column %in% names(plot_df)) {
  color_mapping <- opt$group_column
}
if (!is.null(color_mapping)) {
  p <- ggplot(plot_df, aes(x = PC1, y = PC2, color = .data[[color_mapping]]))
} else {
  p <- ggplot(plot_df, aes(x = PC1, y = PC2))
}
p <- p +
  geom_point(size = 3) +
  labs(
    x = sprintf("PC1 (%.1f%%)", variance[1]),
    y = sprintf("PC2 (%.1f%%)", ifelse(length(variance) >= 2, variance[2], 0)),
    color = color_mapping
  ) +
  theme_bw(base_size = 12)
ggsave(file.path(outdir, "pca_plot.pdf"), p, width = 6, height = 4)

write_versions(outdir)
write_manifest(
  outdir,
  tool = "rnaseq-pca",
  inputs = list(matrix = opt$matrix, metadata = opt$metadata),
  outputs = list(
    pca_scores = "pca_scores.tsv",
    pca_variance = "pca_variance.tsv",
    pca_plot = "pca_plot.pdf",
    top_variable_matrix = "top_variable_matrix.tsv"
  ),
  parameters = list(
    gene_column = opt$gene_column,
    sample_column = opt$sample_column,
    group_column = opt$group_column,
    top_var = opt$top_var,
    log2 = opt$log2,
    scale = opt$scale
  )
)
write_session_info(outdir)
