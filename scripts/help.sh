#!/usr/bin/env bash
# 显示 Makefile 的可用目标：从 `## <目标>: <说明>` 注释生成
# 用法：bash scripts/help.sh [Makefile路径]
#
# 说明：中文必须留在文件里由 bash 读取，不能写进 Makefile 配方——
#       Windows 下 make 把配方文本按 ANSI 代码页传给 shell，UTF-8 会变乱码。
set -euo pipefail

MK="${1:-Makefile}"

echo "用法：make <目标> [变量=值]"
echo
echo "可用目标："
grep -hE '^## [A-Za-z0-9_-]+:' "$MK" | sed -E 's/^## //' | while IFS= read -r line; do
  name=${line%%:*}
  desc=${line#*: }
  printf "  \033[36m%-16s\033[0m %s\n" "$name" "$desc"
done
echo

vars=$(grep -hE '^#HELP-VARS:' "$MK" | sed -E 's/^#HELP-VARS: *//' | head -1 || true)
site=$(grep -hE '^#HELP-SITE:' "$MK" | sed -E 's/^#HELP-SITE: *//' | head -1 || true)
[ -n "$vars" ] && echo "常用变量：$vars"
[ -n "$site" ] && echo "线上站点：$site"
