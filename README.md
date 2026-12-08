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

## 新建文章

```sh
make new visual-jev            # 位置参数写法（推荐）
make new ARGS=visual-jev       # 等价的旧写法
```

会创建 page bundle `content/post/<slug>/index.md`（`draft = true`），并试着从标题/正文
自动提取 tags（限 20 个预设标签）、categories（9 个预设分类）与缩略图；正文还没写时
自然提不出来，**写完正文再跑一次同一条命令即可重新打标签**（不会覆盖已有的 title/date，
也不会覆盖非默认的 image）。

两个坑（2026-12-08 修）：

- **Hugo 0.170 的 `hugo new` 路径必须落到文件名**，传目录（`post/foo`）会报
  `failed to resolve "post/foo" to an archetype template` 且什么都不创建。脚本里已固定写成
  `post/<slug>/index.md`。
- **Makefile 的配方里不能写中文**：Windows 版 make 按 ANSI 代码页把配方文本交给 shell，
  中文会变乱码并把引号弄坏（实测 `unexpected EOF while looking for matching '"'`）。
  提示语一律放在脚本文件里。

## Scripts

| 脚本 | 作用 |
|------|------|
| `scripts/build.sh` | 生产构建，产出可分发的静态站点 |
| `scripts/check-nginx-conf.sh` | 用本地 nginx 对 `deploy/nginx/milaiai.conf` 做语法自检（`nginx -t`） |
| `scripts/smoke-test-nginx.sh` | 真起一个 nginx 托管构建产物，实测 Cache-Control 等响应头 |
| `scripts/localize-images.py` | 把 content 里引用的境外图片下载到 `static/img/ext/` 并改写引用；同时生成 `data/imgdims.yaml` |
| `scripts/new-post.sh` | 新建文章并自动打标签/分类/缩略图（`make new <slug>`；对已存在的文章再跑一次＝重新打标签） |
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
make upload-check   # 只列差异：这次会传哪些文件（不实际传，线上不变）
make upload         # 发布：本机用域名编译 → 增量上传产物 → 线上生效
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
5. 服务器侧**不需要** hugo 或 dart-sass —— 它只收静态文件，服务器上也不保留源码副本。


> 主题自带的是**已编译好的** Tailwind 产物，项目里也没有 `postcss.config.js`，
> 所以构建**不需要** postcss-cli / autoprefixer（以前需要，装不上就直接构建失败）。

## 文章大纲（TOC）

目录是**右侧栏的粘性小部件**（外观对齐 Stack 主题那张「# 目录」卡片：白底圆角 + 圆点列表），
只在**全篇标题 ≥ 2 个**时出现；小屏侧栏整列隐藏，此时同一张卡片改插在正文上方兜底。
实现不依赖主题，也不走 `.TableOfContents`：

| 文件 | 作用 |
| --- | --- |
| `layouts/partials/widgets/toc.html` | 侧栏小部件：套 `panel` 卡片壳 + 滚动高亮脚本（按标题偏移判定） |
| `layouts/partials/toc.html` | 标题树公共部分：剥「虚拟根」→ 计数 → 输出 `.toc-card`，`variant` 区分 sidebar / inline |
| `layouts/partials/toc-item.html` | 递归渲染单个条目（入参 dict），`where .Headings "Level" ">" 0` 判断有无子级 |
| `layouts/post/single.html` | 正文上方调用 inline 版兜底（≥1024px 由 CSS 隐藏） |
| `hugo.toml` | `params.widgets.widgets = ["toc", "tags", ...]`，toc 放第一位 |
| `assets/css/custom.css` | `.toc-card*` / `.toc-nav*` 样式，`.widget-col` 整列 sticky，`.is-current` 高亮 |

要点：

1. **两种标题形态都要兼容**：多数文章用 `#` 当章节标题，顶层就是 h1 节点；而只写 `##` 的文章
   （如 Qwen-Audio-Jev），`.Fragments.Headings` 顶层只有一个 `Level 0`、`Title` 为空的「虚拟根」，
   真实标题在其 `.Headings` 里。不剥这层，顶层计数恒为 1，目录整块不渲染（2026-12-07 踩过）。
2. **计数改用 `.Fragments.Identifiers`**（全篇标题总数），外加「第一个标题须 ≤ h3」的护栏，
   避免标题全在 h4 以下时输出空列表。
3. **吸附要加在「列」上，不是加在卡片上**：`.widget-col { position: sticky; top: 1rem; align-self: start;
   max-height: calc(100vh - 2rem); overflow-y: auto }`。卡片自己 sticky 的包含块只有卡片高度，
   点目录跳转后一滚就跟着走（2026-12-07 的实际故障）；单元格的包含块是整行，才钉得住。
   整列比视口高时给它内部滚动，下面的部件仍够得到。
