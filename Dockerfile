# spatialT-niches — 空间转录组 NICHES 微环境分析镜像
#
# 承载：spatialT_NICHES（RunALRA + RunNICHES）
#
# 基础层：spatialt-base（须先构建并推送 spatialt-base:V1）
#
# 注意：seurat-wrappers 的 DESCRIPTION 含大量 Remotes（liger/velocyto/Banksy 等），
#       dependencies=TRUE 会在 Quay 构建时拉取整棵可选依赖树并频繁 Bioconductor 超时。
#       本镜像仅需要 RunALRA，因此 GitHub 包一律 dependencies=FALSE，Imports 手动预装。
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/SpatialT/spatialT-niches
#   docker build -t quay.io/1733295510/spatialt-niches:V1 .
#   docker push quay.io/1733295510/spatialt-niches:V1
#
# 同步到火山云 Galaxy 集群：
#   docker tag quay.io/1733295510/spatialt-niches:V1 \
#     genaibase-cn-beijing.cr.volces.com/genaibase/spatialt-niches:v1
#   docker push genaibase-cn-beijing.cr.volces.com/genaibase/spatialt-niches:v1

ARG BASE_IMAGE=quay.io/1733295510/spatialt-base:V1
FROM ${BASE_IMAGE}

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="spatialt-niches"
LABEL org.opencontainers.image.description="Spatial microenvironment: spatialt-base + SeuratWrappers + SeuratData + NICHES."

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

ARG R_INSTALL_NCPUS=4
ENV R_INSTALL_NCPUS=${R_INSTALL_NCPUS}

# 预装 SeuratWrappers / NICHES 的 Imports（不触发 seurat-wrappers Remotes 树）
RUN R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc, timeout = 600, repos = c(CRAN = 'https://cloud.r-project.org')); \
  install.packages(c('rsvd', 'ggrepel', 'plotrix', 'gtools', 'permute', 'abind', 'circlize'), ask = FALSE); \
  install.packages('https://cran.r-project.org/src/contrib/Archive/BisRNA/BisRNA_0.2.2.tar.gz', repos = NULL, type = 'source', ask = FALSE); \
  BiocManager::install('OmnipathR', ask = FALSE, update = FALSE, Ncpus = 1L)"

# SeuratWrappers：仅 RunALRA，禁止 dependencies=TRUE 以免安装 velocyto/liger/Banksy 等
RUN R -e "options(timeout = 600, repos = BiocManager::repositories()); \
  remotes::install_github('satijalab/seurat-wrappers', upgrade = 'never', dependencies = FALSE)"

# SeuratData：qmd 有 library()，不装示例数据集
RUN R -e "options(timeout = 600, repos = BiocManager::repositories()); \
  remotes::install_github('satijalab/seurat-data', upgrade = 'never', dependencies = FALSE)"

# NICHES：Imports 已预装，避免再次解析重型 Suggests/Remotes
RUN R -e "options(timeout = 600, repos = BiocManager::repositories()); \
  remotes::install_github('msraredon/NICHES', ref = 'v1.2.4', upgrade = 'never', dependencies = FALSE)"

RUN R -e "\
  suppressPackageStartupMessages({\
    library(SeuratWrappers);\
    library(SeuratData);\
    library(NICHES);\
    library(Seurat);\
  });\
  cat('spatialt-niches OK: NICHES', as.character(packageVersion('NICHES')),\
      ' SeuratWrappers', as.character(packageVersion('SeuratWrappers')), '\n')\
"

WORKDIR /work
