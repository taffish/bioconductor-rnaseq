# Two-condition interface to the native R route in DEXSeq's vignette.
suppressPackageStartupMessages(library(optparse))
parser <- OptionParser(
  usage = "rnaseq-dexseq --gtf annotation.gtf --samples samples.tsv --contrast condition:B:A --gene G1 --outdir new_dir",
  description = paste("DEXSeq differential exon usage helper for unstranded single-end BAMs.",
                      "Counts use Union with inter.feature=TRUE. Use independent replicates.",
                      "Outputs include parts.tsv, counts.tsv, results.tsv, dexseq.rds and gene.pdf."),
  option_list = list(
    make_option("--gtf", type = "character", help = "Local GTF with gene_id and transcript_id on exons."),
    make_option("--samples", type = "character",
                help = "TSV: sample, condition, file. BAM paths relative to the TSV. Two groups, at least two samples each."),
    make_option("--contrast", type = "character",
                help = "condition:numerator:denominator. Group names start with a letter, then letters or digits."),
    make_option("--gene", type = "character", help = "Exact gene_id with at least two counted parts to plot."),
    make_option("--outdir", type = "character", help = "New output directory under an existing parent. No overwrite.")
  )
)
opt <- parse_args(parser)
fail <- function(...) stop(..., call. = FALSE)
for (field in c("gtf", "samples", "contrast", "gene", "outdir")) {
  if (is.null(opt[[field]]) || !nzchar(opt[[field]])) fail("--", field, " is required")
}
out <- opt$outdir
if (file.exists(out) || isTRUE(nzchar(Sys.readlink(out), keepNA = TRUE)))
  fail("output path already exists: ", out)
if (!dir.exists(dirname(out))) fail("missing output parent: ", dirname(out))
if (!grepl("^condition:[A-Za-z][A-Za-z0-9]*:[A-Za-z][A-Za-z0-9]*$", opt$contrast))
  fail("expected --contrast condition:numerator:denominator with simple group names")
contrast <- strsplit(opt$contrast, ":", fixed = TRUE)[[1L]]
num <- contrast[2L]
den <- contrast[3L]
reserved <- c("groupID", "featureID", "exonBaseMean", "dispersion", "stat", "pvalue",
              "padj", "genomicData", "countData", "transcripts")
if (num == den || any(c(num, den) %in% reserved))
  fail("use two distinct condition labels outside the DEXSeq result column names")

local_file <- function(path) {
  if (!file_test("-f", path)) fail("expected a local input file: ", path)
  normalizePath(path, mustWork = TRUE)
}
gtf <- local_file(opt$gtf)
sheet <- local_file(opt$samples)
samples <- read.delim(sheet, check.names = FALSE, quote = "", comment.char = "",
                      fill = FALSE, colClasses = "character", na.strings = character(), row.names = NULL)
if (ncol(samples) != 3L || !setequal(names(samples), c("sample", "condition", "file")) ||
    !nrow(samples) || anyNA(samples) || any(!nzchar(as.matrix(samples))))
  fail("sample TSV needs nonempty sample, condition and file columns")
if (anyDuplicated(samples$sample) || any(samples$sample %in% c("groupID", "featureID")))
  fail("sample IDs must be unique and different from groupID and featureID")
if (!setequal(samples$condition, c(num, den)) || any(table(samples$condition) < 2L))
  fail("sample conditions must match the contrast with at least two replicates per group")
files <- vapply(samples$file, function(path) {
  if (!startsWith(path, "/")) path <- file.path(dirname(sheet), path)
  local_file(path)
}, character(1), USE.NAMES = FALSE)
if (anyDuplicated(files)) fail("duplicate BAM path in sample TSV")
samples$file <- files

suppressPackageStartupMessages(library(DEXSeq))
db <- txdbmaker::makeTxDbFromGFF(gtf, format = "gtf")
parts <- GenomicFeatures::exonicParts(db, linked.to.single.gene.only = TRUE)
if (!length(parts) || anyNA(parts$gene_id) || any(grepl("[[:space:]:]", parts$gene_id)))
  fail("need single-gene exonic parts with gene IDs free of whitespace and colons")
if (sum(parts$gene_id == opt$gene) < 2L)
  fail("--gene needs at least two single-gene exonic parts: ", opt$gene)
