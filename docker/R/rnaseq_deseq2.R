suppressPackageStartupMessages({
  library(optparse)
  library(DESeq2)
  library(ggplot2)
  source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
})

option_list <- list(
  make_option("--counts", type = "character",
              help = "Raw gene count matrix with genes in rows."),
  make_option("--metadata", type = "character",
              help = "Sample metadata table."),
  make_option("--outdir", type = "character",
              help = "Output directory."),
  make_option("--design", type = "character", default = "~ condition",
              help = "DESeq2 design formula [default %default]."),
  make_option("--contrast", type = "character", default = NULL,
              help = "DESeq2 contrast as factor:numerator:denominator."),
  make_option("--coef", type = "character", default = NULL,
              help = "DESeq2 coefficient name for results/shrinkage."),
  make_option("--sample-column", type = "character", default = "sample",
              help = "Sample id column in metadata [default %default]."),
  make_option("--gene-column", type = "character", default = "gene_id",
              help = "Feature id column in counts [default %default]."),
  make_option("--fit-type", type = "character", default = "parametric",
              help = "DESeq2 fitType [default %default]."),
  make_option("--min-count", type = "integer", default = 1,
              help = "Minimum count threshold for prefiltering [default %default]."),
  make_option("--min-samples", type = "integer", default = 2,
              help = "Minimum samples meeting --min-count [default %default]."),
  make_option("--lfc-shrink", type = "character", default = "none",
              help = "none, ashr, or apeglm [default %default]."),
  make_option("--color-column", type = "character", default = NULL,
              help = "Metadata column used to color PCA plot."),
  make_option("--force", action = "store_true", default = FALSE,
              help = "Allow writing into a non-empty output directory.")
)

parser <- OptionParser(
  option_list = option_list,
  usage = "rnaseq-deseq2 --counts counts.tsv --metadata samples.tsv --outdir out [options]",
  description = "DESeq2 differential expression helper for RNA-seq count matrices."
)
opt <- normalize_options(parse_args(parser))

if (is.null(opt$counts) || is.null(opt$metadata) || is.null(opt$outdir)) {
  print_help(parser)
  quit(status = 2)
}

parse_contrast <- function(x) {
  if (is.null(x)) {
    return(NULL)
  }
  parts <- strsplit(x, ":", fixed = TRUE)[[1]]
  if (length(parts) != 3 || any(!nzchar(parts))) {
    stop("--contrast must look like factor:numerator:denominator",
         call. = FALSE)
  }
  parts
}

outdir <- prepare_outdir(opt$outdir, opt$force)
count_mat <- read_feature_matrix(opt$counts, opt$gene_column)
count_mat <- round(count_mat)
metadata <- read_metadata(opt$metadata, opt$sample_column)
aligned <- align_matrix_and_metadata(count_mat, metadata, opt$sample_column)
count_mat <- aligned$matrix
metadata <- aligned$metadata

dds <- DESeq2::DESeqDataSetFromMatrix(
  countData = count_mat,
  colData = metadata,
  design = as.formula(opt$design)
)

keep <- rowSums(DESeq2::counts(dds) >= opt$min_count) >= opt$min_samples
if (sum(keep) >= 2) {
  dds <- dds[keep, ]
} else {
  warning("prefilter retained fewer than two genes; using all genes")
}

dds <- DESeq2::DESeq(dds, fitType = opt$fit_type, quiet = TRUE)
contrast <- parse_contrast(opt$contrast)

if (!is.null(opt$coef)) {
  res <- DESeq2::results(dds, name = opt$coef)
} else if (!is.null(contrast)) {
  res <- DESeq2::results(dds, contrast = contrast)
} else {
  res <- DESeq2::results(dds)
}

if (!identical(opt$lfc_shrink, "none")) {
  if (!opt$lfc_shrink %in% c("ashr", "apeglm")) {
    stop("--lfc-shrink must be one of none, ashr, apeglm", call. = FALSE)
  }
  if (identical(opt$lfc_shrink, "ashr")) {
    if (!requireNamespace("ashr", quietly = TRUE)) {
      stop("ashr is not installed", call. = FALSE)
    }
    if (!is.null(opt$coef)) {
      res <- DESeq2::lfcShrink(dds, coef = opt$coef, res = res, type = "ashr")
    } else if (!is.null(contrast)) {
      res <- DESeq2::lfcShrink(dds, contrast = contrast, res = res, type = "ashr")
    } else {
      res <- DESeq2::lfcShrink(dds, res = res, type = "ashr")
    }
  }
  if (identical(opt$lfc_shrink, "apeglm")) {
    if (!requireNamespace("apeglm", quietly = TRUE)) {
      stop("apeglm is not installed", call. = FALSE)
    }
    if (is.null(opt$coef)) {
      stop("apeglm shrinkage requires --coef with a DESeq2 resultsNames(dds) value",
           call. = FALSE)
    }
    res <- DESeq2::lfcShrink(dds, coef = opt$coef, res = res, type = "apeglm")
  }
}

