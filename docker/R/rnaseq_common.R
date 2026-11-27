suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
})

read_table_auto <- function(path) {
  if (is.null(path) || !nzchar(path)) {
    stop("missing input path", call. = FALSE)
  }
  if (!file.exists(path)) {
    stop("input file does not exist: ", path, call. = FALSE)
  }
  data.table::fread(file = path, data.table = FALSE, check.names = FALSE)
}

normalize_options <- function(opt) {
  names(opt) <- gsub("-", "_", names(opt), fixed = TRUE)
  opt
}

prepare_outdir <- function(outdir, force = FALSE) {
  if (is.null(outdir) || !nzchar(outdir)) {
    stop("--outdir is required", call. = FALSE)
  }
  if (dir.exists(outdir)) {
    existing <- list.files(outdir, all.files = TRUE, no.. = TRUE)
    if (length(existing) && !isTRUE(force)) {
      stop("output directory exists and is not empty: ", outdir,
           " (use --force to overwrite helper outputs)", call. = FALSE)
    }
  } else {
    dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
  }
  normalizePath(outdir, mustWork = TRUE)
}

write_tsv <- function(x, path) {
  data.table::fwrite(x, file = path, sep = "\t", quote = FALSE, na = "NA")
}

write_matrix_tsv <- function(mat, path, row_name = "id") {
  df <- data.frame(row_id = rownames(mat), mat, check.names = FALSE)
  names(df)[1] <- row_name
  write_tsv(df, path)
}

read_feature_matrix <- function(path, feature_column = "gene_id") {
  df <- read_table_auto(path)
  if (!feature_column %in% names(df)) {
    feature_column <- names(df)[1]
  }
  ids <- as.character(df[[feature_column]])
  if (anyDuplicated(ids)) {
    stop("feature ids are duplicated in ", path, call. = FALSE)
  }
  values <- df[, setdiff(names(df), feature_column), drop = FALSE]
  mat <- as.matrix(values)
  suppressWarnings(storage.mode(mat) <- "numeric")
  if (anyNA(mat)) {
    stop("matrix contains non-numeric or missing values after parsing: ", path,
         call. = FALSE)
  }
  rownames(mat) <- ids
  mat
}

read_metadata <- function(path, sample_column = "sample") {
  df <- read_table_auto(path)
  if (!sample_column %in% names(df)) {
    stop("metadata is missing sample column: ", sample_column, call. = FALSE)
  }
  df[[sample_column]] <- as.character(df[[sample_column]])
  if (anyDuplicated(df[[sample_column]])) {
    stop("metadata sample ids are duplicated", call. = FALSE)
  }
  rownames(df) <- df[[sample_column]]
  df
}

align_matrix_and_metadata <- function(mat, metadata, sample_column = "sample") {
  samples <- metadata[[sample_column]]
  missing <- setdiff(samples, colnames(mat))
  if (length(missing)) {
    stop("matrix is missing samples from metadata: ",
         paste(missing, collapse = ", "), call. = FALSE)
  }
  mat <- mat[, samples, drop = FALSE]
  list(matrix = mat, metadata = metadata)
}

package_version_or_na <- function(pkg) {
  if (requireNamespace(pkg, quietly = TRUE)) {
    as.character(utils::packageVersion(pkg))
  } else {
    NA_character_
  }
}

runtime_versions <- function(extra_packages = character()) {
  pkgs <- unique(c(
    "DESeq2", "edgeR", "limma", "tximport", "tximeta", "apeglm", "ashr",
    "sva", "RUVSeq", "ggplot2", "pheatmap", "ComplexHeatmap",
    "matrixStats", "readr", "data.table", "jsonlite", "rmarkdown",
    "optparse", "GenomeInfoDbData", extra_packages
  ))
  data.frame(
    component = c("R", "Bioconductor", pkgs),
    version = c(
      paste(R.version$major, R.version$minor, sep = "."),
      as.character(BiocManager::version()),
      vapply(pkgs, package_version_or_na, character(1))
    ),
    stringsAsFactors = FALSE
  )
}

write_versions <- function(outdir, extra_packages = character()) {
  write_tsv(runtime_versions(extra_packages),
            file.path(outdir, "versions.tsv"))
}

write_manifest <- function(outdir, tool, inputs, outputs, parameters) {
  manifest <- list(
    tool = tool,
    timestamp_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    command_args = commandArgs(trailingOnly = TRUE),
    inputs = inputs,
    outputs = outputs,
    parameters = parameters,
    runtime = runtime_versions()
  )
  jsonlite::write_json(manifest, file.path(outdir, "run.manifest.json"),
                       auto_unbox = TRUE, pretty = TRUE, dataframe = "rows")
}

write_session_info <- function(outdir) {
  capture.output(utils::sessionInfo(),
                 file = file.path(outdir, "sessionInfo.txt"))
}

resolve_relative_paths <- function(paths, base_dir) {
  vapply(paths, function(path) {
    if (grepl("^/|^[A-Za-z]:[\\\\/]", path)) {
      path
    } else {
      file.path(base_dir, path)
    }
  }, character(1))
}

safe_col <- function(df, name, default = NULL) {
  if (!is.null(name) && name %in% names(df)) {
    df[[name]]
  } else {
    default
  }
}
