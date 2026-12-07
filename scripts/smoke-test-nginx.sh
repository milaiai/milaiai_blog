#!/usr/bin/env bash
# smoke-test-nginx.sh — 用 deploy/nginx/milaiai.conf 真的起一个 nginx，
#                        托管构建产物，实测 Cache-Control 等响应头是否按预期生效。
#
# 用法：bash scripts/smoke-test-nginx.sh [public 目录]
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO/deploy/nginx/milaiai.conf"
PUBLIC="${1:-$REPO/public}"

if [ ! -d "$PUBLIC" ]; then
  echo "构建产物不存在：$PUBLIC" >&2
  echo "先跑：bash scripts/build.sh" >&2
  exit 1
fi

NGX_BIN="$(command -v nginx || true)"
if [ -z "$NGX_BIN" ]; then
  for c in "$USERPROFILE/scoop/shims/nginx.exe" "$USERPROFILE/scoop/apps/nginx/current/nginx.exe"; do
    if [ -x "$c" ]; then NGX_BIN="$c"; break; fi
  done
fi
if [ -z "$NGX_BIN" ]; then echo "找不到 nginx" >&2; exit 1; fi
NGX_DIR="$(dirname "$NGX_BIN")"
if [ ! -f "$NGX_DIR/conf/mime.types" ]; then
  for c in "$USERPROFILE/scoop/apps/nginx/current" /etc/nginx; do
    if [ -f "$c/conf/mime.types" ]; then NGX_DIR="$c"; break; fi
  done
fi
NGX_FWD="$(cygpath -m "$NGX_DIR")"
NGX_BIN_FWD="$(cygpath -m "$NGX_BIN")"

WORK="$(cygpath -m "$(mktemp -d)")"
PUBLIC_W="$(cygpath -m "$PUBLIC" 2>/dev/null || echo "$PUBLIC")"
cleanup() {
  # 只结束本脚本启动的 nginx 主进程，不做全局 taskkill，
  # 以免误杀机器上其它 nginx 实例。
  if [ -n "${NGX_PID:-}" ]; then
    kill "$NGX_PID" 2>/dev/null || true
    for _ in $(seq 1 10); do
      kill -0 "$NGX_PID" 2>/dev/null || break
      sleep 0.3
    done
    kill -9 "$NGX_PID" 2>/dev/null || true
  fi
  rm -rf "$WORK"
}
trap cleanup EXIT

mkdir -p "$WORK/conf" "$WORK/logs" "$WORK/certs"
MSYS_NO_PATHCONV=1 openssl req -x509 -nodes -newkey rsa:2048 \
  -keyout "$WORK/certs/key.pem" -out "$WORK/certs/cert.pem" \
  -days 2 -subj "/CN=www.milaiai.com" >/dev/null

python - "$SRC" "$WORK" "$PUBLIC_W" <<'PY'
import sys
src, work, public = sys.argv[1], sys.argv[2], sys.argv[3]
text = open(src, encoding='utf-8').read()
for a, b in {
    '/srv/milaiai_blog/public': public,
    '/etc/letsencrypt/live/www.milaiai.com/fullchain.pem': work + '/certs/cert.pem',
    '/etc/letsencrypt/live/www.milaiai.com/privkey.pem': work + '/certs/key.pem',
    '/var/log/nginx/milaiai': work + '/logs/milaiai',
    '/var/www/html': work + '/public',
    'listen 80;': 'listen 8080;',
    'listen [::]:80;': '',
    'listen 443 ssl;': 'listen 8443 ssl;',
    'listen [::]:443 ssl;': '',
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

"$NGX_BIN_FWD" -p "$WORK/" -c "$WORK/conf/nginx.conf" -t >/dev/null 2>&1 || {
  echo "nginx -t 失败" >&2; "$NGX_BIN_FWD" -p "$WORK/" -c "$WORK/conf/nginx.conf" -t 2>&1; exit 1; }

# Windows 版 nginx 不 daemonize，必须放后台跑，否则脚本会一直挂着
"$NGX_BIN_FWD" -p "$WORK/" -c "$WORK/conf/nginx.conf" &
NGX_PID=$!

BASE="https://127.0.0.1:8443"

# 等端口就绪
ready=0
for _ in $(seq 1 30); do
  if curl -sS -k -o /dev/null --max-time 2 "$BASE/" 2>/dev/null; then ready=1; break; fi
  sleep 0.5
done
if [ "$ready" -ne 1 ]; then
  echo "nginx 未能启动，错误日志：" >&2
  cat "$WORK/logs/error.log" >&2 2>/dev/null || true
  exit 1
fi

BASE="https://127.0.0.1:8443"
printf "%-42s %-6s %s\n" "路径" "状态" "Cache-Control"
printf "%-42s %-6s %s\n" "----" "----" "-------------"

check() {
  local path="$1"
  local out
  out="$(curl -sS -k -o /dev/null -D - --max-time 10 "$BASE$path" 2>/dev/null || true)"
  local code cc
  code="$(printf '%s' "$out" | head -1 | awk '{print $2}')"
  cc="$(printf '%s' "$out" | grep -i '^cache-control:' | head -1 | sed 's/^[Cc]ache-[Cc]ontrol: *//' | tr -d '\r')"
  [ -z "$code" ] && code="ERR"
  [ -z "$cc" ] && cc="(无)"
  printf "%-42s %-6s %s\n" "$path" "$code" "$cc"
}

check "/"
check "/post/graph-rag/"
check "/css/style.min.0000000000000000000000000000000000000000000000000000000000000000.css"
CSSF="$(ls "$PUBLIC/css" | grep -E '^style\.min\.[0-9a-f]{64}\.css$' | head -1)"
[ -n "$CSSF" ] && check "/css/$CSSF"
CUSTOMF="$(ls "$PUBLIC/css" | grep -E '^custom\.min\.[0-9a-f]{64}\.css$' | head -1)"
[ -n "$CUSTOMF" ] && check "/css/$CUSTOMF"
IMG="$(ls "$PUBLIC/img/ext" 2>/dev/null | grep -E '\.(jpg|png|gif)$' | head -1)"
[ -n "$IMG" ] && check "/img/ext/$IMG"
check "/livereload.js"
check "/hugo.toml"
check "/404.html"
