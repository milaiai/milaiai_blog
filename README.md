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
| `scripts/remote_build.py` | 发布：MD5 增量同步源码到 Oracle_180，并在 VPS 上编译到站点 `public/`（`make build_server` 调用） |
| `scripts/upload.py` | 旧方案（本机编译产物 + 增量上传），**已停用**，保留作回退 |
| `scripts/help.sh` | `make help` 的实现（从 Makefile 的 `## 目标: 说明` 注释生成） |

## 发布（源码同步到 Oracle_180，在 VPS 上编译）

线上 `https://www.milaiai.com/` 由 **Oracle_180** 的宝塔 nginx 直接托管
`/www/wwwroot/milaiai.com/milaiai_blog/public`。**产物不由本机生成、也不从本机上传**——
本机只把源码推上去，编译在 VPS 里做：

```
本机 C:/Home/msi_sync/milaiai_blog
        │  ① MD5 比对，只传改动过的源码（hugo.toml / content / layouts / assets / static / data / themes/Blonde）
        ▼
Oracle_180:/www/wwwroot/milaiai.com/milaiai_blog-src
        │  ② /usr/local/bin/hugo070 --gc --minify --cleanDestinationDir --destination <站点>/public
        ▼
Oracle_180:/www/wwwroot/milaiai.com/milaiai_blog/public   ← 宝塔 nginx 直接托管
```

```bash
make help           # 查看全部命令（直接 make 也显示帮助）
make preview        # 本地看效果（127.0.0.1:1313）
make build          # 本地版编译：baseURL = http://localhost:1313/（产物在 C:/Home/Produced/milaiai_blog/public）
make upload-check   # 只看这次会同步哪些源码到 VPS（不传、不编译）
make build_server   # 发布：同步源码 → 在 VPS 上编译 → 线上生效
make upload         # 同 build_server（旧命令名，保留兼容）
```

要点：

1. **本机产物只为自查**，落在 `C:/Home/Produced/milaiai_blog/public`（`hugo.toml` 的 `publishDir`），
   **刻意放在 Google Drive 同步盘之外**——否则 Drive 会反复上传变化中的 index.html，
   报 `Can't upload some files` 并生成 `xxx (1).html` 冲突副本。
2. **远端编译用 hugo070**：180 上的 `/usr/local/bin/hugo` 是 0.147（别的站点在用），
   本工程本地是 0.170，模板查找规则不同，所以 0.170 单独装成 `/usr/local/bin/hugo070`。
3. **默认不删远端多出的源码**：服务器源码目录里留着本地没有的历史文章（`Vins_Fusion`、`算法-*` 等），
   删掉再编译就会把那些页面从线上清掉；确需镜像时显式 `python3 scripts/remote_build.py --delete`。
4. 远端图片缓存放 `~/.cache/milaiai-blog-res`（在源码目录之外，不会被当成"多余源码"）。
5. **`public/.user.ini` 是宝塔留下的 root + immutable 文件**，`--cleanDestinationDir` 删它会报
   `unlinkat ... operation not permitted` 并让整次构建失败（页面已写一半，站点会处于半成品状态）。
   已在 `hugo.toml` 用 `[build.cleandestinationdir] keepfiles` 把它列进清理白名单——注意这个键会
   **覆盖**默认值，所以 Hugo 默认的 `.git/.gitignore/.gitattributes` 那条也显式写回来了。

远端映射写在 `Makefile` 顶部（`REMOTE=oracle180`、`SITE_PATH=...`、`SRC_DIR=$(SITE_PATH)-src`、`HUGO_BIN`），
换主机只改这几个变量。

**首次部署/换服务器**：VPS 上建源码目录并授权
`sudo mkdir -p /www/wwwroot/milaiai.com/milaiai_blog-src && sudo chown $USER:www ...-src`，
并装好 `hugo070`（extended 0.170；主题自带预编译 Tailwind，**不需要** Dart Sass）。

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