paired <- Rsamtools::ScanBamParam(flag = Rsamtools::scanBamFlag(isPaired = TRUE, isUnmappedQuery = FALSE))
for (path in files) {
  if (any(Rsamtools::countBam(path, param = paired)$records > 0))
    fail("paired alignments found, expected single-end BAM: ", path)
  if (!any(as.character(seqnames(parts)) %in% names(Rsamtools::scanBamHeader(path)[[1]]$targets)))
    fail("no shared sequence names between GTF and BAM: ", path)
}
bams <- Rsamtools::BamFileList(files, yieldSize = 100000L)
names(bams) <- samples$sample
se <- GenomicAlignments::summarizeOverlaps(parts, bams, mode = "Union",
  singleEnd = TRUE, ignore.strand = TRUE, inter.feature = TRUE,
  BPPARAM = BiocParallel::SerialParam())
stopifnot(identical(colnames(se), samples$sample))
if (any(colSums(assay(se)) == 0)) fail("a sample has no counts assigned to exonic parts")
if (sum(rowSums(assay(se))[parts$gene_id == opt$gene] > 0) < 2L)
  fail("--gene needs at least two counted exonic parts: ", opt$gene)
colData(se) <- DataFrame(condition = factor(samples$condition, levels = c(den, num)),
                         row.names = samples$sample)
dxd <- DEXSeqDataSetFromSE(se, design = ~ sample + exon + condition:exon)
dxd <- estimateSizeFactors(dxd)
dxd <- estimateDispersions(dxd)
dxd <- testForDEU(dxd, reducedModel = ~ sample + exon)
dxd <- estimateExonFoldChanges(dxd, fitExpToVar = "condition", denominator = den)
dxr <- DEXSeqResults(dxd, independentFiltering = FALSE)

# Use DEXSeq's own feature order and ranges after its internal reordering.
key <- data.frame(groupID = dxr$groupID, featureID = dxr$featureID)
ranges <- dxr$genomicData
coords <- data.frame(key, seqnames = as.character(seqnames(ranges)),
                     start = start(ranges), end = end(ranges), strand = as.character(strand(ranges)))
lfc <- paste("log2fold", num, den, sep = "_")
stopifnot(lfc %in% names(dxr), !anyDuplicated(key),
          identical(colnames(dxr$countData), samples$sample))
results <- data.frame(coords, exonBaseMean = dxr$exonBaseMean, dispersion = dxr$dispersion,
                      stat = dxr$stat, pvalue = dxr$pvalue, padj = dxr$padj,
                      numerator = num, denominator = den, log2fold = dxr[[lfc]])
if (!any(is.finite(results$padj))) fail("no testable exonic parts")
if (!dir.create(out, showWarnings = FALSE)) fail("cannot create new output directory: ", out)
write_table <- function(x, name) {
  data.table::fwrite(x, file = file.path(out, name), sep = "\t", quote = FALSE, na = "NA")
}
write_table(coords, "parts.tsv")
write_table(data.frame(key, dxr$countData, check.names = FALSE), "counts.tsv")
write_table(results, "results.tsv")
write_table(samples, "samples.resolved.tsv")
saveRDS(dxr, file.path(out, "dexseq.rds"))
pdf(file.path(out, "gene.pdf"), width = 11, height = 7, title = opt$gene)
tryCatch(plotDEXSeq(dxr, opt$gene, expression = FALSE, norCounts = TRUE, legend = TRUE),
         finally = dev.off())
writeLines(capture.output(sessionInfo()), file.path(out, "sessionInfo.txt"))
jsonlite::write_json(list(tool = "rnaseq-dexseq", DEXSeq = as.character(packageVersion("DEXSeq")),
  gtf = gtf, samples = sheet, gene = opt$gene, contrast = opt$contrast, coefficient = lfc,
  count = "Union; singleEnd=TRUE; ignore.strand=TRUE; inter.feature=TRUE",
  full = "~ sample + exon + condition:exon", reduced = "~ sample + exon",
  independentFiltering = FALSE, adjust = "BH"), file.path(out, "run.manifest.json"),
  pretty = TRUE, auto_unbox = TRUE)
cat("RNASEQ_DEXSEQ_PASS\n")
