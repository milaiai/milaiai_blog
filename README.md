# Requirement
- Get NVM
```sh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.3/install.sh | bash
```
- Install node.js
```sh
nvm install v22.16.0
```
- [Hugo Extend](https://github.com/gohugoio/hugo/releases/tag/v0.147.9)
Must install extended version
- npm

```sh
npm install -g postcss-cli
npm install -g autoprefixer
npm install fuse.js
```

- themei: https://themes.gohugo.io/blonde/
```sh
$ git submodule add https://github.com/opera7133/Blonde.git themes/Blonde
$ cd themes/Blonde
$ npm install
```
Update the theme

```sh
git submodule update --remote --merge
```

# Usage
## Run

```sh
npm run start

hugo server --renderToDisk
hugo server --renderToDisk --disableFastRender -t Blonde

hugo --gc -v -t Blonde

hugo server --bind=0.0.0.0 --baseURL=http://www.milaiai.com --port=1313
```

> ⚠ 最后一条 `--bind=0.0.0.0` 的写法**不要再用于生产**：那是 Hugo 开发服务器，
> 会注入 livereload.js、把 canonical/og 写成带 1313 的地址，而且会把端口暴露到公网。
> 生产请用下面的 `scripts/build.sh` 构建静态产物，由 nginx 直接托管。

## Build（生产）

```sh
bash scripts/build.sh            # 构建到 public/（--gc --minify）
bash scripts/build.sh public_v2  # 构建到指定目录
```

产物 `public/` 由 nginx 直接托管，配置见 `deploy/nginx/milaiai.conf`，
上线步骤见 `deploy/README.md`。

## Scripts

| 脚本 | 作用 |
|------|------|
| `scripts/build.sh` | 生产构建，产出可分发的静态站点 |
| `scripts/check-nginx-conf.sh` | 用本地 nginx 对 `deploy/nginx/milaiai.conf` 做语法自检（`nginx -t`） |
| `scripts/smoke-test-nginx.sh` | 真起一个 nginx 托管构建产物，实测 Cache-Control 等响应头 |
| `scripts/localize-images.py` | 把 content 里引用的境外图片下载到 `static/img/ext/` 并改写引用；同时生成 `data/imgdims.yaml` |
| `scripts/new-post.sh` | 新建文章并自动打标签/分类/缩略图 |
| `scripts/remote_build.py` | 备选发布：MD5 增量同步源码到 Oracle_180 并在 VPS 上编译（`make build_remote`） |
| `scripts/upload.py` | 发布：MD5 增量上传产物到站点 `public/`（`make upload` 调用） |
| `scripts/help.sh` | `make help` 的实现（从 Makefile 的 `## 目标: 说明` 注释生成） |

## 发布（本机编译 → 传产物到 Oracle_180）

线上 `https://www.milaiai.com/` 由 **Oracle_180** 的宝塔 nginx 直接托管
`/www/wwwroot/milaiai.com/milaiai_blog/public`。

```
本机 C:/Home/Produced/milaiai_blog/public   ← hugo --baseURL 域名 编译到这里（**同步盘之外**）
        │  MD5 比对：只传内容变了的文件（一条 sftp 批量 put）
        ▼
Oracle_180:/www/wwwroot/milaiai.com/milaiai_blog/public   ← 宝塔 nginx 直接托管
```

```bash
make help           # 查看全部命令（直接 make 也显示帮助）
make preview        # 本地看效果（127.0.0.1:1313，含草稿）
make build          # 调试版编译：baseURL = http://localhost:1313/（不进线上）
make build_server   # 发布版编译：baseURL = https://www.milaiai.com/（只编译，不上传）
make upload-check   # 发布版编译 + 只列差异，不实际传
make upload         # 发布版编译 + 增量上传产物 → 线上（＝上线）
```

要点：

1. **产物不落在同步盘里**：`hugo.toml` 的 `publishDir` 指向 `C:/Home/Produced/milaiai_blog/public`，
   否则 Google Drive 会反复上传变化中的 `index.html`，报 `Can't upload some files` 并生成 `xxx (1).html` 冲突副本。
2. **只传 `public/`**：远端 `content/` 是早先「服务器上重新构建」思路的遗留副本，线上没有 `/content/` 直链，
   2026-12-06 起不再上传（需要时 `python3 scripts/upload.py --only content`）。
3. **默认不删远端多余文件**（`.user.ini`、`acme-challenge` 这些不能删）；确需镜像加 `--delete`。
4. **Windows 大小写坑**：`content/disclaimer.md` 曾经有 `aliases: ["Disclaimer"]`，Windows 大小写不敏感，
   别名目录与正文页目录撞成同一个（目录名取 `Disclaimer`、内容是正文页），传到 Linux 后 `/disclaimer/`
   一直是旧版本。已去掉该别名——**以后给页面加 alias 时，别让别名与正文 slug 只差大小写**。
5. 服务器侧**不需要** hugo 或 dart-sass —— 它只收静态文件。

### 备选：让 VPS 自己编译（`make build_remote`）

```bash
make remote-check     # 只列这次会同步哪些源码
make build_remote     # 同步源码 → VPS 编译 → 线上生效
```

前提：180 上装了 `/usr/local/bin/hugo070`（0.170；系统自带的 `hugo` 是 0.147，别的站在用），
源码目录 `/www/wwwroot/milaiai.com/milaiai_blog-src`（`/www/wwwroot` 属 root，首次要 sudo 建 + chown）。
远端编译用 `--destination` + `HUGO_RESOURCEDIR=$HOME/.cache/milaiai-blog-res` 覆盖 Windows 盘符路径，
并靠 `[build.cleandestinationdir] keepfiles` 保住 `public/.user.ini`（root + immutable，删它会报
`unlinkat ... operation not permitted` 并让构建以 ERROR 结束）。

> 主题自带的是**已编译好的** Tailwind 产物，项目里也没有 `postcss.config.js`，
> 所以构建**不需要** postcss-cli / autoprefixer（以前需要，装不上就直接构建失败）。

- docer proxy
```sh
sudo vim /etc/systemd/system/docker.service.d/http-proxy.conf 

[Service] 
Environment="HTTP_PROXY=http://X.X.X.X:80" 
Environment="HTTPS_PROXY=http://X.X.X.X:443"

sudo systemctl daemon-reload 
sudo systemctl restart docker 
sudo systemctl show --property=Environment docker
```

# Errors

- hugo.IsServer

```sh
can't evaluate field IsServer in type interface {}
```

IsServer was only added to Hugo in version 0.120.0, so if you’re using an older version, you’ll see this error..

See https://techoverflow.net/2024/09/16/how-to-fix-hugo-can-t-evaluate-field-isserver-in-type-interface/
- TOCSS error
```sh
Error: error building site: TOCSS: failed to transform "/ananke/css/main.css" (text/css). Check your Hugo installation; you need the extended version to build SCSS/SASS with transpiler set to 'libsass'.: this feature is not available in your current Hugo version, see https://goo.gl/YMrWcn for more information
```
A: install hugo_extend

# References 
- [Upgrading Node.js to the latest version](https://stackoverflow.com/questions/10075990/upgrading-node-js-to-the-latest-version)
- [nvm install](https://bmhiamso1.medium.com/ubuntu-%E5%AE%89%E8%A3%9D-nvm-npm-3bf6bffa9152)
