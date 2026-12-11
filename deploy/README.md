# 部署指南 —— milaiai.com

> 对应 2026-11 的站点优化：把「Hugo 开发服务器当生产服务器」改成「构建静态产物 + nginx 托管」，
> 图片全部收回站内，补上静态资源缓存策略。

---

## 一、这次改了什么

| # | 问题 | 改动 |
|---|------|------|
| 1 | 生产环境跑 `hugo serve`（开发服务器），1313 端口映射到公网，页面注入 livereload.js，canonical/og 写成 `//milaiai.com:1313/` | `docker/entrypoint.sh` 改为正式构建 `hugo --gc --minify`；`docker-compose.yml` 删除 `ports: - 1313:1313`；`hugo.toml` 的 baseURL 修正为 `https://www.milaiai.com/`；`run.sh` 改为仅本机预览 |
| 2 | 首屏 8 张图全部来自境外 CDN，无懒加载、无宽高 | 97 张图下载到 `static/img/ext/` 并改写为站内路径；新增 `_markup/render-image.html` 渲染钩子（`loading="lazy"` + `decoding="async"` + `width`/`height`）；MathJax 改为仅含公式的页面才加载且加 `defer` |
| 3 | 静态资源没有 `Cache-Control` | 新增 `deploy/nginx/milaiai.conf`：带哈希的 CSS `immutable` 1 年、图片 30 天、其余静态 7 天、HTML 每次校验 |
| 附带 | 主题的 `postCSS` 是空转却让构建依赖 `postcss-cli` 二进制，没装就直接 panic | `layouts/partials/head.html` 去掉 `postCSS` 调用（主题自带的是已编译好的 Tailwind 产物，输出等价） |
| 附带 | 主题没有任何 `img` 规则，正文图按原始像素宽渲染会溢出容器 | `static/css/custom.css` 补 `.prose img { max-width:100%; height:auto }` |

---

## 二、上线步骤（在 <SERVER_IP> 上执行）

### 0. 先在本地验证

```bash
bash scripts/build.sh                 # 构建
bash scripts/check-nginx-conf.sh      # nginx 配置语法自检
bash scripts/smoke-test-nginx.sh      # 真起 nginx 实测 Cache-Control
```

### 1. 拉取代码并构建

```bash
cd <仓库路径>            # 例如 /home/ubuntu/milaiai_blog
git pull
bash scripts/build.sh    # 产出 public/
```

如果用 Docker（推荐，Hugo 版本与线上一致）：

```bash
docker compose -f docker/docker-compose.yml up -d --build
```

> 容器启动时会自动执行 `hugo --gc --minify`，产物直接落在宿主机仓库的 `public/`（靠 `..:/root/blog` 挂载）。

### 2. 装 nginx 配置

```bash
sudo cp deploy/nginx/milaiai.conf /etc/nginx/sites-available/milaiai
sudo ln -sf /etc/nginx/sites-available/milaiai /etc/nginx/sites-enabled/milaiai
```

⚠ **必须先改两处**：

- `root /srv/milaiai_blog/public;` → 改成仓库里 `public/` 的**真实绝对路径**
- TLS 证书路径 → 改成实际证书位置

如果 `nginx -t` 报 `no resolver defined to resolve ...`，在 `/etc/nginx/nginx.conf` 的 `http {}` 里加：

```nginx
resolver 223.5.5.5 119.29.29.29 valid=300s;
```

然后可以取消 `milaiai.conf` 里 `ssl_stapling` 两行的注释。

### 3. 先切 nginx 到静态托管（此时旧容器还在跑，零中断）

```bash
sudo nginx -t && sudo systemctl reload nginx
```

> 顺序很重要：**先 reload nginx 让它直接托管 `public/`，确认站点正常之后**再去重建容器。
> 反过来做（先拆容器再 reload nginx）会出现一个站点不可访问的窗口。

先验证这一步已经生效：

```bash
curl -sI https://www.milaiai.com/ | grep -i cache-control
#   → public, max-age=0, must-revalidate
curl -s https://www.milaiai.com/ | grep -c ':1313'      # 应为 0
curl -s https://www.milaiai.com/ | grep -c 'livereload'  # 应为 0
```

### 4. 关掉 1313（这一步是本次修复的安全核心）

```bash
# 4.1 确认 compose 里已经没有 1313 映射（本次改动已删除该 ports 项）
grep -n "1313" docker/docker-compose.yml    # 应该没有输出

# 4.2 重建/重启容器（让它不再发布端口）
docker compose -f docker/docker-compose.yml up -d --build

# 4.3 防火墙封掉 1313（如果之前放行过）
sudo ufw deny 1313/tcp        # 或 iptables -A INPUT -p tcp --dport 1313 -j DROP

# 4.4 验证外部已不可达（在本机执行）
curl -m 5 http://<SERVER_IP>:1313/    # 应当超时/拒绝
```

### 5. 最终验证

```bash
# 首页正常，且不再有 1313
curl -sI https://www.milaiai.com/ | head -20
curl -s https://www.milaiai.com/ | grep -c ':1313'      # 应为 0
curl -s https://www.milaiai.com/ | grep -c 'livereload'  # 应为 0

# 静态资源缓存头
curl -sI https://www.milaiai.com/css/style.min.<hash>.css | grep -i cache-control
#   → public, max-age=31536000, immutable
curl -sI https://www.milaiai.com/img/ext/xxx.jpg | grep -i cache-control
#   → public, max-age=2592000, stale-while-revalidate=86400

# canonical 正确
curl -s https://www.milaiai.com/ | grep -o 'rel=canonical[^>]*'
#   → rel=canonical href=https://www.milaiai.com/
```

---

## 三、回滚

改动前的部署方式是「nginx 反代 1313 的 hugo server」。若新方案出问题：

```bash
# 1. 恢复旧的 nginx 配置（反代到 1313）
sudo cp /etc/nginx/sites-available/milaiai.bak /etc/nginx/sites-available/milaiai
sudo nginx -t && sudo systemctl reload nginx

# 2. 恢复 compose 的端口映射并重启
#    （ports: - 1313:1313，entrypoint 换回 hugo serve）
docker compose -f docker/docker-compose.yml up -d --build
```

> 注意：回滚会把「1313 暴露公网」「livereload 注入」「canonical 带 1313」这三个问题一起带回来。

---

## 四、日常更新流程

```bash
cd <仓库路径>
git pull
bash scripts/build.sh
sudo systemctl reload nginx        # 纯静态文件替换，reload 即可，无需重启
```

改完文章后想预览：

```bash
bash run.sh          # http://localhost:1313 （仅本机，不对外）
```

---

## 五、尚未处理（可选后续）

- **源站到国内的链路质量**：本次三个问题都是站点自身配置，但首屏慢的另一半原因是「国内 → DigitalOcean 纽约」这条链路的丢包（5 秒硬超时 + 16KB 边界断流）。加 Cloudflare CDN 是最直接的下一步。
- **MathJax 自托管**：目前仍从 jsDelivr 加载（1.17 MB），但已改为按需 + `defer`，不再阻塞渲染。可进一步把 `mathjax@3/es5` 整棵树放进 `static/js/mathjax/`。
- **图片压缩**：站内图片是原图，个别超过 6 MB。移到 `assets/` 并用 Hugo 图片管道出 WebP + 多尺寸 srcset 可再省一大截。
- **容器权限**：docker-compose 里仍有 `privileged: true`，现在容器只做构建，已无必要，可去掉。
