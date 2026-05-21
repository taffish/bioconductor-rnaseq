taf-bioconductor-rnaseq 3.23-r1

TAFFISH-maintained R/Bioconductor 3.23 RNA-seq statistics runtime. It
provides Rscript plus stable helper CLIs for downstream RNA-seq flows.

Usage:
  taf-bioconductor-rnaseq [-h | --help]
  taf-bioconductor-rnaseq [-v | --version]
  taf-bioconductor-rnaseq -- [RSCRIPT_ARGS...]
  taf-bioconductor-rnaseq COMMAND [ARGS...]
  taf-bioconductor-rnaseq --compile [ARGS...]

Wrapper options:
  -h, --help       Show this TAFFISH app help
  -v, --version    Show TAFFISH package version
  --compile        Print generated shell code instead of running it
  --               Stop wrapper option parsing and pass following args to
                   the default Rscript command

Default upstream command:
  taf-bioconductor-rnaseq -- --version
  taf-bioconductor-rnaseq -- -e 'cat(R.version.string, "\n")'
  taf-bioconductor-rnaseq -- analysis.R

Command mode:
  taf-bioconductor-rnaseq Rscript analysis.R
  taf-bioconductor-rnaseq rnaseq-runtime-info
  taf-bioconductor-rnaseq rnaseq-deseq2 --help
  taf-bioconductor-rnaseq rnaseq-tximport --help
  taf-bioconductor-rnaseq rnaseq-pca --help

Common workflows:
  Run a custom R script:
    taf-bioconductor-rnaseq Rscript analysis.R

  Print runtime package versions:
    taf-bioconductor-rnaseq rnaseq-runtime-info

  DESeq2 from a gene count matrix:
    taf-bioconductor-rnaseq rnaseq-deseq2 \
      --counts counts.tsv \
      --metadata samples.tsv \
      --design '~ condition' \
      --contrast condition:treated:control \
      --outdir deseq2

  tximport from Salmon/Kallisto/RSEM quantifications:
    taf-bioconductor-rnaseq rnaseq-tximport \
      --samples quant_samples.tsv \
      --tx2gene tx2gene.tsv \
      --type salmon \
      --outdir tximport

  PCA from an expression matrix:
    taf-bioconductor-rnaseq rnaseq-pca \
      --matrix vst_matrix.tsv \
      --metadata samples.tsv \
      --group-column condition \
      --outdir pca

Packaged commands:
  R, Rscript, rnaseq-runtime-info, rnaseq-deseq2, rnaseq-tximport,
  rnaseq-pca.

Major R packages:
  Bioconductor 3.23 with DESeq2, edgeR, limma, tximport, tximeta,
  apeglm, sva, RUVSeq, ComplexHeatmap; CRAN packages include ashr,
  ggplot2, pheatmap, matrixStats, readr, data.table, jsonlite,
  rmarkdown, and optparse.

Inputs and outputs:
  Helper CLIs expect local TSV/CSV-style matrices and metadata. They write
  outputs under an explicit outdir and refuse a non-empty outdir unless
  --force is supplied. Each helper writes versions.tsv, run.manifest.json,
  and sessionInfo.txt beside its analysis outputs.

Platform:
  Built from the official Bioconductor RELEASE_3_23 container. Native image
  builds are linux/amd64 and linux/arm64 when the upstream base image supports
  both platforms.

Boundaries:
  This is a runtime and helper CLI app, not a read aligner, quantifier, genome
  index, reference-data bundle, or full workflow engine. It does not bundle
  Salmon, Kallisto, RSEM, STAR, HISAT2, genome FASTA, GTF, tx2gene tables, or
  annotation caches. tximeta metadata behavior may require user-provided local
  metadata or cache state; normal runs should not install packages or download
  core analysis dependencies at runtime.
