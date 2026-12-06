# ============================================================================
# MILAI AI 博客（Hugo + Blonde）— 构建与发布
# ============================================================================
#   查看全部命令：make help   （直接 make 也会显示帮助）
#   线上：https://www.milaiai.com/  →  Oracle_180
#     仓库 /www/wwwroot/milaiai.com/milaiai_blog
#     站点根 /www/wwwroot/milaiai.com/milaiai_blog/public（nginx root）
#
#   注意：配方里不要写中文——Windows 版 make 会把配方文本按 ANSI 代码页交给
#   shell，中文会变乱码。中文一律放在脚本文件或 # 注释里。
# ============================================================================

# Windows 上 ezwinports make 默认用 cmd.exe 执行配方；关掉 MSYS 路径转换，
# 否则 SITE_PATH=/www/... 会被改写成 C:/Program Files/...
#
# SHELL 必须钉死到 Git 自带的 bash：Windows 的
# %LOCALAPPDATA%\Microsoft\WindowsApps\bash.exe 是 WSL 入口（指向 wsl.exe），
# 排在 PATH 前面时 make 会抓到它，于是 Linux 里找不到 hugo（报 exec: hugo: not found）。
# 找不到 Git bash 时退回裸 bash，可用 make SHELL=... 覆盖。
GITBASH := $(wildcard C:/PROGRA~1/Git/bin/bash.exe)
ifeq ($(GITBASH),)
GITBASH := $(wildcard C:/Program\ Files/Git/bin/bash.exe)
endif
ifeq ($(GITBASH),)
GITBASH := bash
endif
SHELL := $(GITBASH)
export MSYS_NO_PATHCONV := 1

.DEFAULT_GOAL := help

## help: 显示这份帮助
help:
	@$(SHELL) scripts/help.sh

#HELP-VARS: REMOTE / SITE_PATH / SRC_DIR / HUGO_BIN（VPS 发布目标）、ARGS（新建文章的 slug）、LOCAL_URL / SITE_URL（构建地址）
#HELP-SITE: https://www.milaiai.com/ → Oracle_180:/www/wwwroot/milaiai.com/milaiai_blog/public

REMOTE ?= oracle180
SITE_PATH ?= /www/wwwroot/milaiai.com/milaiai_blog
# 可选路径（make build_remote）用的 VPS 源码目录；日常发布不走它
SRC_DIR ?= $(SITE_PATH)-src
# 远端 hugo 可执行文件：180 上的 /usr/local/bin/hugo 是 0.147（别的站点在用），
# 本工程本地是 0.170，模板查找规则不同，所以 0.170 单独装成 hugo070
HUGO_BIN ?= /usr/local/bin/hugo070

# 构建产物目录：放在 Google Drive 同步盘（C:/Home/msi_sync）之外，
# 否则 Drive 会反复上传变化中的 index.html，报 "Can't upload some files" 并产生冲突副本
BUILD_DIR ?= C:/Home/Produced/milaiai_blog

# 预览端口 / 两种构建形态的 baseURL（build 用本地、build_server 用域名）
PORT ?= 1313
LOCAL_URL ?= http://localhost:$(PORT)/
SITE_URL  ?= https://www.milaiai.com/

# 上传脚本用 Python 3（本机 python3 / python 都有）
PYTHON ?= python3

# 默认发布：本机编译产物 → 增量上传（MD5 比对；默认不删远端多余文件，--delete 才镜像）
UPLOAD_CMD = REMOTE="$(REMOTE)" SITE_PATH="$(SITE_PATH)" PUBLIC_DIR="$(BUILD_DIR)/public" $(PYTHON) scripts/upload.py

.PHONY: help build build_server preview upload upload-check build_remote remote-check new clean

## build: 本地编译（baseURL=localhost，产物 public/，本机直接看）
build:
	BASEURL=$(LOCAL_URL) $(SHELL) scripts/build.sh

## build_server: 本地编译发布版（baseURL=域名，产物在 C:/Home/Produced/milaiai_blog/public）
build_server:
	BASEURL=$(SITE_URL) $(SHELL) scripts/build.sh

## preview: 本地预览（127.0.0.1，含草稿；端口被占时 make preview PORT=1314）
preview:
	PORT=$(PORT) $(SHELL) run.sh

## upload-check: 发布版编译 + 只列差异，不实际传
upload-check: build_server
	@$(UPLOAD_CMD) --dry-run

## upload: 发布版编译 + 增量上传产物（public/ 与 content/，默认不删远端多余文件）
upload: build_server
	@$(UPLOAD_CMD)

## build_remote: 可选路径——把源码同步到 VPS，在 VPS 上编译发布（180 需 hugo070）
build_remote:
	@REMOTE="$(REMOTE)" SRC_DIR="$(SRC_DIR)" SITE_DIR="$(SITE_PATH)" SITE_URL="$(SITE_URL)" HUGO_BIN="$(HUGO_BIN)" $(PYTHON) scripts/remote_build.py

## remote-check: 可选路径——只列这次会同步哪些源码，不传、不编译
remote-check:
	@REMOTE="$(REMOTE)" SRC_DIR="$(SRC_DIR)" SITE_DIR="$(SITE_PATH)" SITE_URL="$(SITE_URL)" HUGO_BIN="$(HUGO_BIN)" $(PYTHON) scripts/remote_build.py --dry-run

## new: 新建文章（make new ARGS=<slug>，自动打标签/分类/缩略图）
new:
	@$(SHELL) scripts/new-post.sh $(ARGS)

## clean: 清理构建产物（BUILD_DIR + 项目内历史残留 public/ public_test/ resources/）
clean:
	@BUILD_DIR="$(BUILD_DIR)" $(SHELL) scripts/clean.sh
