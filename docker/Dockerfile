# Reuse the published 3.24-r1 dependency closure, including R 4.6.2 and the
# official Bioconductor RELEASE_3_24 base. Its CI source is commit
# c1e924a5ad7292e2ac8ed1ec484fc4aa9b309c2e. If GHCR is unavailable, restore
# this exact index or requalify the r1 recipe on both native architectures.
# Never substitute the floating tag or silently update the installed packages.
FROM ghcr.io/taffish/bioconductor-rnaseq:3.24-r1@sha256:6ae7ae1f39b7f97dd41fcc711c9455d5d2face7df40d0e3536a6ffb0494bac12 AS dependencies

USER root
# CI supplies the actual packaging commit. Do not inherit the old revision.
LABEL org.opencontainers.image.version="3.24-r2" org.opencontainers.image.revision=""

# Official 3.24 release archives. Keep both unmodified sources in the image.
# If a release URL moves, recover the same bytes from a Bioconductor archive
# and check these hashes before rebuilding. Changes require a new review.
RUN set -eu; \
    mkdir -m 0755 /opt/bioconductor-rnaseq/sources; \
    cd /opt/bioconductor-rnaseq/sources; \
    for name in geneplotter_1.92.0.tar.gz DEXSeq_1.60.0.tar.gz; do \
        curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 30 --max-time 300 \
          -o "$name" "https://bioconductor.org/packages/3.24/bioc/src/contrib/$name"; \
    done; \
    echo "3d03ce7f1ef1d83a8cc44d480831e045de2dc9e85beafe9681d4f7ada1bf3555  geneplotter_1.92.0.tar.gz" | sha256sum -c -; \
    echo "767931c8715f2f5534360699b5dc2b94f27e60a5b662f52fef5a40afa752d658  DEXSeq_1.60.0.tar.gz" | sha256sum -c -; \
    chmod 0644 geneplotter_1.92.0.tar.gz DEXSeq_1.60.0.tar.gz; \
    R CMD INSTALL geneplotter_1.92.0.tar.gz DEXSeq_1.60.0.tar.gz

FROM dependencies AS runtime
COPY docker/R/ /opt/bioconductor-rnaseq/R/
COPY docker/bin/ /opt/bioconductor-rnaseq/bin/
COPY src/resource_validation.py docker/rnaseq-resources.py docker/rnaseq-tximeta.py /opt/bioconductor-rnaseq/share/
COPY docker/resource_fixture.py docker/test-resources.py docker/test-resource-safety.py docker/test-resource-contract.py /opt/bioconductor-rnaseq/share/

# Fit models and render plots only in runtime acceptance, not image builds.
# Fix complete parent-chain permissions before ordinary-user/SIF validation.
RUN set -eu; \
    chmod 0755 /opt/bioconductor-rnaseq /opt/bioconductor-rnaseq/R /opt/bioconductor-rnaseq/bin /opt/bioconductor-rnaseq/share; \
    chmod 0755 /opt/bioconductor-rnaseq/bin/rnaseq-*; \
    chmod 0644 /opt/bioconductor-rnaseq/R/*.R; \
    chmod 0644 /opt/bioconductor-rnaseq/share/*.py; \
    command -v python3; command -v curl; \
    rnaseq-dexseq --help; \
    rnaseq-resources --help; rnaseq-tximeta --help; \
    Rscript -e 'suppressPackageStartupMessages(library(DEXSeq)); stopifnot(as.character(packageVersion("DEXSeq")) == "1.60.0", as.character(packageVersion("geneplotter")) == "1.92.0", all(vapply(c("txdbmaker","GenomicFeatures","GenomicAlignments","Rsamtools"), requireNamespace, logical(1), quietly=TRUE)))'; \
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
