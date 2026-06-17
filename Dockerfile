# spatialT-niches — 空间转录组 NICHES 微环境分析镜像
#
# 承载：spatialT_NICHES（RunALRA + RunNICHES）
#
# 基础层：spatialt-base（须先构建并推送 spatialt-base:V1）
#
# 安装顺序：SeuratWrappers（RunALRA）→ SeuratData → NICHES
# NICHES 官方仓库：msraredon/NICHES；ref 锁定为 v1.2.4（2026-01 release）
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

# 分步安装，减轻单次 RUN 超时风险（与 scRNA-Bioc 策略一致）
RUN R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc, repos = BiocManager::repositories()); \
  remotes::install_github('satijalab/seurat-wrappers', upgrade = 'never', dependencies = TRUE)"

RUN R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc, repos = BiocManager::repositories()); \
  remotes::install_github('satijalab/seurat-data', upgrade = 'never', dependencies = TRUE)"

RUN R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc, repos = BiocManager::repositories()); \
  remotes::install_github('msraredon/NICHES', ref = 'v1.2.4', upgrade = 'never', dependencies = TRUE)"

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
