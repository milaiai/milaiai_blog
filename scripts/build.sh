#!/usr/bin/env bash
# build.sh — 构建静态站点（产物可由 nginx 直接托管）。
#
# 与 hugo serve 的区别：
#   hugo serve  是**开发服务器**，会注入 livereload.js、不产出可分发的静态目录；
#   hugo        是**构建器**，产出 public/ 静态文件，nginx 直接托管即可。
#
# 依赖：Hugo **extended** 版本（0.147+），无需 postcss（主题自带预编译 Tailwind）。
#
# 用法：
#   bash scripts/build.sh                       # 发布版，baseURL 取 hugo.toml（域名）
#   bash scripts/build.sh public_test           # 构建到指定目录
#   BASEURL=http://localhost:1313/ bash scripts/build.sh   # 本地版（canonical 指向 localhost）
#
# BASEURL 说明：
#   不设 → 用 hugo.toml 的 baseURL（https://www.milaiai.com/），这是**发布**用的。
#   设了 → 覆盖 baseURL；本地自查看页面时用 localhost，避免 canonical / og:url
#          指到线上域名（那会让本地预览页把线上地址当规范地址）。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

# 产物默认放同步盘之外（Google Drive 会反复同步 public/ 里变化的 index.html）
DEST="${1:-${PUBLIC_DIR:-C:/Home/Produced/milaiai_blog/public}}"
BASEURL="${BASEURL:-}"

echo "[build] Hugo 版本：$(hugo version)"
echo "[build] 构建到 ${DEST}/ ..."
if [ -n "$BASEURL" ]; then
  echo "[build] baseURL 覆盖为：${BASEURL}"
else
  echo "[build] baseURL 使用 hugo.toml 的默认值（发布地址）"
fi

ARGS=(--gc --minify --cleanDestinationDir -t Blonde --destination "$DEST")
# 注意：缓存目录由 hugo.toml 的 resourceDir 控制（hugo 没有 --resourceDir 这个命令行参数）
[ -n "$BASEURL" ] && ARGS+=(--baseURL "$BASEURL")

hugo "${ARGS[@]}"

echo "[build] 完成：${DEST}/"
