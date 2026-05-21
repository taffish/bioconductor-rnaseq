# taf-bioconductor-rnaseq

TAFFISH-maintained R/Bioconductor RNA-seq statistics runtime for downstream flows such as `rnaseq-de-flow`. It is not a wrapper around a single upstream tool; it is a curated runtime environment plus stable helper CLIs.

## Package Identity

- name: `bioconductor-rnaseq`
- command: `taf-bioconductor-rnaseq`
- TAFFISH version: `3.23-r1`
- kind: `tool`
- container image: `ghcr.io/taffish/bioconductor-rnaseq:3.23-r1`
- upstream runtime: Bioconductor `3.23` on R `4.6.0`
- default command: `Rscript`
- helper commands: `rnaseq-runtime-info`, `rnaseq-deseq2`, `rnaseq-tximport`, `rnaseq-pca`
- upstream/base license boundary: multiple open-source licenses across R, Bioconductor, CRAN, and system packages
- TAFFISH wrapper/helper license: Apache-2.0

## Installation

```bash
taf install bioconductor-rnaseq
taf-bioconductor-rnaseq --help
```

The app uses a thin TAFFISH container wrapper:

```taf
<taf-app:container:ghcr.io/taffish/bioconductor-rnaseq:3.23-r1>
Rscript ::*ARGV*::
```

Wrapper-level help and version are separate from the R runtime:

```bash
taf-bioconductor-rnaseq --help
taf-bioconductor-rnaseq --version
taf-bioconductor-rnaseq -- --version
taf-bioconductor-rnaseq Rscript --version
taf-bioconductor-rnaseq rnaseq-runtime-info
```

Because `command_mode = true`, use explicit commands for the second layer:

```bash
taf-bioconductor-rnaseq Rscript analysis.R
taf-bioconductor-rnaseq rnaseq-deseq2 --help
taf-bioconductor-rnaseq rnaseq-tximport --help
taf-bioconductor-rnaseq rnaseq-pca --help
```

## Included Runtime

The image is based on the official Bioconductor Docker release image:

```text
bioconductor/bioconductor_docker:RELEASE_3_23
```

The Dockerfile verifies R `4.6.0`, Bioconductor `3.23`, and required package availability during the image build. It installs or retains these main packages:

- Bioconductor: `DESeq2`, `edgeR`, `limma`, `tximport`, `tximeta`, `apeglm`, `sva`, `RUVSeq`, `ComplexHeatmap`
- CRAN/runtime packages: `ashr`, `ggplot2`, `pheatmap`, `matrixStats`, `readr`, `data.table`, `jsonlite`, `rmarkdown`, `optparse`
- system/runtime helpers: `bash`, `pandoc`, standard Unix text utilities supplied by the base image

Package patch versions are recorded in the built image at `/opt/bioconductor-rnaseq/runtime-versions.tsv` and can be printed with:

```bash
taf-bioconductor-rnaseq rnaseq-runtime-info
```

If a future rebuild changes package patch versions within the same Bioconductor release, the public TAFFISH app release should be advanced rather than silently replacing the old image.

## Helper CLIs

### `rnaseq-deseq2`

Runs a compact DESeq2 differential expression path from a raw gene count matrix and sample metadata.

```bash
taf-bioconductor-rnaseq rnaseq-deseq2 \
  --counts counts.tsv \
  --metadata samples.tsv \
  --design '~ condition' \
  --contrast condition:treated:control \
  --outdir deseq2
```

Expected inputs:

- `counts.tsv`: first column is a gene id column such as `gene_id`; remaining columns are raw integer-like sample counts.
- `samples.tsv`: contains a sample column, default `sample`, matching count matrix column names.

Main outputs:

- `results.tsv`
- `normalized_counts.tsv`
- `vst_matrix.tsv`
- `pca.tsv`
- `pca_plot.pdf`
- `ma_plot.pdf`
- `versions.tsv`
- `run.manifest.json`
- `sessionInfo.txt`

Useful options include `--design`, `--contrast factor:numerator:denominator`, `--coef`, `--fit-type`, `--lfc-shrink none|ashr|apeglm`, `--sample-column`, `--gene-column`, and `--force`.

### `rnaseq-tximport`

Imports transcript quantification files and summarizes to gene-level matrices with `tximport`.

```bash
taf-bioconductor-rnaseq rnaseq-tximport \
  --samples quant_samples.tsv \
  --tx2gene tx2gene.tsv \
  --type salmon \
  --outdir tximport
```

Expected inputs:

- `quant_samples.tsv`: sample table with `sample` and `file` columns by default. Relative file paths are resolved relative to the sample table.
- `tx2gene.tsv`: transcript-to-gene mapping table, default columns `tx_id` and `gene_id`.

Main outputs:

- `counts.tsv`
- `abundance.tsv`
- `length.tsv`
- `tximport.rds`
- `samples.resolved.tsv`
- provenance files

### `rnaseq-pca`

Runs PCA on an expression matrix and optional sample metadata.

```bash
taf-bioconductor-rnaseq rnaseq-pca \
  --matrix vst_matrix.tsv \
  --metadata samples.tsv \
  --group-column condition \
  --top-var 500 \
  --outdir pca
```

Main outputs:

- `pca_scores.tsv`
- `pca_variance.tsv`
- `top_variable_matrix.tsv`
- `pca_plot.pdf`
- provenance files

## Boundaries

This app deliberately does not bundle aligners, quantifiers, genome indices, reference FASTA, GTF/GFF annotations, `tx2gene` tables, or project-specific annotation caches. Use separate TAFFISH tools or explicit workflow inputs for Salmon, Kallisto, RSEM, STAR, HISAT2, StringTie, GffRead, and reference data.

The helper CLIs are stable flow-facing interfaces for common RNA-seq statistical steps. They do not replace full custom R analysis. Users can always run their own scripts through `taf-bioconductor-rnaseq Rscript script.R`.

`tximeta` is installed for users who need it, but this app does not pre-bundle remote transcriptome metadata or force runtime network access. Workflows should pass local metadata/cache state explicitly when they rely on `tximeta` behavior.

The image is expected to be large because it fixes a complete R/Bioconductor RNA-seq analysis stack. That is intentional: downstream flows should not install R packages at runtime or borrow `Rscript` from unrelated tool images.

## Smoke Coverage

Smoke tests check:

- Rscript reports R `4.6.0`.
- `BiocManager::version()` is exactly `3.23`.
- all required Bioconductor/CRAN packages can be loaded.
- helper help pages are available.
- `rnaseq-pca` runs on a tiny matrix fixture.
- `rnaseq-tximport` imports tiny Salmon-style `quant.sf` fixtures.
- `rnaseq-deseq2` runs a tiny DESeq2 contrast and writes result/provenance files.

Each smoke test creates its own `/tmp/taf-bioc-*` fixture and does not depend on state from another smoke command.

## Upstream

- Bioconductor homepage: <https://bioconductor.org/>
- Bioconductor 3.23 release: <https://www.bioconductor.org/news/bioc_3_23_release/>
- Bioconductor install page: <https://bioconductor.org/install/>
- Bioconductor Docker documentation: <https://www.bioconductor.org/help/docker/>
- package citations: use `citation("DESeq2")`, `citation("edgeR")`, `citation("limma")`, `citation("tximport")`, or the relevant package name inside R
