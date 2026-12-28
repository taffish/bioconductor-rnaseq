# Independent, offline runtime checks; never called by the image build.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
mode <- args[[1]]
scratch <- tempfile("rnaseq-smoke-")
stopifnot(dir.create(scratch))
setwd(scratch)
pkgs <- c("DESeq2", "edgeR", "limma", "tximport", "tximeta", "apeglm",
          "ashr", "sva", "RUVSeq", "ggplot2", "pheatmap", "ComplexHeatmap",
          "matrixStats", "readr", "data.table", "jsonlite", "rmarkdown", "optparse", "GenomeInfoDbData",
          "corto", "pbapply", "plotrix",
          "pathview", "GENIE3", "STRINGdb", "GOplot", "EBSeq")
run <- function(cmd, argv = character()) {
  logfile <- tempfile("command-", tmpdir = scratch)
  status <- system2(cmd, vapply(argv, shQuote, character(1)), stdout = logfile, stderr = logfile)
  output <- readLines(logfile, warn = FALSE)
  cat(paste(tail(output, 160), collapse = "\n"), "\n")
  if (status != 0L) {
    cat("smoke-stage=", cmd, " exit=", status, "\n", sep = "", file = stderr())
    quit(status = status)
  }
  output
}
write_table <- function(x, path) write.table(x, path, sep = "\t", quote = FALSE, row.names = FALSE)
read_table <- function(path) read.delim(path, check.names = FALSE)
nonempty <- function(paths) stopifnot(all(file.exists(paths)), all(file.info(paths)$size > 0))
if (mode == "identity") {
  stopifnot(as.character(getRversion()) == "4.6.2",
            as.character(BiocManager::version()) == "3.24")
  versions <- run("rnaseq-runtime-info")
  stopifnot("R\t4.6.2" %in% versions, "Bioconductor\t3.24" %in% versions,
            "corto\t1.4.1" %in% versions, "DEXSeq\t1.60.0" %in% versions,
            all(c("pathview\t1.54.0", "GENIE3\t1.36.0", "STRINGdb\t2.26.0",
                  "GOplot\t1.0.2", "EBSeq\t2.12.0") %in% versions))
} else if (mode == "modules") {
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) stop("missing packages: ", paste(missing, collapse = ","))
} else if (mode == "help") {
  for (x in c("deseq2", "tximport", "pca")) {
    output <- run(paste0("rnaseq-", x), "--help")
    stopifnot(any(grepl("helper", output, fixed = TRUE)), any(grepl("--outdir", output, fixed = TRUE)))
  }
} else if (mode == "pca") {
  mat <- data.frame(gene_id = paste0("gene", LETTERS[1:4]),
                    s1 = c(10,50,4,100), s2 = c(11,48,5,98),
                    s3 = c(40,12,6,105), s4 = c(42,13,7,110))
  write_table(mat, "matrix.tsv")
  write_table(data.frame(sample = paste0("s", 1:4), condition = rep(c("control", "treated"), each = 2)), "samples.tsv")
  run("rnaseq-pca", c("--matrix", "matrix.tsv", "--metadata", "samples.tsv", "--group-column", "condition", "--top-var", "4", "--log2", "--outdir", "out"))
  nonempty(file.path("out", c("pca_scores.tsv", "pca_variance.tsv", "pca_plot.pdf", "run.manifest.json")))
  scores <- read_table("out/pca_scores.tsv")
  stopifnot(nrow(scores) == 4, setequal(scores$sample, paste0("s", 1:4)), all(is.finite(scores$PC1)))
  stopifnot(abs(sum(read_table("out/pca_variance.tsv")$percent_variance) - 100) < 1e-6)
} else if (mode == "tximport") {
  dir.create("s1"); dir.create("s2")
  write_table(data.frame(Name = paste0("tx",1:3), Length=c(1000,900,800), EffectiveLength=c(900,800,700), TPM=c(20,10,5), NumReads=c(40,20,10)), "s1/quant.sf")
  write_table(data.frame(Name = paste0("tx",1:3), Length=c(1000,900,800), EffectiveLength=c(900,800,700), TPM=c(30,15,2), NumReads=c(60,30,4)), "s2/quant.sf")
  write_table(data.frame(sample=c("s1","s2"), file=c("s1/quant.sf","s2/quant.sf")), "samples.tsv")
  write_table(data.frame(tx_id=paste0("tx",1:3), gene_id=c("geneA","geneA","geneB")), "tx2gene.tsv")
  run("rnaseq-tximport", c("--samples", "samples.tsv", "--tx2gene", "tx2gene.tsv", "--type", "salmon", "--outdir", "out"))
  nonempty(file.path("out", c("counts.tsv", "abundance.tsv", "length.tsv", "tximport.rds", "run.manifest.json")))
  counts <- read_table("out/counts.tsv")
  stopifnot(setequal(counts$gene_id, c("geneA","geneB")), counts$s1[counts$gene_id == "geneA"] == 60, counts$s2[counts$gene_id == "geneB"] == 4)
} else if (mode == "dexseq") {
  usage <- run("rnaseq-dexseq", "--help")
  stopifnot(all(vapply(c("--paired", "--strand", "--plot-from"),
                        function(x) any(grepl(x, usage, fixed = TRUE)), logical(1))))
  suppressPackageStartupMessages(library(DEXSeq))
  stopifnot(as.character(packageVersion("DEXSeq")) == "1.60.0")
  m <- matrix(1:16, 4, dimnames = list(NULL, paste0("s", 1:4)))
  samples <- data.frame(condition = factor(c("A", "A", "B", "B")),
                        row.names = colnames(m))
  dxd <- DEXSeqDataSet(m, samples, design = ~ sample + exon + condition:exon,
                       featureID = rep(c("E001", "E002"), 2),
                       groupID = rep(c("g1", "g2"), each = 2))
  stopifnot(all(featureCounts(dxd) == m), all(counts(dxd)[, 5:8] == m[c(2,1,4,3), ]))
} else if (mode == "deseq2") {
  set.seed(23)
  base <- rep(c(8,12,20,35,60,100,160,240), 5)
  effect <- rep(c(1,1,1.2,0.8,2.5,0.4,1.8,0.6), 5)
  cmat <- sapply(1:3, function(i) rnbinom(length(base), mu=base, size=8))
  tmat <- sapply(1:3, function(i) rnbinom(length(base), mu=base*effect, size=8))
  counts <- data.frame(gene_id=paste0("gene",sprintf("%02d",1:40)), cmat, tmat, check.names=FALSE)
  names(counts) <- c("gene_id","c1","c2","c3","t1","t2","t3")
  write_table(counts, "counts.tsv")
  write_table(data.frame(sample=names(counts)[-1], condition=rep(c("control","treated"),each=3)), "samples.tsv")
  run("rnaseq-deseq2", c("--counts","counts.tsv","--metadata","samples.tsv","--design","~ condition","--contrast","condition:treated:control","--fit-type","local","--outdir","out"))
  nonempty(file.path("out", c("results.tsv", "normalized_counts.tsv", "vst_matrix.tsv", "pca.tsv", "pca_plot.pdf", "ma_plot.pdf", "run.manifest.json")))
  results <- read_table("out/results.tsv")
  stopifnot(nrow(results) == 40, "gene01" %in% results$gene_id, all(is.finite(results$log2FoldChange)), all(results$pvalue[!is.na(results$pvalue)] >= 0 & results$pvalue[!is.na(results$pvalue)] <= 1))
} else {
  stop("unknown smoke mode: ", mode)
}
cat("RNASEQ_SMOKE_PASS ", mode, "\n", sep = "")
