# Published 3.24-r3 (e9b79c5d0db93a390d763da3cdb1f078a3460588).
# Recover this index or rebuild and requalify its exact recipe on both platforms.
FROM ghcr.io/taffish/bioconductor-rnaseq:3.24-r3@sha256:be667648f26b4433faac8cfc3483c056e5e72f3b1ed523ae24e0dcc9c10211db AS dependencies

USER root
LABEL org.opencontainers.image.version="3.24-r4" org.opencontainers.image.revision=""

# The lock lists original source archives in installation order. CRAN and
# Bioconductor may move the same bytes to Archive/<package>. If neither
# route works, recover the matching SHA256, never substitute a newer build.
COPY docker/sources-r4.tsv /opt/bioconductor-rnaseq/sources-r4.tsv
WORKDIR /opt/bioconductor-rnaseq/sources
RUN set -eu; \
    chmod 0644 ../sources-r4.tsv; \
    while read -r pkg version sum repo; do \
        file="${pkg}_${version}.tar.gz"; \
        test ! -e "$file"; \
        for base in "$repo" "$repo/Archive/$pkg"; do \
            curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 \
                --connect-timeout 30 --max-time 600 -o "$file" "$base/$file" && break; \
        done; \
        echo "$sum  $file" | sha256sum -c -; \
        chmod 0644 "$file"; \
    done < ../sources-r4.tsv

# Keep all original sources, data and notices. No live package resolution.
# Isolate the larger C/C++ builds. Bound make jobs on small native runners.
RUN --network=none R CMD INSTALL graph_*.tar.gz Rgraphviz_*.tar.gz KEGGgraph_*.tar.gz org.Hs.eg.db_*.tar.gz pathview_*.tar.gz
RUN --network=none MAKEFLAGS=-j2 R CMD INSTALL igraph_*.tar.gz
RUN --network=none R CMD INSTALL reshape2_*.tar.gz GENIE3_*.tar.gz proto_*.tar.gz gsubfn_*.tar.gz chron_*.tar.gz sqldf_*.tar.gz \
    gtools_*.tar.gz caTools_*.tar.gz gplots_*.tar.gz hash_*.tar.gz STRINGdb_*.tar.gz \
    ggdendro_*.tar.gz gridExtra_*.tar.gz GOplot_*.tar.gz blockmodeling_*.tar.gz EBSeq_*.tar.gz

FROM dependencies AS runtime
WORKDIR /tmp
COPY docker/SOURCES.txt /opt/bioconductor-rnaseq/SOURCES.txt
COPY docker/R/ /opt/bioconductor-rnaseq/R/
COPY docker/bin/ /opt/bioconductor-rnaseq/bin/
COPY src/resource_validation.py docker/rnaseq-resources.py docker/rnaseq-tximeta.py /opt/bioconductor-rnaseq/share/
COPY docker/resource_fixture.py docker/test-resources.py docker/test-resource-safety.py docker/test-resource-contract.py /opt/bioconductor-rnaseq/share/

# Fit models and render plots only in runtime acceptance, not image builds.
# Fix complete parent-chain permissions before ordinary-user/SIF validation.
RUN --network=none set -eu; \
    chmod 0755 /opt/bioconductor-rnaseq /opt/bioconductor-rnaseq/R /opt/bioconductor-rnaseq/bin /opt/bioconductor-rnaseq/share; \
    chmod 0755 /opt/bioconductor-rnaseq/bin/rnaseq-*; \
    chmod 0644 /opt/bioconductor-rnaseq/R/*.R; \
    chmod 0644 /opt/bioconductor-rnaseq/share/*.py; \
    chmod 0644 /opt/bioconductor-rnaseq/SOURCES.txt; \
    for license in GPL-2 GPL-3 LGPL-3 Artistic-2.0; do test -s "/usr/local/lib/R/share/licenses/$license"; done; \
    Rscript -e 'p <- c(corto="1.4.1", pbapply="1.7-5", plotrix="3.8-16"); stopifnot(all(vapply(names(p), requireNamespace, logical(1), quietly=TRUE)), all(installed.packages()[names(p), "Version"] == p), !nzchar(system.file("extdata", package="corto")), !nzchar(system.file("data", package="plotrix")))'; \
    Rscript -e 'x <- read.delim("/opt/bioconductor-rnaseq/sources-r4.tsv", header=FALSE, colClasses="character"); stopifnot(nrow(x) == 22L, !anyDuplicated(x[[1]]), all(installed.packages()[x[[1]], "Version"] == x[[2]]), all(vapply(c("pathview","GENIE3","STRINGdb","GOplot","EBSeq"), requireNamespace, logical(1), quietly=TRUE)))'; \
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

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=bioconductor-rnaseq
# This app exposes Rscript and CLI helpers, not the inherited RStudio service.
CMD ["Rscript", "--help"]
