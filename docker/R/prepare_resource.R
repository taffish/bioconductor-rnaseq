# Prepare only local annotations using the same public builders as tximeta.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args) == 1L)
stage <- args[[1]]
rec <- jsonlite::fromJSON(file.path(stage, "recipe.json"))
gtf <- file.path(stage, rec$filename)
out <- file.path(stage, "annotation.sqlite")
stopifnot(file.exists(gtf), !file.exists(out))
stopifnot(rec$source %in% c("GENCODE", "LocalGENCODE", "LocalEnsembl"))
db <- txdbmaker::makeTxDbFromGFF(gtf, format="gtf", organism=rec$organism,
                               dataSource=rec$source)
AnnotationDbi::saveDb(db, out)
database_class <- "TxDb"
stopifnot(length(GenomicFeatures::transcripts(db)) > 0L)
jsonlite::write_json(list(schema="taffish.rnaseq.tximeta.v1",
  source_sha256=rec$sha256, digest=rec$digest, database_class=database_class,
  R=as.character(getRversion()), Bioconductor=as.character(BiocManager::version()),
  tximeta=as.character(packageVersion("tximeta")),
  txdbmaker=as.character(packageVersion("txdbmaker")),
  ensembldb=as.character(packageVersion("ensembldb"))),
  file.path(stage, "preparation.json"), auto_unbox=TRUE, pretty=TRUE)
cat("RNASEQ_ANNOTATION_PREPARED\n")
