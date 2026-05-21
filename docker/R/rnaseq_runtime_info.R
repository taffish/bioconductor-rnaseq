suppressPackageStartupMessages({
  source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
})

versions <- runtime_versions()
data.table::fwrite(versions, file = "", sep = "\t", quote = FALSE, na = "NA")
