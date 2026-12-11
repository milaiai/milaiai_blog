#!/bin/bash
# 生产入口：构建静态站点。
#
# 历史事故（2026-11 排查 milaiai.com 加载极慢时发现）：
#   这里曾执行 `hugo serve --bind=0.0.0.0 -b https://wwww.milaiai.com`
#   1) Hugo **开发服务器**被当作生产服务器对外提供服务；
#   2) compose 把 1313 端口直接映射到公网（158.101.146.180:1313 实测可直连）；
#   3) 页面被注入 /livereload.js（nginx 上 404）；
#   4) canonical / og:url / og:image 被写成 //milaiai.com:1313/，
#      而且域名多写了一个 w（wwww）。
#
# 现在改为：构建静态产物到 public/，由宿主机 nginx 直接托管。
# baseURL 取自 hugo.toml，不要在命令行覆盖，否则 canonical 又会跑偏。
set -euo pipefail

cd /root/blog

# --minify 压缩 HTML/CSS/JS；--gc 清理过期资源缓存
hugo --gc --minify -t Blonde

echo "[entrypoint] 静态站点已构建到 /root/blog/public"
echo "[entrypoint] 请在宿主机用 deploy/nginx/milaiai.conf 托管该目录"

exec "$@"
