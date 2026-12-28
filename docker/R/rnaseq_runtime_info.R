suppressPackageStartupMessages({
  source("/opt/bioconductor-rnaseq/R/rnaseq_common.R")
})

versions <- runtime_versions(c("DEXSeq", "geneplotter", "GenomicFeatures",
                               "GenomicAlignments", "Rsamtools", "txdbmaker",
                               "corto", "pbapply", "plotrix",
                               "pathview", "GENIE3", "STRINGdb", "GOplot", "EBSeq"))
data.table::fwrite(versions, file = "", sep = "\t", quote = FALSE, na = "NA")
