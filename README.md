# Bioconductor RNA-seq

Use Bioconductor to summarize RNA-seq expression matrices, compare samples and test for differential expression.

[TAFFISH](https://taffish.com) assembles and maintains the bioconductor-rnaseq environment. [Bioconductor](https://bioconductor.org/) and the bundled packages are developed by their respective authors.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `bioconductor-rnaseq` · `3.24-r4`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/bioconductor-rnaseq/3.24-r4/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/bioconductor-rnaseq) and [GHCR](https://github.com/taffish/bioconductor-rnaseq/pkgs/container/bioconductor-rnaseq).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**R 4.6.2 and Bioconductor 3.24** support `Rscript` and `R`. Load packages in a script with calls such as `library(DESeq2)`. To use a helper, put its name after the launcher.

| Purpose | Packages and versions |
| --- | --- |
| Counts and testing | `DESeq2 1.54.0` · `edgeR 5.0.0` · `limma 4.0.0` · `DEXSeq 1.60.0` · `EBSeq 2.12.0` · `apeglm 1.36.0` · `ashr 2.2-63` |
| Import and annotations | `tximport 1.42.0` · `tximeta 1.32.0` · `GenomicFeatures 1.66.0` · `GenomicAlignments 1.50.0` · `Rsamtools 2.30.0` · `txdbmaker 1.9.0` · `GenomeInfoDbData 1.2.15` |
| Variation and models | `sva 3.59.0` · `RUVSeq 1.48.0` · `matrixStats 1.5.0` |
| Networks and pathways | `corto 1.4.1` · `GENIE3 1.36.0` · `STRINGdb 2.26.0` · `pathview 1.54.0` · `GOplot 1.0.2` |
| Plots | `ggplot2 4.0.4` · `pheatmap 1.0.13` · `ComplexHeatmap 2.30.0` · `geneplotter 1.92.0` · `plotrix 3.8-16` |
| Files and reports | `readr 2.2.0` · `data.table 1.18.6.1` · `jsonlite 2.0.0` · `rmarkdown 2.32` · `optparse 1.8.2` · `pbapply 1.7-5` |

- **Import and analysis** — `rnaseq-tximport`, `rnaseq-tximeta`, `rnaseq-deseq2`, `rnaseq-dexseq` and `rnaseq-pca`.
- **Versions and data** — `rnaseq-runtime-info` reports versions. `rnaseq-resources` handles separately prepared references.

Example data for corto and plotrix are omitted. Native tximeta may contact remote services for annotations. The `rnaseq-tximeta` helper uses prepared local resources. STRINGdb may contact STRING. Pathview can download missing files and overwrite plots. Check the licensing of external data and GENIE3 before redistribution.

**Other installed R packages**

- **A–C** — `abind 1.4-8`, `annotate 1.92.0`, `AnnotationDbi 1.75.2`, `AnnotationFilter 1.38.0`, `AnnotationHub 4.4.0`, `aroma.light 3.44.0`, `askpass 1.2.1`, `base 4.6.2`, `base64enc 0.1-6`, `bbmle 1.0.26`, `bdsmatrix 1.3-7`, `BH 1.90.0-1`, `Biobase 2.74.0`, `BiocBaseUtils 1.16.0`, `BiocFileCache 3.4.0`, `BiocGenerics 0.60.0`, `BiocIO 1.24.0`, `BiocManager 1.30.27`, `BiocParallel 1.48.0`, `BiocVersion 3.24.0`, `biomaRt 2.69.3`, `Biostrings 2.82.0`, `bit 4.6.0`, `bit64 4.8.6`, `bitops 1.1-0`, `blob 1.3.0`, `blockmodeling 1.1.9`, `boot 1.3-32`, `brew 1.0-10`, `brio 1.1.5`, `bslib 0.12.0`, `cachem 1.1.0`, `callr 3.8.0`, `caTools 1.18.5`, `chron 2.3-64`, `cigarillo 1.4.0`, `circlize 0.4.18`, `class 7.3-24`, `cli 3.6.6`, `clipr 0.8.1`, `clue 0.3-68`, `cluster 2.1.8.3`, `coda 0.19-4.1`, `codetools 0.2-20`, `colorspace 2.1-4`, `commonmark 2.0.0`, `compiler 4.6.2`, `cpp11 0.5.5`, `crayon 1.5.3`, `credentials 2.0.3`, `curl 8.2.0`.
- **D–H** — `datasets 4.6.2`, `DBI 1.3.0`, `dbplyr 2.6.0`, `DelayedArray 0.40.0`, `deldir 2.0-4`, `desc 1.4.3`, `devtools 2.5.2`, `diffobj 0.3.10`, `digest 0.6.39`, `docopt 0.7.2`, `doParallel 1.0.17`, `downlit 0.4.5`, `dplyr 1.2.1`, `EDASeq 2.48.0`, `ellipsis 0.3.3`, `emdbook 1.3.14`, `ensembldb 2.38.0`, `etrunct 0.1`, `evaluate 1.0.5`, `fansi 1.0.7`, `farver 2.1.2`, `fastmap 1.2.0`, `filelock 1.0.3`, `fontawesome 0.5.3`, `foreach 1.5.2`, `foreign 0.8-92`, `formatR 1.14`, `fs 2.1.0`, `futile.logger 1.4.9`, `futile.options 1.0.1`, `genefilter 1.96.0`, `generics 0.1.4`, `GenomeInfoDb 1.50.0`, `GenomicRanges 1.66.0`, `gert 2.5.0`, `GetoptLong 1.1.1`, `ggdendro 0.2.0`, `gh 1.6.1`, `gitcreds 0.1.2`, `GlobalOptions 0.1.4`, `glue 1.8.1`, `gplots 3.3.0`, `graph 1.92.0`, `graphics 4.6.2`, `grDevices 4.6.2`, `grid 4.6.2`, `gridExtra 2.3.1`, `gsubfn 0.7`, `gtable 0.3.6`, `gtools 3.9.5`, `hash 2.2.6.4`, `highr 0.12`, `hms 1.1.4`, `htmltools 0.5.9`, `htmlwidgets 1.6.4`, `httpuv 1.6.17`, `httr 1.4.9`, `httr2 1.3.0`, `hwriter 1.3.2.1`.
- **I–P** — `igraph 2.3.4`, `ini 0.3.1`, `interp 1.1-6`, `invgamma 1.2`, `IRanges 2.48.0`, `irlba 2.4.1`, `isoband 0.3.0`, `iterators 1.0.14`, `jpeg 0.1-11`, `jquerylib 0.1.4`, `KEGGgraph 1.74.0`, `KEGGREST 1.54.0`, `KernSmooth 2.23-27`, `knitr 1.52`, `labeling 0.4.3`, `lambda.r 1.2.6`, `later 1.4.8`, `lattice 0.23-1`, `latticeExtra 0.6-31`, `lazyeval 0.2.3`, `lifecycle 1.0.5`, `littler 0.3.24`, `locfit 1.5-9.12`, `magrittr 2.0.5`, `MASS 7.3-66`, `Matrix 1.7-6`, `MatrixGenerics 1.26.0`, `memoise 2.0.1`, `methods 4.6.2`, `mgcv 1.9-5`, `mime 0.13`, `miniUI 0.1.2`, `mixsqp 0.3-54`, `mvtnorm 1.5-0`, `nlme 3.1-172`, `nnet 7.3-21`, `numDeriv 2016.8-1.1`, `openssl 2.6.0`, `org.Hs.eg.db 3.24.6`, `otel 0.3.0`, `pak 0.11.2`, `parallel 4.6.2`, `pillar 1.11.1`, `pkgbuild 1.4.8`, `pkgconfig 2.0.3`, `pkgdown 2.2.1`, `pkgload 1.5.3`, `plyr 1.8.9`, `png 0.1-9`, `praise 1.0.0`, `preprocessCore 1.76.0`, `prettyunits 1.2.0`, `processx 3.10.0`, `profvis 0.4.0`, `progress 1.2.3`, `promises 1.5.0`, `ProtGenerics 1.46.0`, `proto 1.0.0`, `ps 1.9.3`, `purrr 1.2.2`, `pwalign 1.10.0`.
- **Q–S** — `R.methodsS3 1.8.2`, `R.oo 1.27.1`, `R.utils 2.13.0`, `R6 2.6.1`, `ragg 1.5.2`, `rappdirs 0.3.4`, `rcmdcheck 1.4.0`, `RColorBrewer 1.1-3`, `Rcpp 1.1.2`, `RcppArmadillo 15.8.0-1`, `RcppEigen 0.3.4.0.2`, `RcppNumerical 0.7-0`, `RCurl 1.98-1.20`, `rdtools 0.1.0`, `reshape2 1.4.5`, `restfulr 0.0.17`, `Rgraphviz 2.58.0`, `Rhtslib 3.10.0`, `rjson 0.2.23`, `rlang 1.3.0`, `roxygen2 8.1.1`, `rpart 4.1.27`, `rprojroot 2.1.1`, `RSQLite 3.53.3`, `rstudioapi 0.19.0`, `rtracklayer 1.73.0`, `rversions 3.0.0`, `S4Arrays 1.14.0`, `S4Vectors 0.52.0`, `S7 1.0.0`, `sass 0.5.0`, `scales 1.4.0`, `Seqinfo 1.4.0`, `sessioninfo 1.2.4`, `shape 1.4.6.1`, `shiny 1.15.0`, `ShortRead 1.72.0`, `snow 0.4-4`, `sourcetools 0.1.7-2`, `SparseArray 1.13.5`, `spatial 7.3-19`, `splines 4.6.2`, `sqldf 0.4-12`, `SQUAREM 2026.1`, `statmod 1.5.2`, `stats 4.6.2`, `stats4 4.6.2`, `stringi 1.8.9`, `stringr 1.6.0`, `SummarizedExperiment 1.44.0`, `survival 3.8-13`, `sys 3.4.3`, `systemfonts 1.3.4`.
- **T–Z** — `tcltk 4.6.2`, `testthat 3.3.2`, `textshaping 1.1.0`, `tibble 3.3.1`, `tidyr 1.3.2`, `tidyselect 1.2.1`, `tinytex 0.61`, `tools 4.6.2`, `truncnorm 1.0-9`, `tzdb 0.5.0`, `UCSC.utils 1.10.0`, `urlchecker 2.0.0`, `usethis 3.2.2`, `utf8 1.2.6`, `utils 4.6.2`, `vctrs 0.7.3`, `viridisLite 0.4.3`, `vroom 1.7.1`, `waldo 0.6.2`, `watcher 0.2.2`, `whisker 0.4.1`, `withr 3.0.3`, `xfun 0.62`, `XML 3.99-0.25`, `xml2 1.6.0`, `xopen 1.0.1`, `xtable 1.8-8`, `XVector 0.54.0`, `yaml 2.3.12`, `zip 3.0.2`.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install bioconductor-rnaseq 3.24-r4
```

## Data and Databases

<details>
<summary>Annotation resources and offline tximeta</summary>

### Annotation resources and offline tximeta

Count/metadata/quantification/tx2gene files are project inputs. GTF annotations
and derived TxDb databases are independently fixed reusable members.
The image includes org.Hs.eg.db 3.24.6 for pathview. It supplies no prepared
tximeta reference member. Select the files matching your own inputs.

Full tximeta is retained. Its ordinary R API may download annotations,
AnnotationHub records, sequence information or FASTA; BiocFileCache needs
writes. A raw upstream cache is not a portable read-only shared library.
The offline entry uses public builders, makeLinkedTxome, tximeta and optionally
summarizeToGene; no upstream algorithm is patched.

#### Explicit reference recipe

Prepare a JSON recipe for the exact GTF and Salmon index used for your data.
Every field below is required; values are user-selected, not a default organism
or reference. Repeat --recipe FILE to install only those explicit members.

| Field | Meaning |
| --- | --- |
| id, version | Immutable safe member ID (e.g. reference-v1), reference version |
| filename | Original .gtf or .gtf.gz filename |
| url, sha256, size | Fixed HTTPS GTF URL, lowercase SHA256, exact bytes |
| fasta_url | Indexed transcript FASTA provenance URL; not downloaded |
| digest | Salmon aux_info/meta_info.json index_seq_hash (or index SeqHash) |
| index_name | Name of that Salmon index |
| source | GENCODE, LocalGENCODE or LocalEnsembl; preserve true provenance |
| organism, release, genome | Metadata matching the annotation and index |
| license, attribution | Data terms/source attribution, separate from software license |
| prepare_bytes | Estimated peak preparation bytes, positive and at least size |

Use versioned URLs, not latest aliases. Compute SHA256 and size from a trusted,
provider-verified GTF, e.g. shasum -a 256 reference.gtf.gz and
wc -c < reference.gtf.gz. Do not invent values. Preparation uses upstream TxDb
construction; LocalEnsembl retains upstream transcript-version handling.
The plain Ensembl source's EnsDb builder can implicitly fetch additional
chromosome data; the offline helper rejects that source instead of silently
changing it. Explicitly choose upstream's recommended LocalEnsembl semantics
for a local Ensembl GTF, or use the retained full R API if you need EnsDb.
Checksums prove identity, not biological
suitability; the import also checks every Salmon digest and upstream transcript
matching.

[GENCODE data access](https://www.gencodegenes.org/pages/data_access.html) and
[Ensembl data terms](https://www.ensembl.org/info/about/legal/disclaimer.html)
permit open access/use, subject to provider/third-party terms and attribution.
Check the exact member's terms before site sharing or redistribution. A custom
recipe does not grant additional rights.

#### Personal installation

Run from the directory containing reference.json. The helper runs in the
container; host Python 3 is needed only for automatic discovery validation.

    rnaseq_parent="$HOME/.local/share/taffish/databases/bioconductor-rnaseq"
    mkdir -p "$rnaseq_parent"
    rnaseq_root="$rnaseq_parent/3.24"
    TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 taf-bioconductor-rnaseq rnaseq-resources \
      --db-root "\"$rnaseq_root\"" --recipe reference.json --dry-run

    # Choose ONE backend; install as the invoking user, not container root.
    TAFFISH_CONTAINER_BACKEND=docker TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 \
    TAFFISH_DOCKER_RUN_ARGS="--user $(id -u):$(id -g) --volume=\"$rnaseq_parent:/resource-setup\"" \
    taf-bioconductor-rnaseq rnaseq-resources --db-root /resource-setup/3.24 \
      --recipe reference.json --allow-network

    TAFFISH_CONTAINER_BACKEND=podman TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 \
    TAFFISH_PODMAN_RUN_ARGS="--userns keep-id --user $(id -u):$(id -g) --volume=\"$rnaseq_parent:/resource-setup\"" \
    taf-bioconductor-rnaseq rnaseq-resources --db-root /resource-setup/3.24 \
      --recipe reference.json --allow-network

    TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 \
    TAFFISH_APPTAINER_RUN_ARGS="--bind=\"$rnaseq_parent:/resource-setup\"" \
    taf-bioconductor-rnaseq rnaseq-resources --db-root /resource-setup/3.24 \
      --recipe reference.json --allow-network

For an offline source, replace --allow-network with --archive-dir archives;
that directory must contain the exact named GTF. Without either, only an
already verified source cache can be reused. Setup requires a writable root
parent. Docker/Podman operators should select their ordinary UID/GID for
host-owned files, as in the site examples. Apptainer uses its invoking user.

#### Site installation by an administrator

An administrator creates a dedicated parent owned by the installing account.
Ordinary users subsequently read members, not the private setup cache.

    rnaseq_site=/usr/local/share/taffish/databases/bioconductor-rnaseq
    sudo install -d -m 0755 -o "$(id -u)" -g "$(id -g)" "$rnaseq_site"

    # Choose ONE backend; reference.json is in the current working directory.
    TAFFISH_CONTAINER_BACKEND=docker TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 \
    TAFFISH_DOCKER_RUN_ARGS="--user $(id -u):$(id -g) --volume=$rnaseq_site:/resource-setup" \
    taf-bioconductor-rnaseq rnaseq-resources --db-root /resource-setup/3.24 \
      --recipe reference.json --allow-network

    TAFFISH_CONTAINER_BACKEND=podman TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 \
    TAFFISH_PODMAN_RUN_ARGS="--userns keep-id --user $(id -u):$(id -g) --volume=$rnaseq_site:/resource-setup" \
    taf-bioconductor-rnaseq rnaseq-resources --db-root /resource-setup/3.24 \
      --recipe reference.json --allow-network

    TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_RNASEQ_DB_AUTO_MOUNT=0 \
    TAFFISH_APPTAINER_RUN_ARGS="--bind=$rnaseq_site:/resource-setup" \
    taf-bioconductor-rnaseq rnaseq-resources --db-root /resource-setup/3.24 \
      --recipe reference.json --allow-network

The same procedure supports `/opt/taffish/databases/bioconductor-rnaseq`.
Member directories use mode 0755 and files use 0644. Setup caches belong to
the installing user and use mode 0700. Setup does not recursively change
permissions on existing parent directories. Avoid commas and colons in
root paths.

#### Discovery, verification and analysis

Priority: explicit TAFFISH_RNASEQ_DB_PATH, then personal
$HOME/.local/share/taffish/databases/bioconductor-rnaseq/3.24,
/usr/local/share/taffish/databases/bioconductor-rnaseq/3.24, then
/opt/taffish/databases/bioconductor-rnaseq/3.24. The first existing root must
validate completely; a broken high-priority root does not fall through.
Valid root symlinks resolve physically; dangling links fail.

All backends expose that verified root read-only at /rnaseq-resources.
Discovery never selects a member or changes upstream arguments.

    taf-bioconductor-rnaseq rnaseq-resources --db-root /rnaseq-resources --verify
    taf-bioconductor-rnaseq rnaseq-tximeta --samples quant_samples.tsv \
      --resource reference-v1 --gene-level --outdir annotated

Keep quant.sf with aux_info/meta_info.json. The helper checks every sample's
index digest, copies the database to a unique private cache and uses
useHub=FALSE, skipSeqinfo=TRUE. There is no network fallback. Remote chromosome
lengths and FASTA retrieval are not performed; lengths may be unknown.
Without --gene-level, results stay at upstream transcript level.

Outputs: tximeta.rds, assay TSVs, ranges.tsv, samples.resolved.tsv, resource.json
and sessionInfo.txt. The output path must be new. Private caches are removed
after child exit and handled interruption; SIGKILL may leave a private temporary
directory for manual inspection.

Manual fallback: set TAFFISH_RNASEQ_DB_AUTO_MOUNT=0, bind a prepared root
read-only and pass its container path to --db-root. Use Docker/Podman
--volume=/host/root:/annotations:ro or Apptainer
--bind=/host/root:/annotations:ro in the corresponding RUN_ARGS above.
Container-side verification still checks the whole library.

#### Recovery and storage

Run rnaseq-resources --dry-run with the recipes and --db-root to inspect
identity, licence, bytes and network policy without setup writes or downloads.
Run --verify separately with --db-root. It takes precedence over --dry-run
and recipe selection and checks only installed members. Compare the returned
IDs with the requested list. Recipe validation precedes installation.
Installation then proceeds one member at a time. A failure obtaining a later
source leaves earlier successful installs in place. Correct the failed source
and retry the missing members.

An exclusive install.active claim serializes setup per root, with
flock as a secondary check (some host shares do not enforce advisory locks).
Concurrent setup fails clearly. Handled interruption releases only the current
claim. After SIGKILL or a crash, first confirm no installer is active, then move
the stale claim aside for inspection; --force never removes it automatically.
Downloads use bounded retries/resumption followed by full size/SHA256 checks.
Space preflight reserves source cache, staging, prepare_bytes and 64 MiB;
the estimate is not a disk quota.

Existing members are never replaced. Valid repeats are no-ops; corrupt members
or siblings fail even when unselected. Inspect the private download cache
before retrying. Without --force an interrupted HTTPS download can resume if
the server supports it. For a missing member, rnaseq-resources --force can
discard a short, resumable `.partial` file, a corrupt download or an invalid
completed partial. This can happen before checking free space or obtaining
a replacement, even when network access is disabled. Back up needed cache
files first. Retry without --force to preserve the chance to resume, or
supply a verified local source with --archive-dir. The flag leaves installed
members and old staging directories in place.

Publication uses no-replace promotion or READY-last exclusive creation.
Readers verify the complete inventory, preparation identity and source checksum.
Cleanup is descriptor-relative and restricted to the new transaction.
Unexpected replacements and previous staging are retained with diagnostics.
Restore damaged libraries from verified backups or use a new root/member ID.

</details>

## Quick Start

Use a transformed expression matrix (`vst_matrix.tsv`) with samples in columns and a matching `samples.tsv` with `sample` and `condition` columns. Run where you can create a new `pca/` directory.

```sh
taf-bioconductor-rnaseq-v3.24-r4 rnaseq-pca --matrix vst_matrix.tsv \
  --metadata samples.tsv --group-column condition --outdir pca
```

Open `pca/pca_plot.pdf` to compare samples by condition and read `pca/pca_variance.tsv` for the variance explained by each component.

## Usage

Use `rnaseq-pca` for an expression matrix, `rnaseq-deseq2` for a count matrix and contrast, or `Rscript` for your own analysis.

<details>
<summary>Install and usage</summary>

Run `taf update` to refresh your local TAFFISH Index. Install the
indexed `3.24-r4` revision with
`taf install bioconductor-rnaseq 3.24-r4`.

Use `taf-bioconductor-rnaseq-v3.24-r4` to select it explicitly. Examples
using `taf-bioconductor-rnaseq` assume that the unversioned command points
to this revision. Check the wrapper version with `taf-bioconductor-rnaseq --version`.

Use the first two commands below for wrapper help and Rscript help,
respectively. The remaining commands report the R version, list runtime
components and run a script you supply.

    taf-bioconductor-rnaseq --help
    taf-bioconductor-rnaseq -- --help
    taf-bioconductor-rnaseq Rscript --version
    taf-bioconductor-rnaseq rnaseq-runtime-info
    taf-bioconductor-rnaseq Rscript analysis.R

Automatic command mode runs the named executable in the same image.
The wrapper option `--compile` prints the generated shell command without
running it.

TAFFISH 0.13.0 joins arguments with spaces to form shell command text.
Use only trusted commands, paths and inputs. Your own shell can expand
`$x` inside double quotes before TAFFISH sees the command, even if those
quotes enclose literal single quote characters. In these examples the
outer single quotes preserve the inner double quotes, which keep ordinary
spaces together in the generated shell.

    taf-bioconductor-rnaseq Rscript '"my analysis.R"'
    taf-bioconductor-rnaseq rnaseq-deseq2 --counts '"count matrix.tsv"' \
      --metadata samples.tsv --design '"~ condition"' \
      --contrast condition:treated:control --outdir '"DE results"'

#### Choosing the Rscript input

Name Rscript before a script path. A bare first name selects an executable,
even after the wrapper's -- separator. Missing inner quotes can split a
path or cause a syntax error, including in `--file=` or a repeated `--recipe`.
Keep names simple. Quotes that group spaces can still allow shell expansion.

**Prefer a trusted script for R code.** Save the following line as `check.R`.

    d <- list(x = 7L); dput(d$x)

Both calls below should print `7L`. The second feeds a finite stream from
your shell. Use `Rscript -` this way only when the generated command leaves
stdin available to R.

    taf-bioconductor-rnaseq-v3.24-r4 Rscript --vanilla check.R
    taf-bioconductor-rnaseq-v3.24-r4 Rscript --vanilla - < check.R

**Check inline code before running it.** Both explicit `Rscript -e` and
the default `-e` route pass through the shell. Inspect `--compile` with the
same arguments and backend. A simple command can run directly. In that
case single quotes that reach the generated shell protect a literal `$x`.
Characters such as `<` in `<-`, `;` or `|` anywhere in the command, even
inside quotes, can switch it to a here-document (heredoc).

With the default `bash <<EOF`, the host shell expands `$x` in the body
before the container shell reads its single quotes. If `x` is unset,
`dput(d$x)` in the example above can become `dput(d)` and print
`list(x = 7L)` with exit status 0. A set variable can insert other text.
The heredoc also takes over stdin, so even a trailing argument can prevent
`Rscript -` from receiving piped code. Use the script form above for complex
commands. Check both output streams and the actual result even on success.

**Native Rscript limits** also apply after shell parsing.

- R decodes `~+~`, `~n~` and `~t~` in source paths and inline -e code as a
  space, newline and tab. For example, `item~+~x.R` ran `item x.R` when both
  files existed. Check every path component. Avoid those sequences in the
  script path. Use a script for literal code. Ordinary
  trailing data arguments preserved the sequences in the test.
- R can skip a long expression with only a warning on stdout. A single -e
  failed to print a string of 12,111 characters. When two consecutive -e
  expressions each tried to print a 6,300-character string, only the first
  ran. These examples do not establish a cutoff. Keep the combined code
  short or use a script.
- Empty `--encoding=` or `--gui=` can consume the next -e and ignore its
  expression. Both returned 0 with empty stdin. With input available,
  the encoding case failed on encoding `-e` and the GUI case executed stdin.
  Omit these options or supply valid attached values such as `--encoding=UTF-8`
  and `--gui=x11` where appropriate.

Choose a single source. A leading --args makes later selectors data and
can leave R reading stdin. A leading --interactive can read the console
instead of a later script or expression. With --file=option.R followed by
a positional dash, R read option.R. Placing --interactive before that file
option selected console input. Reversing the two options selected the file.
A named --file= conflicts with -e, while --file=- allowed -e to run in this
build. Prefer a single positional script. Avoid passing unused input to the
process.

#### Analysis helpers

    taf-bioconductor-rnaseq rnaseq-deseq2 --counts counts.tsv \
      --metadata samples.tsv --design '"~ condition"' \
      --contrast condition:treated:control --outdir deseq2
    taf-bioconductor-rnaseq rnaseq-tximport --samples quant_samples.tsv \
      --tx2gene tx2gene.tsv --type salmon --outdir tximport
    taf-bioconductor-rnaseq rnaseq-pca --matrix vst_matrix.tsv \
      --metadata samples.tsv --group-column condition --outdir pca

- DESeq2 takes a feature-by-sample count matrix and metadata with a sample
  column. It rounds numeric input to counts, using the supplied design and
  contrast (numerator versus denominator). Choose biological settings yourself.
  --lfc-shrink none|ashr|apeglm is explicit; apeglm requires --coef.
  The existing prefilter falls back to all genes if fewer than two pass.
  When both --coef and --contrast are present, a valid coefficient selects
  the result, but a malformed contrast can still stop the run. Prefer one.
  For rnaseq-deseq2, avoid `-2147483648` for --min-count and --min-samples.
  The parser warns that it expected an integer but can pass text to the
  filter and still exit 0. Use ordinary integer cutoffs. Check that min_count
  and min_samples are numbers in run.manifest.json and compare row IDs in
  results.tsv with the intended filter, accounting for the fallback above.
- tximport takes sample/file and tx_id/gene_id tables. Quantification paths are
  relative to the sample-table directory. Select --type for the actual producer;
  this helper does not run that producer. If a requested mapping column is
  missing, the helper can use the first two columns. Check headers and order.
- PCA takes an expression matrix and optional matched metadata. Use --log2 only
  when appropriate; do not re-transform an already transformed matrix.
- Each helper's --help lists its options. These wrappers do not replace
  experimental design, quality control or scientific validation.

Output names:

- DESeq2: results.tsv, normalized_counts.tsv, vst_matrix.tsv, pca.tsv,
  pca_plot.pdf, ma_plot.pdf.
- tximport: counts.tsv, abundance.tsv, length.tsv, tximport.rds,
  samples.resolved.tsv.
- PCA: pca_scores.tsv, pca_variance.tsv, top_variable_matrix.tsv, pca_plot.pdf.
- These three also write versions.tsv, run.manifest.json and sessionInfo.txt.
  Nonempty output directories require explicit --force. Force overwrites helper
  output names, preserves unrelated files and is **not transactional**. Failures
  may leave partial results. Use a new directory and keep inputs separate
  from output files.

#### rnaseq-tximport options and output checks

Use complete option names. The installed parser accepts unique fragments.
A trailing --version matches --ignore-tx-version. With valid inputs this can
ignore version suffixes, run the import and write output files, including
overwrites when --force is also used. Query package versions with
rnaseq-runtime-info or the launcher's leading --version for the TAFFISH
release. Inspect command_args and parameters.ignore_tx_version in
run.manifest.json and verify the IDs and values in counts.tsv.

Use matching producer files and a fresh directory. This table writer expects
counts, abundance and length matrices it can turn into data frames. A tested
`--type alevin` input produced sparse dgTMatrix counts in the R library but
failed in the helper before counts.tsv, leaving an empty directory.
`--type none` needs an importer and column settings, and
`--counts-from-abundance dtuScaledTPM` requires txOut. The helper does not
expose those controls. For these cases use the tximport R API via Rscript
and check the returned object's class and available components before export.

#### DEXSeq differential exon usage

The helper follows the [DEXSeq 1.60.0 R workflow](https://bioconductor.org/packages/3.24/bioc/html/DEXSeq.html).
Use the versioned launcher to check the package or run the helper.

    taf-bioconductor-rnaseq-v3.24-r4 Rscript -e "'packageVersion(\"DEXSeq\")'"
    taf-bioconductor-rnaseq-v3.24-r4 rnaseq-dexseq --help
    taf-bioconductor-rnaseq-v3.24-r4 rnaseq-dexseq --gtf parts.gtf \
      --samples bam.tsv --contrast condition:B:A --gene G1 --outdir deu

The example above retains the single-end, unstranded call with a combined plot.
For paired inputs, run statistics first. Run the second command with just
a trusted results object to choose a gene later.

    taf-bioconductor-rnaseq-v3.24-r4 rnaseq-dexseq --gtf parts.gtf \
      --samples pair-samples.tsv --contrast condition:B:A --paired --outdir paired
    taf-bioconductor-rnaseq-v3.24-r4 rnaseq-dexseq --plot-from paired/dexseq.rds \
      --gene G2 --outdir plot

Supply a local GTF with gene_id and transcript_id on exon rows. The TSV
takes exactly three tab-separated columns named sample, condition and file.
File paths are absolute or relative to the table. For example, the rows of
a synthetic table can look like this.

    sample	condition	file
    sB1	B	mock/sB1.bam
    sA1	A	mock/sA1.bam
    sA2	A	mock/sA2.bam
    sB2	B	mock/sB2.bam
    sB3	B	mock/sB3.bam
    sA3	A	mock/sA3.bam

Use distinct sample IDs and BAMs, with at least two independent replicates
per condition. Sample IDs cannot be groupID or featureID. Start each
condition label with a letter, use only ASCII letters and digits, and avoid
DEXSeq result column names. Gene IDs must have no whitespace or colon.
Use matching reference and sequence names. The helper checks for shared
names and rejects mapped alignments that disagree with the selected layout,
including mixed layouts. It cannot establish reference identity, sample
independence or the original strand protocol.

| Option | Counting rule |
| --- | --- |
| Without --paired | Each mapped single-end alignment. The existing flag policy is unchanged. |
| --paired | Count one fragment per complete proper primary mate pair on opposite strands of the same sequence. |
| --strand unstranded (default) | Ignore the feature strand. |
| --strand forward | Match the read strand or, for a pair, the strand of mate 1 (SAM first-segment flag). |
| --strand reverse | Match the opposite strand, equivalent to mate 2 for retained pairs. |

Mate order follows the SAM flags even when mate 2 appears first in the file.
Rsamtools groups records by mate information, including query name,
reciprocal positions and flags. Only unambiguous two-record matches with
the proper-pair bit on both ends qualify. Pairs with an unmapped or
missing mate, same-strand pairs, secondary and supplementary pairs are
excluded. Duplicate and QC flags add no filter. Supply one primary pair per
fragment with valid mate metadata. No molecular deduplication is performed.

- Use local inputs. No aligner or annotation database is required.
  txdbmaker constructs a local TxDb. GenomicFeatures::exonicParts keeps
  parts linked to one gene. GenomicAlignments::summarizeOverlaps applies
  Union with inter.feature=TRUE to the aligned blocks, excluding the gap
  between mates. A unit touching just one eligible part counts once even
  when both mates overlap it. Units touching several eligible parts are
  excluded. A sample with zero assigned units fails. Check count, paired,
  strand, orientation, filter and versions in run.manifest.json.
- DEXSeqDataSetFromSE assigns feature IDs within genes. The full model is
  `~ sample + exon + condition:exon`, the reduced model `~ sample + exon`.
  DEXSeq estimates size factors and dispersions, runs testForDEU and
  estimates fold changes with an explicit denominator. For B:A the sign
  refers to B relative to A. The likelihood-ratio test is nondirectional.
- DEXSeqResults uses independentFiltering=FALSE here. Read padj as the
  Benjamini-Hochberg adjusted exon-level p-value, preserving upstream
  missing values. The helper makes no gene-level significance call.

Join the following TSVs on **groupID and featureID**. IDs can repeat
across genes. parts.tsv has sequence, 1-based inclusive start/end and
strand. counts.tsv lists raw counts in sample-table order. results.tsv
includes these coordinates, exonBaseMean, dispersion, stat, pvalue, padj,
numerator, denominator and log2fold. dexseq.rds stores the native results.
Without --gene the analysis stops after writing statistics. Add --gene
for a normalized count plot (gene.pdf) or use --plot-from to produce just
gene.pdf in a fresh directory. Use the exact ID of a gene with at least
two counted parts. Plot-only takes --plot-from, --gene and --outdir. It
does not read the GTF, sample table or BAMs or refit the model. Load only
trusted dexseq.rds objects generated by this runtime. A missing gene,
unusable object or rendering error returns a failure. With a combined
call the statistics are written before plotting. If reported as saved,
check the files and retry plotting from the RDS in a new directory.
samples.resolved.tsv, sessionInfo.txt and run.manifest.json record input
paths, versions and settings.

When a parametric dispersion trend cannot be fitted, the upstream estimator
can switch to local fitting. For nonparametric fits DEXSeq 1.60.0 warns of
log2(x+1) but its display transform actually uses log10(x+1). The warning
can recur during plotting. This affects display spacing and the per-group
transformed estimates in the native object. Read counts.tsv for raw values
and results.tsv for the separate log2fold coefficient and adjusted p-values.
Do not estimate fold changes by measuring the plot.

Use a fresh output path under an existing directory. The helper refuses
existing paths. Failed writes can leave partial files. Check exit status
and retry with a new path after correcting the cause. Select a suitable
design and inputs yourself. Other designs and counting modes require a
custom R script. This entry does not invoke the optional Python scripts
or require HTSeq.

#### Native corto 1.4.1

Run `taf-bioconductor-rnaseq-v3.24-r4 Rscript corto.R` in a new working
directory. This example uses arbitrary numeric rows. Save it as corto.R.
Existing corto.rds would be replaced by saveRDS.

    x <- seq_len(30)
    m <- rbind(U=x, V=rep(c(-1,1), 15), P=x + sin(x)/4, M=-x + cos(x)/4,
               Q=rep(c(-3,3),15) + sin(x)/5)
    colnames(m) <- paste0("s", x)
    set.seed(18)
    z <- corto::corto(m, c("U", "V"), nbootstraps=3, p=0.01, nthreads=1)
    saveRDS(z, "corto.rds")
    print(z)

Read tfmode and likelihood per centroid. The native call uses a local R
worker even with one thread. Allow loopback in the container. Bootstrapped
values can vary. Example input bundles and vignettes from corto and example
datasets from plotrix are omitted. Help examples that load them require
separate, authorized inputs. The runtime keeps the original R functions,
help pages and citations.

#### Five additional R packages

Use these packages directly from a trusted R script in a new working
directory. They share the existing R library and do not add a command,
database installer or service. `rnaseq-runtime-info` lists their versions.

| Package | Local call and inputs | Check the result |
| --- | --- | --- |
| [pathview 1.54.0](https://bioconductor.org/packages/3.24/bioc/html/pathview.html) | Load pathview first. Supply authorized local XML and PNG files in kegg.dir and values named with matching IDs. | For one map in native mode, check the returned mapping, matched IDs and newly rendered PNG. |
| [GENIE3 1.36.0](https://bioconductor.org/packages/3.24/bioc/html/GENIE3.html) | GENIE3::GENIE3 takes a numeric matrix with unique row names. | Inspect the named weight matrix and GENIE3::getLinkList output. |
| [STRINGdb 2.26.0](https://bioconductor.org/packages/3.24/bioc/html/STRINGdb.html) | Create a STRINGdb object with a known database version and an explicit input_directory. | Check the local graph, including the combined score cutoff and IDs. |
| [GOplot 1.0.2](https://CRAN.R-project.org/package=GOplot) | GOplot::circle_dat combines terms and scores. GOplot::GOBar draws the resulting table. | Match IDs and counts before printing the plot to a graphics device. |
| [EBSeq 2.12.0](https://bioconductor.org/packages/3.24/bioc/html/EBSeq.html) | EBSeq::MedianNorm takes a numeric matrix with multiple columns. | Check finite size factors and the dimensions returned by EBSeq::GetNormalizedMat. |

For a small numeric check, save these lines as numbers.R and run
`taf-bioconductor-rnaseq-v3.24-r4 Rscript --vanilla numbers.R`.

    z <- outer(1:5, c(1, 2, 4))
    sf <- EBSeq::MedianNorm(z)
    print(sf)
    stopifnot(max(abs(sf - c(.5, 1, 2))) < 1e-10)

This prints 0.5, 1 and 2 without writing a file. Use scripts for expressions
containing dollar signs or shell metacharacters. See the quoting notes above.

##### Local files and network access

For pathview, load `library(pathview)` and use the same species code and
five-digit identifier for the input pair, for example ko99999.xml and
ko99999.png for a local test. In native mode the first is a KGML document
and the second supplies the base image with matching coordinates. Set
`kegg.dir` to the directory containing both files. Use compatible identifiers
to avoid online conversions. Give `out.suffix` a fresh name. The result for
a single value column is written in the working directory, for example
ko99999.test.png with suffix test. Existing output can be replaced.
A missing member can trigger a download. A skipped map, including too few
mappable nodes, can return numeric zero while Rscript exits successfully.
Check for a list, the expected entries in plot.data.gene or plot.data.cpd
and a new readable image. Preserve originals outside the output directory.
On a blank image with no black pixels in the selected regions, native
pathview can warn about row counts in cbind(blk.ind, j). Check the
mapping table and rendered regions before relying on the output.

STRINGdb can look up an omitted or unknown version online. For a local
functional graph, select a known version, such as 12.5, and supply a
nonempty matching links file in input_directory. For threshold 500 the
default combined-only mode looks for SPECIES.protein.links.v12.5.min500.txt.gz.
Replace SPECIES with the numeric ID. The space-delimited table has
protein1, protein2 and combined_score columns. Missing or empty files can
trigger a download. Other methods may request additional files or send
identifiers and settings to STRING. Verify the provenance and contents of
any cache before reuse. A nonempty file alone does not validate its data.

Use only authorized files. Place them under the working directory or
bind a trusted directory read-only at /inputs, using
`--volume=/absolute/host/path:/inputs:ro` for Docker or Podman and
`--bind=/absolute/host/path:/inputs:ro` for Apptainer in the appropriate
TAFFISH run arguments. To require isolation, include `--network none` for
Docker or Podman, or `--net --network none` for Apptainer where supported.
The helper annotation mount below does not manage these package caches.

##### Rights and citations

The image retains the **22 unmodified source archives added in 3.24-r4**:
the five packages above and their 17 new dependencies, including the
examples, data, documentation and notices supplied in those archives.
This set does not cover the entire R installation. See
[License and citation](#license-and-citation) for the earlier packages,
including the source subsets for corto and plotrix.

Under `/opt/bioconductor-rnaseq/`, `sources/` contains the archives,
`sources-r4.tsv` lists the 22 package names, versions, SHA-256 checksums
and repository URLs, and `SOURCES.txt` identifies authors, notices and
reinstallation instructions. Review each package's `DESCRIPTION`, source
notices and `citation(package)` in R. Before redistributing an image or its
components, check the terms for source and binary distribution and retain
the applicable notices, corresponding source and build instructions.

Check the terms for bundled data and documentation separately from those
for new downloads, external services and sharing results.

- Formally cite [Luo and Brouwer (2013)](https://doi.org/10.1093/bioinformatics/btt285)
  for pathview. The pathview and KEGGgraph packages declare
  GPL-3.0-or-later and GPL-2.0-or-later, respectively. Their archives
  include KGML examples and mapping tables. The pathview archive also
  includes a PNG, and the graph package includes KEGG-derived examples
  such as `MAPKsig`. Consult the [KEGG terms](https://www.kegg.jp/kegg/legal.html)
  for permitted uses, services, commercial use and redistribution. Check
  the [API conditions](https://www.kegg.jp/kegg/rest/) for online requests.
- GENIE3 1.36.0 declares GPL-2.0-or-later in `DESCRIPTION`. Separately,
  in `src/GENIE3.c`, Pierre Geurts asks readers not to distribute the code
  without the author's permission. Both notices appear in
  `sources/GENIE3_1.36.0.tar.gz`. The compiled library is
  `/usr/local/lib/R/site-library/GENIE3/libs/GENIE3.so`.
- STRINGdb and GOplot use GPL-2.0. EBSeq uses Artistic-2.0. Check the
  original providers' terms for included examples. Follow [STRING's
  attribution instructions](https://string-db.org/cgi/access) for STRING
  outputs. The STRINGdb `diff_exp_example1` and GOplot `EC` examples cite GEO
  studies GSE9008 and GSE47067, respectively. Third-party material can
  have separate terms. The EBSeq manual describes the four bundled
  example datasets as simulations.
- The org.Hs.eg.db 3.24.6 SQLite metadata lists KEGG GENOME (2011-03-15),
  NCBI Entrez Gene, Ensembl identifiers, UCSC, Gene Ontology and UniProt.
  This image preserves the package's database unchanged. Consult the source
  dates and terms for each component before redistribution. The metadata
  dates for [Gene Ontology](https://geneontology.org/docs/go-citation-policy/)
  and [UniProt](https://www.uniprot.org/help/license) are 2026-10-19 and
  2026-10-23, respectively. Credit the Gene Ontology Consortium and the
  UniProt Consortium for their data under
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Check
  third-party exceptions and retain any additional attribution.
- Review the notices for bundled libraries as well. Rgraphviz includes
  Graphviz 2.28.0 and its notices under `src/graphviz/`. The igraph
  archive includes third-party code under `src/vendor/` and credits in
  `inst/AUTHORS`. `SOURCES.txt` includes the MIT notice for reshape2
  (copyright 2008–2016, Hadley Wickham).

</details>

### TAFFISH help

```sh
taf-bioconductor-rnaseq-v3.24-r4 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/bioconductor-rnaseq/3.24-r4/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

For PCA, match the sample names in the matrix columns to the metadata. The output directory contains scores, explained variance and a matrix of the most variable features as TSV files, plus a PDF plot. Reusing a nonempty directory requires explicit permission to overwrite files.

## Technical Details

Release: [v3.24-r4](https://github.com/taffish/bioconductor-rnaseq/tree/v3.24-r4) · [Package manifest](https://github.com/taffish/bioconductor-rnaseq/blob/3d0456c7eb8df7d6f369e7b1423306e2810ae5c0/taffish.toml) · Image: `ghcr.io/taffish/bioconductor-rnaseq:3.24-r4`

<details>
<summary>Package overview</summary>

Run R scripts and command-line helpers for RNA-seq statistics in a
TAFFISH-maintained [Bioconductor 3.24](https://www.bioconductor.org/news/bioc_3_24_release/)
environment with R 4.6.2.

- Tool: `taf-bioconductor-rnaseq`, version **3.24-r4**
- Image: `ghcr.io/taffish/bioconductor-rnaseq:3.24-r4`
- Platforms: `linux/amd64` and `linux/arm64`
- License: Apache-2.0 for the packaging and helpers. Bundled components
  retain their own licenses.

Version 3.24-r4 adds [five R packages](#five-additional-r-packages) and
17 dependencies without changing the versions of the 265 R packages in
3.24-r3. The existing commands and options are unchanged.

</details>

<details>
<summary>Scope and container contents</summary>

The default command is `Rscript`. The image includes DEXSeq, DESeq2, edgeR, limma,
tximport, tximeta, apeglm, ashr, sva, RUVSeq, ggplot2, pheatmap, ComplexHeatmap,
matrixStats, readr, data.table, jsonlite, rmarkdown, optparse, corto, pathview, GENIE3,
STRINGdb, GOplot and EBSeq.

| Task | Command |
| --- | --- |
| List runtime and selected package versions | `rnaseq-runtime-info` |
| [Analyze count matrices, import quantifications or run PCA](#analysis-helpers) | `rnaseq-deseq2`, `rnaseq-tximport`, `rnaseq-pca` |
| [Test differential exon usage in two conditions](#dexseq-differential-exon-usage) using local GTF and BAM files | `rnaseq-dexseq` |
| [Prepare annotations and import Salmon quantifications offline](#annotation-resources-and-offline-tximeta) | `rnaseq-resources`, `rnaseq-tximeta` |

Supply your own project inputs and matching reference files. The image does
not include Salmon, Kallisto, RSEM, STAR, HISAT2 or the separate RNA-seq Flow.
The launcher does not start a service or open a port. RStudio, limmaGUI,
Shiny and web services are not supported entry points, even if the base
image contains related files. Open the static PCA and MA plots in a PDF
viewer outside the container. Custom R scripts may require additional
packages, databases or network access.

</details>

<details>
<summary>Build and validation boundaries</summary>

The [Dockerfile](docker/Dockerfile) pins the
[3.24-r3 base](https://github.com/taffish/bioconductor-rnaseq/tree/v3.24-r3)
by its multi-platform image digest. It checks the 22 new source archives
against [sources-r4.tsv](docker/sources-r4.tsv) before installing them
without network access. The base retains the official Bioconductor 3.24
environment, R 4.6.2, DEXSeq, geneplotter, corto, pbapply and plotrix.
The original 3.24-r1 recipe used repositories that can change over time.
Rebuilding from those repositories requires a new version check.
See the Dockerfile for instructions on recovering the pinned base.

The directory `/opt/bioconductor-rnaseq/` contains `runtime-versions.tsv`,
`installed-packages.tsv` and `system-packages.tsv`. For exact package
version strings, use `installed-packages.tsv`. Like R's `packageVersion()`,
`rnaseq-runtime-info` displays `1.7-5` as `1.7.5` and `3.8-16` as `3.8.16`.
Capture its TSV output separately from stderr, which can contain citation
messages and import warnings.

#### Local validation

Both builds retained all 265 existing R package versions and added 22,
bringing the inventory to 287. The build checks verified runtime versions,
package availability and command help. R reported that `otelsdk` was
missing in OpenTelemetry diagnostics on both platforms. The checks
exited with status 0. Telemetry was not tested.

| Image platform | Backends tested | Uncompressed size reported by Docker |
| --- | --- | --- |
| `linux/arm64` | Docker, Podman | 6,198,789,953 bytes (5.77 GiB) |
| `linux/amd64` | Docker, Podman, Apptainer | 6,290,597,783 bytes (5.86 GiB) |

These are local image sizes, not registry download sizes. The additions
included compiled libraries, the `org.Hs.eg.db` SQLite database and
138,083,983 bytes of source archives.

Runtime tests used synthetic inputs. All five new packages ran together
in one R process on each of the five platform and backend combinations.
Five tables and two PNG files from each run matched the outputs of a
direct Rscript invocation on amd64 Docker. Tests used locally generated
XML, a drawing and a links table without contacting KEGG or STRING.

Additional tests exercised the existing helpers, rendered PDFs, checked
failure and recovery paths, repeated resource installation and verified
read-only sharing. Docker and Podman also ran checks as a non-root user
with a read-only root filesystem. These tests did not assess production
downloads, site deployments, external services or scientific validity.
See the [3.24-r4 release notes](https://github.com/taffish/bioconductor-rnaseq/releases/tag/v3.24-r4)
for version-specific changes and limitations.

</details>

## Troubleshooting

- Missing annotations: explicitly prepare the selected member; offline import
  never downloads missing files.
- Bad library: use --verify, restore a trusted backup or choose a new root.
  --force is not permission to replace a library.
- Permission/space: check the setup parent, temporary filesystem and
  prepare_bytes estimate. Shared analysis still needs private writable scratch.
- Inputs: use unique IDs, matching matrix columns, complete quantification
  directories and a fresh output directory.
- Advanced custom R: manage extra FASTA/AnnotationHub/network/cache requirements
  explicitly. Offline-helper limits do not remove the full upstream library.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: Multiple open-source licenses across Bioconductor, CRAN, R, and system packages.

TAFFISH packaging/helpers: Apache-2.0 (LICENSE). R, Bioconductor, CRAN and system
components retain their terms. installed-packages.tsv lists the R package
licenses. Consult /usr/share/doc for system package notices. Data terms
are separate and recorded per member. Cite Bioconductor and packages used,
including citation("DEXSeq"), citation("DESeq2") and citation("tximeta")
inside R. DEXSeq 1.60.0 by Simon Anders, Alejandro Reyes and Hugo Gruson
is GPL-3.0-or-later. [geneplotter 1.92.0](https://bioconductor.org/packages/3.24/bioc/html/geneplotter.html)
by Robert Gentleman and contributors uses Artistic-2.0. The image includes
their unmodified sources in /opt/bioconductor-rnaseq/sources. Retain
corresponding source, notices and applicable license terms when distributing
these components. Inherited base labels describe the base image only. See the
[official installation guide](https://bioconductor.org/install/) and
[tximeta documentation](https://bioconductor.org/packages/tximeta/).

The image includes [corto](https://CRAN.R-project.org/package=corto)
by Federico M. Giorgi and contributors ([LGPL-3](https://cran.r-project.org/web/licenses/LGPL-3)),
[pbapply](https://CRAN.R-project.org/package=pbapply) by Peter Solymos,
Zygmunt Zawadzki and contributors and
[plotrix](https://CRAN.R-project.org/package=plotrix) by Jim Lemon and
contributors (both [GPL-2](https://cran.r-project.org/web/licenses/GPL-2)
or later). See /opt/bioconductor-rnaseq/SOURCES.txt for the source subsets
and omissions. The matching installable source archives are under
/opt/bioconductor-rnaseq/sources. License texts including
[GPL-3](https://cran.r-project.org/web/licenses/GPL-3) are in
/usr/local/lib/R/share/licenses. Retain the terms, attribution, sources
and build instructions when redistributing. Use citation("corto") in R.

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
