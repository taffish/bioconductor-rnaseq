suppressPackageStartupMessages({
  source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
})

versions <- runtime_versions(c("DEXSeq", "geneplotter", "GenomicFeatures",
                               "GenomicAlignments", "Rsamtools", "txdbmaker"))
data.table::fwrite(versions, file = "", sep = "\t", quote = FALSE, na = "NA")
