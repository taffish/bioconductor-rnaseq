# taf-bioconductor-rnaseq

TAFFISH-maintained R/Bioconductor RNA-seq statistics runtime and helper CLIs.

Package identity:

- Command: taf-bioconductor-rnaseq
- Kind: tool; version: **3.24-r1**
- Runtime: Bioconductor 3.24, R 4.6.2
- Image: ghcr.io/taffish/bioconductor-rnaseq:3.24-r1
- Packaging/helper license: Apache-2.0; bundled components retain their licenses
- Upstream: [Bioconductor 3.24](https://www.bioconductor.org/news/bioc_3_24_release/)

## Scope and container contents

The default command is Rscript. The image includes DESeq2, edgeR, limma,
tximport, tximeta, apeglm, ashr, sva, RUVSeq, ggplot2, pheatmap, ComplexHeatmap,
matrixStats, readr, data.table, jsonlite, rmarkdown and optparse.

Stable helpers: rnaseq-runtime-info, rnaseq-deseq2, rnaseq-tximport, rnaseq-pca.
New rnaseq-resources prepares explicit annotation members; rnaseq-tximeta
imports Salmon quantifications with those annotations offline.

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

TAFFISH 0.12.0 forwards shell text: quoting must survive the outer shell for
spaces or metacharacters. Use trusted commands/inputs; this is not a shell sandbox:

    taf-bioconductor-rnaseq Rscript '"my analysis.R"'
    taf-bioconductor-rnaseq rnaseq-deseq2 --counts '"count matrix.tsv"' \
      --metadata samples.tsv --design '"~ condition"' \
      --contrast condition:treated:control --outdir '"DE results"'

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
- tximport takes sample/file and tx_id/gene_id tables. Quantification paths are
  relative to the sample-table directory. Select --type for the actual producer;
  this helper does not run that producer.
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

Dry-run prints identity, licence, bytes and network policy without writes or
downloads. An exclusive install.active claim serializes setup per root, with
flock as a secondary check (some host shares do not enforce advisory locks).
Concurrent setup fails clearly. Handled interruption releases only the current
claim. After SIGKILL or a crash, first confirm no installer is active, then move
the stale claim aside for inspection; --force never removes it automatically.
Downloads use bounded retries/resumption followed by full size/SHA256 checks.
Space preflight reserves source cache, staging, prepare_bytes and 64 MiB;
the estimate is not a disk quota.

Existing members are never replaced. Valid repeats are no-ops; corrupt members
or siblings fail even when unselected. --force resets invalid **download cache
only**, never installed members or old staging. Interrupted partials remain
reusable; invalid completed partials need inspection and explicit cache reset.

Publication uses no-replace promotion or READY-last exclusive creation.
Readers verify the complete inventory, preparation identity and source checksum.
Cleanup is descriptor-relative and restricted to the new transaction.
Unexpected replacements and previous staging are retained with diagnostics.
Restore damaged libraries from verified backups or use a new root/member ID.

## Build and validation boundaries

The official multi-platform base is digest-pinned in docker/Dockerfile.
Bioconductor release repositories and CRAN are mutable upstream sources:
a release branch is not a complete dependency lock. Dockerfile comments explain
this availability/version-drift boundary. Built receipts reside under
/opt/bioconductor-rnaseq: runtime-versions.tsv, installed-packages.tsv and
system-packages.tsv. Dependency changes require a new app release.

Declared platforms: native linux/amd64 and linux/arm64. Public CLI behavior is
backend-neutral; backend-specific setup/binds are shown above. Build checks
only identity, package availability and help. Fitting, plotting and resource
preparation are runtime tests, never architecture-sensitive build assertions.

Native acceptance image sizes (uncompressed engine accounting): ARM64
5,585,033,036 bytes and amd64 5,676,148,389 bytes. Most space is inherited from
the official R/system runtime; on ARM64, /usr/lib is about 3.35 GiB and the R
tree about 876 MiB. App layers contain no large source/download cache; APT
cache/lists are negligible. No unsafe removal of inherited runtime components
was performed. The larger image is not a newly added GUI or reference bundle.

Acceptance uses synthetic inputs: independent exact smoke, ordinary-user
read-only-root execution, real wrappers, resource installation, negative cases,
recovery/idempotence and read-only sharing. PDFs need content/render checks.
Complete production downloads, production/site deployments and scientific
analyses are **not validated** by tiny tests. The final candidate passed native
ARM64 Docker/Podman and native amd64 Docker/Podman/Apptainer acceptance;
release.md summarizes the coverage. Public CI/registry/index verification is
separate, and the size measurements are not registry download sizes.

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
components retain their terms, recorded in installed-packages.tsv. Data terms
are separate and recorded per member. Cite Bioconductor and packages used,
e.g. citation("DESeq2") and citation("tximeta") inside R. See the
[official installation guide](https://bioconductor.org/install/) and
[tximeta documentation](https://bioconductor.org/packages/tximeta/).
