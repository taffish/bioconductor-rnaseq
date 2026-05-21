FROM bioconductor/bioconductor_docker:RELEASE_3_23

ARG BIOCONDUCTOR_VERSION=3.23
ARG R_VERSION=4.6.0

LABEL maintainer="taffish@163.com"

USER root
ENV DEBIAN_FRONTEND=noninteractive
ENV BIOCONDUCTOR_VERSION=${BIOCONDUCTOR_VERSION}
ENV R_VERSION=${R_VERSION}

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      bash \
      ca-certificates \
      coreutils \
      curl \
      grep \
      pandoc; \
    rm -rf /var/lib/apt/lists/*

RUN Rscript -e 'options(repos = c(CRAN = "https://cloud.r-project.org")); if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager"); stopifnot(as.character(BiocManager::version()) == Sys.getenv("BIOCONDUCTOR_VERSION")); pkgs <- c("DESeq2","edgeR","limma","tximport","tximeta","apeglm","ashr","sva","RUVSeq","ggplot2","pheatmap","ComplexHeatmap","matrixStats","readr","data.table","jsonlite","rmarkdown","optparse"); missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) BiocManager::install(missing, ask = FALSE, update = FALSE, Ncpus = 2); missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) stop("missing R packages after install: ", paste(missing, collapse = ", "))'

COPY docker/R/ /opt/bioconductor-rnaseq/R/
COPY docker/bin/ /opt/bioconductor-rnaseq/bin/

ENV PATH=/opt/bioconductor-rnaseq/bin:${PATH}

RUN set -eux; \
    chmod 0755 /opt/bioconductor-rnaseq/bin/rnaseq-*; \
    chmod 0644 /opt/bioconductor-rnaseq/R/*.R

RUN set -eux; \
    Rscript --version 2>&1 | grep -F "Rscript (R) version ${R_VERSION}" >/dev/null; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}')"; \
    rnaseq-runtime-info > /opt/bioconductor-rnaseq/runtime-versions.tsv; \
    grep -F "Bioconductor	${BIOCONDUCTOR_VERSION}" /opt/bioconductor-rnaseq/runtime-versions.tsv >/dev/null; \
    rnaseq-deseq2 --help 2>&1 | grep -F "DESeq2 differential expression helper" >/dev/null; \
    rnaseq-tximport --help 2>&1 | grep -F "tximport helper" >/dev/null; \
    rnaseq-pca --help 2>&1 | grep -F "PCA helper" >/dev/null; \
    mkdir -p /tmp/taf-bioc-check; \
    cd /tmp/taf-bioc-check; \
    printf '%b\n' \
      'gene_id\ts1\ts2\ts3\ts4' \
      'geneA\t10\t11\t40\t42' \
      'geneB\t50\t48\t12\t13' \
      'geneC\t4\t5\t6\t7' \
      'geneD\t100\t98\t105\t110' > matrix.tsv; \
    printf '%b\n' \
      'sample\tcondition' \
      's1\tcontrol' \
      's2\tcontrol' \
      's3\ttreated' \
      's4\ttreated' > samples.tsv; \
    rnaseq-pca --matrix matrix.tsv --metadata samples.tsv --group-column condition --top-var 4 --log2 --outdir pca; \
    test -s pca/pca_scores.tsv; \
    test -s pca/pca_plot.pdf; \
    rm -rf /tmp/taf-bioc-check

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=bioconductor-rnaseq