res_df <- data.frame(
  gene_id = rownames(res),
  as.data.frame(res),
  check.names = FALSE
)
if ("padj" %in% names(res_df)) {
  res_df <- res_df[order(is.na(res_df$padj), res_df$padj), , drop = FALSE]
}
write_tsv(res_df, file.path(outdir, "results.tsv"))

norm_counts <- DESeq2::counts(dds, normalized = TRUE)
write_matrix_tsv(norm_counts, file.path(outdir, "normalized_counts.tsv"),
                 row_name = opt$gene_column)

vst_obj <- DESeq2::varianceStabilizingTransformation(dds, blind = FALSE)
vst_mat <- SummarizedExperiment::assay(vst_obj)
write_matrix_tsv(vst_mat, file.path(outdir, "vst_matrix.tsv"),
                 row_name = opt$gene_column)

pca <- prcomp(t(vst_mat), center = TRUE, scale. = FALSE)
variance <- 100 * (pca$sdev^2 / sum(pca$sdev^2))
scores <- data.frame(
  sample = rownames(pca$x),
  PC1 = pca$x[, 1],
  PC2 = if (ncol(pca$x) >= 2) pca$x[, 2] else 0,
  check.names = FALSE
)
scores <- merge(scores, metadata, by.x = "sample", by.y = opt$sample_column,
                all.x = TRUE, sort = FALSE)
write_tsv(scores, file.path(outdir, "pca.tsv"))

color_col <- opt$color_column
if (is.null(color_col)) {
  design_vars <- all.vars(as.formula(opt$design))
  color_col <- design_vars[1]
}
if (length(color_col) == 0 || !color_col %in% names(scores)) {
  color_col <- NULL
}
if (!is.null(color_col)) {
  pca_plot <- ggplot(scores, aes(x = PC1, y = PC2, color = .data[[color_col]]))
} else {
  pca_plot <- ggplot(scores, aes(x = PC1, y = PC2))
}
pca_plot <- pca_plot +
  geom_point(size = 3) +
  labs(
    x = sprintf("PC1 (%.1f%%)", variance[1]),
    y = sprintf("PC2 (%.1f%%)", ifelse(length(variance) >= 2, variance[2], 0)),
    color = color_col
  ) +
  theme_bw(base_size = 12)
ggsave(file.path(outdir, "pca_plot.pdf"), pca_plot, width = 6, height = 4)

ma_df <- res_df
ma_df$significant <- !is.na(ma_df$padj) & ma_df$padj < 0.05
ma_plot <- ggplot(ma_df, aes(x = baseMean + 1, y = log2FoldChange)) +
  geom_point(aes(color = significant), size = 1.5, alpha = 0.8) +
  scale_x_log10() +
  geom_hline(yintercept = 0, linetype = "dashed", linewidth = 0.3) +
  labs(x = "baseMean + 1", y = "log2 fold change", color = "padj < 0.05") +
  theme_bw(base_size = 12)
ggsave(file.path(outdir, "ma_plot.pdf"), ma_plot, width = 6, height = 4)

write_versions(outdir, c("DESeq2", "SummarizedExperiment"))
write_manifest(
  outdir,
  tool = "rnaseq-deseq2",
  inputs = list(counts = opt$counts, metadata = opt$metadata),
  outputs = list(
    results = "results.tsv",
    normalized_counts = "normalized_counts.tsv",
    vst_matrix = "vst_matrix.tsv",
    pca = "pca.tsv",
    pca_plot = "pca_plot.pdf",
    ma_plot = "ma_plot.pdf"
  ),
  parameters = list(
    design = opt$design,
    contrast = opt$contrast,
    coef = opt$coef,
    fit_type = opt$fit_type,
    min_count = opt$min_count,
    min_samples = opt$min_samples,
    lfc_shrink = opt$lfc_shrink,
    sample_column = opt$sample_column,
    gene_column = opt$gene_column
  )
)
write_session_info(outdir)
