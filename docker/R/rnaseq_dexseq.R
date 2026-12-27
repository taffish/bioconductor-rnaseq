# Two-condition interface to the native R route in DEXSeq's vignette.
suppressPackageStartupMessages(library(optparse))
parser <- OptionParser(
  usage = paste("rnaseq-dexseq --gtf annotation.gtf --samples bam.tsv --contrast condition:B:A",
                "[--paired] [--strand MODE] [--gene G1] --outdir new_dir",
                "\n       rnaseq-dexseq --plot-from dexseq.rds --gene G2 --outdir new_dir"),
  description = paste("DEXSeq differential exon usage helper. Count single-end alignments by default.",
                      "Union discards units hitting multiple parts. Use independent replicates.",
                      "Without --gene, write statistics only. Plotting does not change saved results."),
  option_list = list(
    make_option("--gtf", type = "character", help = "Local GTF with gene_id and transcript_id on exons."),
    make_option("--samples", type = "character",
                help = "TSV: sample, condition, file. BAM paths relative to the TSV. Two groups, at least two samples each."),
    make_option("--contrast", type = "character",
                help = "condition:numerator:denominator. Group names start with a letter, then letters or digits."),
    make_option("--paired", action = "store_true", default = FALSE,
                help = "Count complete proper primary pairs once. Skip orphans and discordant pairs."),
    make_option("--strand", type = "character",
                help = "unstranded (default), forward (read or mate 1 strand), reverse (opposite)."),
    make_option("--plot-from", type = "character", dest = "plot_from",
                help = "Only plot from a trusted local dexseq.rds. Do not give analysis options."),
    make_option("--gene", type = "character", help = "Exact gene_id with at least two counted parts to plot."),
    make_option("--outdir", type = "character", help = "New output directory under an existing parent. No overwrite.")
  )
)
opt <- parse_args(parser)
fail <- function(...) stop(..., call. = FALSE)
require_fields <- function(fields) for (field in fields) {
  if (is.null(opt[[field]]) || !nzchar(opt[[field]])) fail("--", field, " is required")
}
require_fields("outdir")
out <- opt$outdir
if (file.exists(out) || isTRUE(nzchar(Sys.readlink(out), keepNA = TRUE)))
  fail("output path already exists: ", out)
if (!dir.exists(dirname(out))) fail("missing output parent: ", dirname(out))
local_file <- function(path) {
  if (!file_test("-f", path)) fail("expected a local input file: ", path)
  normalizePath(path, mustWork = TRUE)
}

create_output <- function() {
  if (!dir.create(out, showWarnings = FALSE)) fail("cannot create new output directory: ", out)
}

# Render in scratch first. Only expose a complete PDF in the new directory.
render_gene <- function(result, gene, standalone) {
  if (!is(result, "DEXSeqResults")) fail("expected a DEXSeqResults object from dexseq.rds")
  validObject(result)
  rows <- which(result$groupID == gene)
  if (!length(rows)) fail("gene not found: ", gene)
  if (sum(rowSums(result$countData[rows, , drop = FALSE]) > 0) < 2L)
    fail("--gene needs at least two counted exonic parts: ", gene)
  tmp <- tempfile(fileext = ".pdf")
  on.exit(unlink(tmp))
  pdf(tmp, width = 11, height = 7, title = gene)
  tryCatch(plotDEXSeq(result, gene, expression = FALSE, norCounts = TRUE, legend = TRUE),
           finally = dev.off())
  if (standalone) create_output()
  stage <- tempfile(pattern = ".gene-", tmpdir = out)
  on.exit(unlink(stage), add = TRUE)
  if (!file.copy(tmp, stage) || file.size(stage) != file.size(tmp) ||
      !file.rename(stage, file.path(out, "gene.pdf")))
    fail("cannot save gene.pdf under ", out)
}

if (!is.null(opt$plot_from)) {
  require_fields(c("plot_from", "gene"))
  if (opt$paired || any(c("gtf", "samples", "contrast", "strand") %in% names(opt)))
    fail("--plot-from cannot be combined with --gtf, --samples, --contrast, --paired or --strand")
  saved <- local_file(opt$plot_from)
  suppressPackageStartupMessages(library(DEXSeq))
  tryCatch(render_gene(readRDS(saved), opt$gene, TRUE),
           error = function(e) fail("plot failed for ", opt$gene, ": ", conditionMessage(e)))
  cat("RNASEQ_DEXSEQ_PLOT_PASS\n")
  quit(status = 0)
}

require_fields(c("gtf", "samples", "contrast"))
if (!is.null(opt$gene)) require_fields("gene")
if (is.null(opt$strand)) opt$strand <- "unstranded"
if (!opt$strand %in% c("unstranded", "forward", "reverse"))
  fail("--strand must be unstranded, forward or reverse")
ignore <- opt$strand == "unstranded"
if (!grepl("^condition:[A-Za-z][A-Za-z0-9]*:[A-Za-z][A-Za-z0-9]*$", opt$contrast))
  fail("expected --contrast condition:numerator:denominator with simple group names")
contrast <- strsplit(opt$contrast, ":", fixed = TRUE)[[1L]]
num <- contrast[2L]
den <- contrast[3L]
reserved <- c("groupID", "featureID", "exonBaseMean", "dispersion", "stat", "pvalue",
              "padj", "genomicData", "countData", "transcripts")
