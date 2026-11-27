# The official multi-platform release pins R and the base system by digest.
# If it disappears, verify a replacement release and repeat both native builds;
# never silently fall back to the moving tag or a development image.
FROM bioconductor/bioconductor_docker:RELEASE_3_24@sha256:4d674c1916aecfe940d95a8135fa67f2529aa431364fb3b7ff2d23a52a8ed363 AS dependencies

ARG BIOCONDUCTOR_VERSION=3.24
ARG R_VERSION=4.6.2

LABEL maintainer="taffish@163.com"

USER root
ENV BIOCONDUCTOR_VERSION=${BIOCONDUCTOR_VERSION}
ENV R_VERSION=${R_VERSION}

# Bioconductor release repositories and CRAN remain upstream-managed sources.
# Patch versions and archive availability may drift; the inventory below is a
# receipt, not a complete input lock. Diagnose missing/changed dependencies and
# validate a new app release rather than weakening checks or mixing releases.
RUN Rscript -e 'options(repos = c(CRAN = "https://cloud.r-project.org"), timeout = 600); stopifnot(as.character(getRversion()) == Sys.getenv("R_VERSION")); stopifnot(requireNamespace("BiocManager", quietly = TRUE)); stopifnot(as.character(BiocManager::version()) == Sys.getenv("BIOCONDUCTOR_VERSION")); pkgs <- c("DESeq2","edgeR","limma","tximport","tximeta","apeglm","ashr","sva","RUVSeq","ggplot2","pheatmap","ComplexHeatmap","matrixStats","readr","data.table","jsonlite","rmarkdown","optparse"); missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) BiocManager::install(missing, version = Sys.getenv("BIOCONDUCTOR_VERSION"), ask = FALSE, update = FALSE, Ncpus = 2); missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) stop("missing R packages after install: ", paste(missing, collapse = ", "))'

# Local annotation construction needs this upstream taxonomy data package too.
# It is package data, not a production transcriptome/annotation bundle.
RUN Rscript -e 'options(repos=c(CRAN="https://cloud.r-project.org"), timeout=600); if (!requireNamespace("GenomeInfoDbData", quietly=TRUE)) BiocManager::install("GenomeInfoDbData", version=Sys.getenv("BIOCONDUCTOR_VERSION"), ask=FALSE, update=FALSE, Ncpus=2); stopifnot(requireNamespace("GenomeInfoDbData", quietly=TRUE))'

FROM dependencies AS runtime
COPY docker/R/ /opt/bioconductor-rnaseq/R/
COPY docker/bin/ /opt/bioconductor-rnaseq/bin/
COPY src/resource_validation.py docker/rnaseq-resources.py docker/rnaseq-tximeta.py /opt/bioconductor-rnaseq/share/
COPY docker/resource_fixture.py docker/test-resources.py docker/test-resource-safety.py docker/test-resource-contract.py /opt/bioconductor-rnaseq/share/

ENV PATH=/opt/bioconductor-rnaseq/bin:${PATH}

# Fit models and render plots only in runtime acceptance, not image builds.
# Fix complete parent-chain permissions before ordinary-user/SIF validation.
RUN set -eu; \
    chmod 0755 /opt/bioconductor-rnaseq /opt/bioconductor-rnaseq/R /opt/bioconductor-rnaseq/bin /opt/bioconductor-rnaseq/share; \
    chmod 0755 /opt/bioconductor-rnaseq/bin/rnaseq-*; \
    chmod 0644 /opt/bioconductor-rnaseq/R/*.R; \
    chmod 0644 /opt/bioconductor-rnaseq/share/*.py; \
    command -v python3; command -v curl; \
    rnaseq-resources --help; rnaseq-tximeta --help; \
    rnaseq-runtime-info > /opt/bioconductor-rnaseq/runtime-versions.tsv; \
    Rscript -e 'stopifnot(as.character(getRversion()) == Sys.getenv("R_VERSION"), as.character(BiocManager::version()) == Sys.getenv("BIOCONDUCTOR_VERSION")); p <- installed.packages(fields=c("License","Repository")); write.table(p[,c("Package","Version","License","Repository","Built")], "/opt/bioconductor-rnaseq/installed-packages.tsv", sep="\t", row.names=FALSE, quote=TRUE)'; \
    dpkg-query -W > /opt/bioconductor-rnaseq/system-packages.tsv; \
    rnaseq-deseq2 --help > /tmp/rnaseq-deseq2-help; \
    grep -F 'DESeq2 differential expression helper' /tmp/rnaseq-deseq2-help; \
    rnaseq-tximport --help > /tmp/rnaseq-tximport-help; \
    grep -F 'tximport helper' /tmp/rnaseq-tximport-help; \
    rnaseq-pca --help > /tmp/rnaseq-pca-help; \
    grep -F 'PCA helper' /tmp/rnaseq-pca-help; \
    chmod 0644 /opt/bioconductor-rnaseq/*.tsv; \
    rm /tmp/rnaseq-deseq2-help /tmp/rnaseq-tximport-help /tmp/rnaseq-pca-help

WORKDIR /tmp

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=bioconductor-rnaseq
# This app exposes Rscript and CLI helpers, not the inherited RStudio service.
CMD ["Rscript", "--help"]
