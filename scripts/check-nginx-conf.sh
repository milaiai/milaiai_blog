#!/usr/bin/env bash
# check-nginx-conf.sh — 用本地 nginx 对 deploy/nginx/milaiai.conf 做语法校验。
#
# 生产配置不能靠肉眼过。做法：把配置里的路径替换成本地临时路径，
# 生成一份自签证书，然后 nginx -t。
#
# 依赖：nginx（scoop install nginx）、openssl、python。
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO/deploy/nginx/milaiai.conf"

NGX_BIN="$(command -v nginx || true)"
if [ -z "$NGX_BIN" ]; then
  for c in "$USERPROFILE/scoop/shims/nginx.exe" "$USERPROFILE/scoop/apps/nginx/current/nginx.exe" /usr/sbin/nginx; do
    if [ -x "$c" ]; then NGX_BIN="$c"; break; fi
  done
fi
if [ -z "$NGX_BIN" ]; then
  echo "找不到 nginx，先执行：scoop install nginx" >&2
  exit 1
fi
NGX_DIR="$(dirname "$NGX_BIN")"
# scoop 的 shim 在 scoop/shims/，真正的 nginx.exe 与 conf/ 在 scoop/apps/nginx/current/
if [ ! -f "$NGX_DIR/conf/mime.types" ]; then
  for c in "$USERPROFILE/scoop/apps/nginx/current" /etc/nginx /usr/local/etc/nginx; do
    if [ -f "$c/conf/mime.types" ]; then NGX_DIR="$c"; break; fi
  done
fi
NGX_FWD="$(cygpath -m "$NGX_DIR" 2>/dev/null || echo "$NGX_DIR")"

# 统一用 Windows 风格路径（原生 nginx.exe / python.exe / openssl.exe 才能识别）
WORK="$(cygpath -m "$(mktemp -d)")"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/conf" "$WORK/logs" "$WORK/public" "$WORK/certs"

# 自签证书（只用于语法校验）
# MSYS_NO_PATHCONV=1：否则 Git Bash 会把 "/CN=..." 当成路径转成 C:/.../CN=...
MSYS_NO_PATHCONV=1 openssl req -x509 -nodes -newkey rsa:2048 \
  -keyout "$WORK/certs/key.pem" -out "$WORK/certs/cert.pem" \
  -days 2 -subj "/CN=www.milaiai.com" >/dev/null

python - "$SRC" "$WORK" <<'PY'
import sys
src, work = sys.argv[1], sys.argv[2]
text = open(src, encoding='utf-8').read()
for a, b in {
    '/srv/milaiai_blog/public': work + '/public',
    '/etc/letsencrypt/live/www.milaiai.com/fullchain.pem': work + '/certs/cert.pem',
    '/etc/letsencrypt/live/www.milaiai.com/privkey.pem': work + '/certs/key.pem',
    '/var/log/nginx/milaiai': work + '/logs/milaiai',
    '/var/www/html': work + '/public',
}.items():
    text = text.replace(a, b)
open(work + '/conf/milaiai.conf', 'w', encoding='utf-8').write(text)
PY

cat > "$WORK/conf/nginx.conf" <<EOF
worker_processes 1;
error_log $WORK/logs/error.log;
pid $WORK/logs/nginx.pid;
events { worker_connections 64; }
http {
    include $NGX_FWD/conf/mime.types;
    default_type application/octet-stream;
    access_log $WORK/logs/access.log;
    client_body_temp_path $WORK/tmp_body;
    proxy_temp_path $WORK/tmp_proxy;
    fastcgi_temp_path $WORK/tmp_fastcgi;
    uwsgi_temp_path $WORK/tmp_uwsgi;
    scgi_temp_path $WORK/tmp_scgi;
    include $WORK/conf/milaiai.conf;
}
EOF

echo "== nginx -t =="
"$NGX_BIN" -p "$WORK/" -c "$WORK/conf/nginx.conf" -t 2>&1
echo "✓ 配置语法校验通过"
