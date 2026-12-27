# Preserve the published R 4.6.2 / Bioconductor 3.24 / DEXSeq 1.60.0
# runtime from 635219f3d362eb920eb2a793c8403085b0040984. Recover this
# index or requalify that exact recipe on both platforms if GHCR moves.
FROM ghcr.io/taffish/bioconductor-rnaseq:3.24-r2@sha256:99b7b63b79c330d361192b0561137339f3c1ddc2f1b66a9a2d9b10e2e3993f73 AS dependencies

USER root
LABEL org.opencontainers.image.version="3.24-r3" org.opencontainers.image.revision=""

# CRAN may move a release into Archive/<package>/. Check identical bytes
# on either route. No replacement versions. Keep raw downloads on tmpfs
# and install the same documented source subsets that ship in the image.
RUN --mount=type=tmpfs,target=/tmp/cran set -eu; \
    cd /tmp/cran; \
    dest=/opt/bioconductor-rnaseq/sources; \
    for name in pbapply_1.7-5 plotrix_3.8-16 corto_1.4.1; do \
        pkg=${name%_*}; \
        base=https://cran.r-project.org/src/contrib; \
        for url in "$base" "$base/Archive/$pkg"; do \
            curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 30 --max-time 300 \
              -o "$name.tar.gz" "$url/$name.tar.gz" && break; \
        done; \
    done; \
    echo "1a6473e93da0f891e8dd6d967a7a93fa9a680a6f77d08f41502e8110b5ca9c68  pbapply_1.7-5.tar.gz" | sha256sum -c -; \
    echo "d3f2144975f9d52593a6ee3d5ee9e555d1435d8a1a0ed521848cbba4c69c990f  plotrix_3.8-16.tar.gz" | sha256sum -c -; \
    echo "d0d36371d8c30e8e853d547ff668ca1ac6beed265a12fca853cfd16f2dd4fc2b  corto_1.4.1.tar.gz" | sha256sum -c -; \
    cp pbapply_1.7-5.tar.gz "$dest/"; \
    for name in plotrix_3.8-16 corto_1.4.1; do \
        pkg=${name%_*}; \
        tar -xzf "$name.tar.gz" "$pkg/DESCRIPTION" "$pkg/NAMESPACE" "$pkg/R" "$pkg/man" "$pkg/inst/CITATION"; \
        tar --sort=name --mtime=@0 --owner=0 --group=0 -czf "$dest/$name-source.tar.gz" "$pkg"; \
    done; \
    cd "$dest"; \
    chmod 0644 pbapply_1.7-5.tar.gz plotrix_3.8-16-source.tar.gz corto_1.4.1-source.tar.gz; \
    R CMD INSTALL pbapply_1.7-5.tar.gz plotrix_3.8-16-source.tar.gz corto_1.4.1-source.tar.gz

FROM dependencies AS runtime
COPY docker/SOURCES.txt /opt/bioconductor-rnaseq/SOURCES.txt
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
    chmod 0644 /opt/bioconductor-rnaseq/SOURCES.txt; \
    for license in GPL-2 GPL-3 LGPL-3 Artistic-2.0; do test -s "/usr/local/lib/R/share/licenses/$license"; done; \
    Rscript -e 'p <- c(corto="1.4.1", pbapply="1.7-5", plotrix="3.8-16"); stopifnot(all(vapply(names(p), requireNamespace, logical(1), quietly=TRUE)), all(installed.packages()[names(p), "Version"] == p), !nzchar(system.file("extdata", package="corto")), !nzchar(system.file("data", package="plotrix")))'; \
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