if (num == den || any(c(num, den) %in% reserved))
  fail("use two distinct condition labels outside the DEXSeq result column names")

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
wrong_mode <- Rsamtools::ScanBamParam(flag = Rsamtools::scanBamFlag(
  isPaired = !opt$paired, isUnmappedQuery = FALSE))
for (path in files) {
  if (any(Rsamtools::countBam(path, param = wrong_mode)$records > 0)) {
    if (opt$paired) fail("single-end alignments found, expected paired BAM with --paired: ", path)
    fail("paired alignments found, expected single-end BAM (use --paired for pairs): ", path)
  }
  if (!any(as.character(seqnames(parts)) %in% names(Rsamtools::scanBamHeader(path)[[1]]$targets)))
    fail("no shared sequence names between GTF and BAM: ", path)
}

# Have Rsamtools group mates before filtering. Keep singletons in the input
# stream so a batch containing only orphans is not mistaken for end-of-file.
complete_pairs <- function(reads) {
  paired <- mcols(reads)$mate_status == "mated" & elementNROWS(reads) == 2L
  x <- unlist(reads[which(paired)], use.names = FALSE)
  flags <- mcols(x)$flag
  # Require proper primary alignments (0x2), neither secondary nor supplementary.
  valid <- bitwAnd(flags, 0x902L) == 0x2L
  first <- seq_len(length(x) / 2L) * 2L - 1L
  last <- first + 1L
  keep <- valid[first] & valid[last] &
          bitwAnd(flags[first], 0xc0L) == 0x40L & bitwAnd(flags[last], 0xc0L) == 0x80L &
          seqnames(x)[first] == seqnames(x)[last] & strand(x)[first] != strand(x)[last]
  take <- first[which(keep)]
  GenomicAlignments::GAlignmentPairs(x[take], x[take + 1L],
                                    strandMode = if (opt$strand == "reverse") 2L else 1L)
}
bams <- Rsamtools::BamFileList(files, yieldSize = 100000L, asMates = opt$paired)
names(bams) <- samples$sample
if (opt$paired) {
  se <- GenomicAlignments::summarizeOverlaps(parts, bams, mode = "Union",
    singleEnd = FALSE, fragments = TRUE, ignore.strand = ignore, inter.feature = TRUE,
    param = Rsamtools::ScanBamParam(what = "flag"), preprocess.reads = complete_pairs,
    BPPARAM = BiocParallel::SerialParam())
} else {
  se <- GenomicAlignments::summarizeOverlaps(parts, bams, mode = "Union",
    singleEnd = TRUE, ignore.strand = ignore, inter.feature = TRUE,
    preprocess.reads = if (opt$strand == "reverse") GenomicAlignments::invertStrand else NULL,
    BPPARAM = BiocParallel::SerialParam())
}
stopifnot(identical(colnames(se), samples$sample))
empty <- samples$sample[colSums(assay(se)) == 0]
if (length(empty))
  fail("no counts assigned to exonic parts for ", paste(empty, collapse = ", "),
       " (check ", if (opt$paired) "complete proper paired fragments" else "single-end alignments",
       " and --strand ", opt$strand, ")")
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
create_output()
write_table <- function(x, name) {
  data.table::fwrite(x, file = file.path(out, name), sep = "\t", quote = FALSE, na = "NA")
}
write_table(coords, "parts.tsv")
write_table(data.frame(key, dxr$countData, check.names = FALSE), "counts.tsv")
write_table(results, "results.tsv")
write_table(samples, "samples.resolved.tsv")
saveRDS(dxr, file.path(out, "dexseq.rds"))
writeLines(capture.output(sessionInfo()), file.path(out, "sessionInfo.txt"))
jsonlite::write_json(list(tool = "rnaseq-dexseq", DEXSeq = as.character(packageVersion("DEXSeq")),
  gtf = gtf, samples = sheet, gene = opt$gene, contrast = opt$contrast, coefficient = lfc,
  count = paste0("Union; singleEnd=", !opt$paired, "; ignore.strand=", ignore,
                 "; inter.feature=TRUE"),
  paired = opt$paired, strand = opt$strand,
  unit = if (opt$paired) "fragment" else "alignment",
  orientation = if (ignore) "ignored" else if (opt$paired) "mate 1" else "read",
  filter = if (opt$paired) "mated, two proper primary mates, same sequence, opposite strands" else "mapped",
  versions = lapply(c(Rsamtools = "Rsamtools", GenomicAlignments = "GenomicAlignments"),
                    function(p) as.character(packageVersion(p))),
  full = "~ sample + exon + condition:exon", reduced = "~ sample + exon",
  independentFiltering = FALSE, adjust = "BH"), file.path(out, "run.manifest.json"),
  pretty = TRUE, auto_unbox = TRUE, null = "null")
if (!is.null(opt$gene))
  tryCatch(render_gene(dxr, opt$gene, FALSE),
           error = function(e) fail("statistics saved in ", out, ", plot failed for ", opt$gene,
                                    ": ", conditionMessage(e)))
cat("RNASEQ_DEXSEQ_PASS\n")
