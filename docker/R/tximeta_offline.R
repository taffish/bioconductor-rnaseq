# Resource/cache adaptation only; quantification and annotation use upstream APIs.
source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args) == 4L)
work <- args[[1]]; samples_path <- args[[2]]; outdir <- args[[3]]
rec <- jsonlite::fromJSON(file.path(work, "recipe.json"))
samples <- read_metadata(samples_path)
stopifnot(nrow(samples) > 0L, "file" %in% names(samples),
          all(nzchar(samples$sample)), all(nzchar(samples$file)))
files <- vapply(samples$file, function(p) {
  if (!grepl("^/", p)) p <- file.path(dirname(samples_path), p)
  normalizePath(p, mustWork=TRUE)
}, character(1))
for (file in files) {
  meta <- jsonlite::fromJSON(file.path(dirname(file), "aux_info", "meta_info.json"))
  if (!identical(meta$index_seq_hash, rec$digest))
    stop("Salmon index digest does not match selected resource: ", file)
}
tximeta::setTximetaBFC(file.path(work, "bfc"))
bfc <- BiocFileCache::BiocFileCache(file.path(work, "bfc"), ask=FALSE)
invisible(BiocFileCache::bfcadd(bfc, rname=basename(rec$url),
                              fpath=file.path(work, "annotation.sqlite")))
tximeta::makeLinkedTxome(digest=rec$digest, indexName=rec$index_name,
  source=rec$source, organism=rec$organism, release=rec$release, genome=rec$genome,
  fasta=rec$fasta_url, gtf=rec$url, write=FALSE)
coldata <- samples
coldata$files <- unname(files); coldata$names <- samples$sample
se <- tximeta::tximeta(coldata, useHub=FALSE, skipSeqinfo=TRUE,
                       txOut=TRUE, countsFromAbundance="no")
if (!inherits(se, "RangedSummarizedExperiment"))
  stop("annotation was not applied; refusing unannotated fallback")
if (args[[4]] == "gene") se <- tximeta::summarizeToGene(se)
output_link <- Sys.readlink(outdir)
if (file.exists(outdir) || (!is.na(output_link) && nzchar(output_link)))
  stop("output path already exists; choose a new --outdir (no overwrite)")
if (!dir.create(outdir, recursive=TRUE)) stop("cannot create output directory")
saveRDS(se, file.path(outdir, "tximeta.rds"))
for (a in SummarizedExperiment::assayNames(se)) {
  write_matrix_tsv(SummarizedExperiment::assay(se, a), file.path(outdir, paste0(a, ".tsv")),
                   row_name=if (args[[4]] == "gene") "gene_id" else "tx_id")
}
write_tsv(as.data.frame(SummarizedExperiment::colData(se)), file.path(outdir, "samples.resolved.tsv"))
write_tsv(as.data.frame(SummarizedExperiment::rowRanges(se)), file.path(outdir, "ranges.tsv"))
jsonlite::write_json(rec, file.path(outdir, "resource.json"), pretty=TRUE, auto_unbox=TRUE)
writeLines(capture.output(sessionInfo()), file.path(outdir, "sessionInfo.txt"))
cat("RNASEQ_TXIMETA_PASS\n")
