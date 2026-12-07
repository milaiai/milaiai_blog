#!/bin/sh
# 本地开发预览服务器。
#
# 只监听本机回环地址。**不要**改成 --bind=0.0.0.0：
# 那会把 Hugo 开发服务器暴露到公网，并让页面注入 livereload.js、
# 把 canonical / og:url 写成 //milaiai.com:1313/（2026-11 线上事故）。
#
# 生产部署请用 scripts/build.sh 构建静态产物，由 nginx 直接托管 public/。
#
# 端口：默认 1313；被占时换端口跑  PORT=1314 make preview
set -e

PORT="${PORT:-1313}"

# 端口预检：Hugo 自己只会报 "bind: Only one usage of each socket address"，不说是谁占的
if (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; then
  cat >&2 <<EOF
⚠️  端口 $PORT 已被占用（多半是上次的 hugo server / npm start 没退干净）。

   换端口跑：      make preview PORT=1314
   清掉旧进程：    netstat -ano | grep ":$PORT" | grep LISTENING
                   taskkill //PID <上面的PID> //F
EOF
  exit 1
fi

# --destination 必须给：hugo server 虽然「页面走内存」，但**别名跳转页会落到
# publishDir**。publishDir 已指向 C:/Home/Produced/milaiai_blog/public（发布产物目录），
# 不加这个参数时，预览会把 `aliases: [x]` 的跳转页以 localhost:PORT 的 URL 写进去，
# 覆盖发布版构建结果；之后再 make upload 就会把这些 localhost 链接传上线。
exec hugo server \
  --bind=127.0.0.1 \
  --port="$PORT" \
  "--baseURL=http://localhost:$PORT/" \
  --destination "C:/Home/Produced/milaiai_blog/preview"
