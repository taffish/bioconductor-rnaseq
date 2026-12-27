# taf-bioconductor-rnaseq

TAFFISH-maintained R/Bioconductor RNA-seq statistics runtime and helper CLIs.

Package identity:

- Command: taf-bioconductor-rnaseq
- Kind: tool; version: **3.24-r3**
- Runtime: Bioconductor 3.24, R 4.6.2
- Image: ghcr.io/taffish/bioconductor-rnaseq:3.24-r3
- Packaging/helper license: Apache-2.0; bundled components retain their licenses
- Upstream: [Bioconductor 3.24](https://www.bioconductor.org/news/bioc_3_24_release/)

## Scope and container contents

The default command is Rscript. The image includes DEXSeq, DESeq2, edgeR, limma,
tximport, tximeta, apeglm, ashr, sva, RUVSeq, ggplot2, pheatmap, ComplexHeatmap,
matrixStats, readr, data.table, jsonlite, rmarkdown, optparse and corto.

Stable helpers: rnaseq-runtime-info, rnaseq-deseq2, rnaseq-tximport, rnaseq-pca.
rnaseq-resources prepares explicit annotation members. rnaseq-tximeta
imports Salmon quantifications with those annotations offline. rnaseq-dexseq
uses local GTF and BAM inputs for a two-condition differential exon usage test.

This is not an aligner, quantifier, reference bundle, workflow engine or hosted
R service. Salmon, Kallisto, RSEM, STAR, HISAT2 and the separate RNA-seq Flow are
not bundled. RStudio/limmaGUI/Shiny and web services are not supported entry
points, even where the base supplies related files. No service or port starts.
Static PCA/MA PDFs are ordinary files, viewed outside the container. Custom R
scripts remain available; not every optional package, remote database, GUI or
production-data combination is promised.

## Install and usage

    taf install bioconductor-rnaseq
    taf-bioconductor-rnaseq --help
    taf-bioconductor-rnaseq -- --help
    taf-bioconductor-rnaseq Rscript --version
    taf-bioconductor-rnaseq rnaseq-runtime-info
    taf-bioconductor-rnaseq Rscript analysis.R

Automatic command mode runs the named executable in the same image. Wrapper
--version is the TAFFISH release, not R. --compile prints generated shell only.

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

### Choosing the Rscript input

Name Rscript before a script path. A bare first name selects an executable,
even after the wrapper's -- separator. Missing inner quotes can split a
path or cause a syntax error, including in `--file=` or a repeated `--recipe`.
Keep names simple. Quotes that group spaces can still allow shell expansion.

**Prefer a trusted script for R code.** Save the following line as `check.R`.

    d <- list(x = 7L); dput(d$x)

Both calls below should print `7L`. The second feeds a finite stream from
your shell. Use `Rscript -` this way only when the generated command leaves
stdin available to R.

    taf-bioconductor-rnaseq-v3.24-r3 Rscript --vanilla check.R
    taf-bioconductor-rnaseq-v3.24-r3 Rscript --vanilla - < check.R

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

### Analysis helpers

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
  may leave partial results; prefer a new directory.

### rnaseq-tximport options and output checks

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

### DEXSeq differential exon usage

The helper follows the [DEXSeq 1.60.0 R workflow](https://bioconductor.org/packages/3.24/bioc/html/DEXSeq.html).
Use the versioned launcher to check the package or run the helper.

    taf-bioconductor-rnaseq-v3.24-r3 Rscript -e "'packageVersion(\"DEXSeq\")'"
    taf-bioconductor-rnaseq-v3.24-r3 rnaseq-dexseq --help
    taf-bioconductor-rnaseq-v3.24-r3 rnaseq-dexseq --gtf parts.gtf \
      --samples bam.tsv --contrast condition:B:A --gene G1 --outdir deu

The example above retains the single-end, unstranded call with a combined plot.
For paired inputs, run statistics first. Run the second command with just
a trusted results object to choose a gene later.

    taf-bioconductor-rnaseq-v3.24-r3 rnaseq-dexseq --gtf parts.gtf \
      --samples pair-samples.tsv --contrast condition:B:A --paired --outdir paired
    taf-bioconductor-rnaseq-v3.24-r3 rnaseq-dexseq --plot-from paired/dexseq.rds \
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

### Native corto 1.4.1

Run `taf-bioconductor-rnaseq-v3.24-r3 Rscript corto.R` in a new working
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

### Optional packages excluded from this image

- [pathview 1.54.0](https://bioconductor.org/packages/3.24/bioc/html/pathview.html)
  and KEGGgraph include pathway data and examples. We could not establish
  permission to redistribute those materials in a public image. The
  original pathview can download missing files automatically. This package
  supplies neither pathview nor an offline mapping command. The existing
  KEGGREST client is still a dependency of the underlying runtime.
  Check [KEGG terms](https://www.kegg.jp/kegg/legal.html) and
  [API restrictions](https://www.kegg.jp/kegg/rest/) before requesting
  data. Non-academic use requires a commercial license. Confirm separate
  rights to services, mappings, KGML, images and redistribution of results.
- [GENIE3 1.36.0](https://bioconductor.org/packages/3.24/bioc/html/GENIE3.html)
  declares GPL (>= 2), while its C file asks for permission to distribute.
  Public image redistribution remains unresolved.

## Annotation resources and offline tximeta

Count/metadata/quantification/tx2gene files are project inputs. GTF annotations
and derived TxDb databases are independently fixed reusable members.
No production GTF, FASTA or annotation database is bundled. Small package
catalogues remain upstream package data.

Full tximeta is retained. Its ordinary R API may download annotations,
AnnotationHub records, sequence information or FASTA; BiocFileCache needs
writes. A raw upstream cache is not a portable read-only shared library.
The offline entry uses public builders, makeLinkedTxome, tximeta and optionally
summarizeToGene; no upstream algorithm is patched.

### Explicit reference recipe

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

### Personal installation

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

### Administrator-once site installation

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

The same procedure supports /opt/taffish/databases/bioconductor-rnaseq.
Member directories are 0755 and files 0644; setup caches are caller-owned 0700.
Existing ancestors are not recursively chmodded. Avoid commas/colons in roots.

### Discovery, verification and analysis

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

### Recovery and storage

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

## Build and validation boundaries

The 3.24-r3 Dockerfile pins the published [3.24-r2 dependency image](https://github.com/taffish/bioconductor-rnaseq/tree/v3.24-r2)
by its multi-platform registry digest. This preserves the official
Bioconductor 3.24 base, R 4.6.2, the previous package set and the helper
environment. DEXSeq and geneplotter come from SHA256-verified 3.24 source
archives in that image. This version adds SHA256-verified CRAN releases of
corto 1.4.1, pbapply 1.7-5 and plotrix 3.8-16 without upgrading existing
packages. rnaseq-runtime-info prints packageVersion() forms such as
1.7.5 and 3.8.16. The original 3.24-r1 recipe
uses mutable release repositories and CRAN. A rebuild from those repositories
requires new checks. See the recovery comments in docker/Dockerfile.
The image records runtime-versions.tsv, installed-packages.tsv and
system-packages.tsv in /opt/bioconductor-rnaseq. Dependency changes require a new app release.

Declared platforms: native linux/amd64 and linux/arm64. Public CLI behavior is
backend-neutral; backend-specific setup/binds are shown above. Build checks
only identity, package availability and help. Fitting, plotting and resource
preparation are runtime tests, never architecture-sensitive build assertions.

On both build platforms, R printed OpenTelemetry diagnostics about an
absent otelsdk package during image checks. Those checks returned zero.
Telemetry is outside the tested interface. Use the declared software
versions, exit statuses and output checks to verify the installation.

The local ARM64 image occupies 5,596,305,542 bytes and the amd64 image
5,687,421,616 bytes in uncompressed engine accounting. Most space is
inherited from the R and system runtime. The corresponding sources for added R packages are included.

Acceptance uses synthetic inputs: independent exact smoke, ordinary-user
read-only-root execution, real wrappers, resource installation, negative cases,
recovery/idempotence and read-only sharing. PDFs need content/render checks.
Complete production downloads, production/site deployments and scientific
analyses are **not validated** by tiny tests. Native validation covers
ARM64 Docker/Podman and amd64 Docker/Podman/Apptainer. See release.md
for the scope. Public CI, registry and index checks are separate. Registry
download sizes differ from the uncompressed values above.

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

## License and citation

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