4. **滚动高亮按位置算，不靠 IntersectionObserver 判定**：取「最后一个 `getBoundingClientRect().top <= 80`
   的标题」当当前章节。IO 的 rootMargin 只覆盖顶部一条带，跳转落点在两标题之间时一条都不亮（踩过）。
   IO 只作为“再算一次”的触发器；滚动事件用 50ms 时间节流（离屏/后台 iframe 里 rAF 不触发）。
   锚点 href 是百分号编码的，`decodeURIComponent` 后再 `getElementById` 才能命中中文 id。
5. **锚点偏移**：`.prose h1~h4 { scroll-margin-top }`，跳转后标题不贴视口顶边。
6. `hugo.toml` 里 `darkmode = "light"`，暗色规则（`html.dark .toc-*`）已写好但当前不生效。
7. **断点**：Blonde 的侧栏是 `hidden lg:block`（1024px）——125% 缩放的 1080p 屏实际 CSS 宽度只有
   ~860，侧栏整列消失、点目录跳转后右边就空了（2026-12-07 的真实反馈）。所以用 `.article-grid`
   （`single.html` 里显式加的类）在 **900–1023px** 把侧栏放出来、正文单元格由 span 3 收成 span 2；
   **<900px** 侧栏仍隐藏，改用 `<details>` 折叠条：默认收起成一条 sticky 的「# 目录」细条，
   点开才展开（`max-height: 55vh` 内部滚动），跳到深处章节也够得到。

### 预览与发布产物必须分开

`hugo server` 的页面走内存，但**别名跳转页会写进 `publishDir`**（这里指向
`C:/Home/Produced/milaiai_blog/public`）。所以 `run.sh` 给预览单独指定了
`--destination C:/Home/Produced/milaiai_blog/preview`：否则本地预览会把
`aliases` 的跳转页以 `http://localhost:PORT/...` 的 URL 覆盖进发布产物目录，
随后一次 `make upload` 就会把这些 localhost 链接传上线（2026-12-07 实际踩到过）。

### 页头粘顶与「差一条」（已修）

页头（`.site-header`）是 `position: sticky; top: 0`，高度**不是常量**——桌面一行、手机折行、
展开汉堡菜单后更高。故 `header.html` 末尾的脚本实测 `offsetHeight` 写进 CSS 变量 `--header-h`，
`resize` 与汉堡按钮点击后重测。凡是"要在页头下方开始"的东西都引用它：

- `.widget-col` 的 `top` / `max-height`（目录列吸附线）
- `.toc-card--inline` 的 `top`（窄屏折叠条）
- `.prose h1~h4` 的 `scroll-margin-top: calc(var(--header-h) + var(--anchor-gap))`，其中 `--anchor-gap`
  桌面 24px、`<900px` 56px（让开折叠条）

**高亮阈值必须和 `scroll-margin-top` 用同一组变量**：脚本读 `--header-h` + `--anchor-gap` 再 +8px 容差。
早先阈值写死 `headerH + 24` 而窄屏 `scroll-margin` 是 `headerH + 56`，落点比阈值低一条，
点「二、HUD 的基本技术」高亮的却是「1.5 关键指标」。

`hugo server` 下 head 里若直接引用全局资源 `$styles.RelPermalink`，该资源不会被落进内存
publisher，`/css/style.css` 静默 404 → 预览页变裸 HTML（只剩 `custom.css` 生效）。现改为一律
`minify` 后再引用（开发用 `/css/style.min.css`、生产用指纹版），两者都会正常发布。

### 改了 CSS 却看不到变化（已修）

`custom.css` 原先在 `static/` 下、由 `{{ "css/custom.css" | relURL }}` 引用，URL 恒定 →
浏览器长期缓存旧文件，改完样式在预览里毫无变化，很容易被误判成「样式没生效」。
现迁到 `assets/css/custom.css`，head 里走 `resources.Get | minify | fingerprint "sha256"`，
输出 `/css/custom.min.<64位哈希>.css` 并附 `integrity`：**内容一变 URL 就变**，缓存问题自然消失。
`scripts/smoke-test-nginx.sh` 也改成按实际文件名探测，不再写死 `/css/custom.css`。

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

- `make upload` / `ssh oracle180` 报 `expecting SSH2_MSG_KEX_ECDH_REPLY` 后 `Connection reset`

  不是 sshd 或密码问题，是**握手包被 MTU 掐掉**：OpenSSH 9.x 默认首选后量子
  `sntrup761x25519-sha512`，KEX 交换的大包（>1.4 KB）在国内→东京的窄 MTU 路径上被丢，
  表现就是「TCP 能连、握手到一半 reset/timeout」，与 `VPS.md` 里 ZGO 压 MTU 1400 那条同源。
  修法（已写进 `~/.ssh/config` 的 `oracle180` / `oracle48` 两段，按序协商）：

  ```sshconfig
  KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,sntrup761x25519-sha512@openssh.com
  ```

  另注：`Oracle_180` 的 22 端口从国内裸 IP **时通时断**（443 正常），连续重试太多会被
  fail2ban 类规则拉黑一段时间（表现为 `Connection reset` 或纯 timeout），此时**停手等一段时间**
  再单个尝试，比持续重试更快恢复。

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
