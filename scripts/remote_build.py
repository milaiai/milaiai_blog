#!/usr/bin/env python3
"""把站点源码增量同步到 VPS，并在 VPS 上执行 hugo 编译发布版。

为什么这么做
------------
工程放在 Google Drive 同步盘（C:\\Home\\msi_sync）里。以前的做法是「本地编译出
public/ → sftp 上传产物」，public/ 里上千个 index.html 每次构建都变，Drive 一边
上传一边看到文件变化，就反复报 "Can't upload some files" 并生成 xxx (1).html 冲突
副本。改成「只传源码、在 VPS 上编译」后：
  * 本地不再需要 public/ 参与同步（本地编译产物落在 C:\\Home\\Produced\\milaiai_blog）
  * 上传量从「上千个产物文件 + content 副本」降到「约 570 个源码文件」，且只有
    改动过的才传；content/ 不必再单独传一份到站点目录（图片随编译进 public/）

用法
----
    python3 scripts/remote_build.py              # 同步源码 + 远端编译
    python3 scripts/remote_build.py --dry-run    # 只列差异，不同步、不编译
    python3 scripts/remote_build.py --no-build   # 只同步源码，不编译
    python3 scripts/remote_build.py --delete     # 同时删掉远端多出的源码（谨慎）

默认**不删**远端多出的源码：服务器源码目录里留着本地没有的历史文章
（Vins_Fusion、算法-* 等），删掉再编译就会把那些页面从线上清掉。

环境变量
--------
    REMOTE      SSH 别名（默认 oracle180）
    SRC_DIR     远端源码目录（默认 /www/wwwroot/milaiai.com/milaiai_blog-src）
    TARGET      远端产物目录（默认 <站点目录>/public，nginx 直接托管）
    SITE_URL    发布域名，传给 hugo --baseURL（默认 https://www.milaiai.com/）
    HUGO_BIN    远端 hugo 可执行文件（默认 /usr/local/bin/hugo070）

为什么 HUGO_BIN 不是 hugo
------------------------
oracle180 上的 /usr/local/bin/hugo 是 0.147（别的站点在用），本工程本地是 0.170，
两者模板查找规则不一致。所以 0.170 单独装成 /usr/local/bin/hugo070，本工程显式指定。

首次部署（只在换服务器时需要，VPS 上执行一次）
----------------------------------------------
    sudo mkdir -p /www/wwwroot/milaiai.com/milaiai_blog-src
    sudo chown $USER:www /www/wwwroot/milaiai.com/milaiai_blog-src
    # 并确认已装：/usr/local/bin/hugo070（extended 0.170）
    # 主题 Blonde 自带预编译 Tailwind CSS，不需要 Dart Sass
"""
import fnmatch
import hashlib
import os
import subprocess
import sys
import tempfile
import time

REMOTE = os.environ.get("REMOTE", "oracle180")
SRC_DIR = os.environ.get("SRC_DIR", "/www/wwwroot/milaiai.com/milaiai_blog-src").rstrip("/")
SITE_DIR = os.environ.get("SITE_DIR", "/www/wwwroot/milaiai.com/milaiai_blog").rstrip("/")
TARGET = os.environ.get("TARGET", SITE_DIR + "/public").rstrip("/")
SITE_URL = os.environ.get("SITE_URL", "https://www.milaiai.com/")
HUGO_BIN = os.environ.get("HUGO_BIN", "/usr/local/bin/hugo070")

# 要同步到 VPS 的源码（相对工程根目录）
PATHS = ["hugo.toml", "content", "layouts", "assets", "static", "data", "themes/Blonde"]

# 不同步：主题自带的演示站、git 元数据、node_modules、系统垃圾文件
EXCLUDES = [
    "themes/Blonde/demo/*",
    "themes/Blonde/exampleSite/*",
    "themes/Blonde/.git/*",
    "themes/Blonde/node_modules/*",
    "*/node_modules/*",
    "*/__pycache__/*",
    "resources/*",
    "*.DS_Store",
    "Thumbs.db",
    ".hugo_build.lock",
]

ARGS = sys.argv[1:]
DRY_RUN = "--dry-run" in ARGS
NO_BUILD = "--no-build" in ARGS
DELETE = "--delete" in ARGS

def excluded(rel):
    return any(fnmatch.fnmatch(rel, pat) for pat in EXCLUDES)


def local_files():
    """返回 {相对路径: (绝对路径, md5)}"""
    out = {}
    for top in PATHS:
        if os.path.isfile(top):
            with open(top, "rb") as f:
                out[top] = (top, hashlib.md5(f.read()).hexdigest())
            continue
        for dirpath, dirnames, filenames in os.walk(top):
            dirnames[:] = [
                d for d in dirnames
                if not excluded(os.path.join(dirpath, d).replace(os.sep, "/") + "/x")
            ]
            for name in filenames:
                full = os.path.join(dirpath, name)
                rel = os.path.relpath(full, ".").replace(os.sep, "/")
                if excluded(rel):
                    continue
                h = hashlib.md5()
                with open(full, "rb") as f:
                    for chunk in iter(lambda: f.read(1024 * 256), b""):
                        h.update(chunk)
                out[rel] = (full, h.hexdigest())
    return out


def run(args, stdin_bytes=None):
    return subprocess.run(args, input=stdin_bytes, stdout=subprocess.PIPE, stderr=subprocess.PIPE)

# 本机到 VPS 的上行很不稳（实测 13–33 KB/s，还经常 reset），这些报错是链路问题，
# 不是命令本身出错——重试几次就能过去。
NET_ERRORS = (
    "Connection closed", "Connection reset", "Broken pipe",
    "Connection timed out", "Operation timed out", "Timeout, server",
    "kex_exchange_identification", "ssh_exchange_identification",
    "No route to host", "Network is unreachable",
)


def run_ssh(args, stdin_bytes=None, attempts=3, delay=6, echo=False):
    """跑一条 ssh 命令，链路中断类错误自动重试；真·命令失败立即返回。"""
    r = None
    for i in range(1, attempts + 1):
        r = run(args, stdin_bytes=stdin_bytes)
        out = r.stdout.decode("utf-8", "replace")
        err = r.stderr.decode("utf-8", "replace")
        if echo:
            sys.stdout.write(out)
            sys.stderr.write(err)
            sys.stdout.flush()
        if r.returncode == 0:
            return r
        blob = out + err
        if not any(k in blob for k in NET_ERRORS):
            return r
        if i < attempts:
            last_line = ([l for l in err.splitlines() if l.strip()] or ["(无输出)"])[-1]
            print("      ⚠️ 链路中断（第 %d/%d 次），%d 秒后重试：%s"
                  % (i, attempts, delay, last_line), flush=True)
            time.sleep(delay)
    return r


def remote_manifest():
    """远端 {相对路径: md5}；用 find + md5sum，路径里的中文/空格按 UTF-8 原样保留"""
    cmd = ("cd %s 2>/dev/null && find . -type f -print0 | xargs -0 -r md5sum" % SRC_DIR)
    r = run_ssh(["ssh", REMOTE, cmd])
    if r.returncode != 0:
        stderr = r.stderr.decode("utf-8", "replace")
        if "No such file" in stderr or "cannot cd" in stderr:
            return {}
        sys.exit("❌ 读取远端清单失败：\n" + stderr)
    out = {}
    for line in r.stdout.decode("utf-8", "surrogateescape").splitlines():
        if "  " not in line:
            continue
        h, path = line.split("  ", 1)
        if path.startswith("./"):
            path = path[2:]
        # hugo 在源码目录里留下的运行时垃圾，不算"远端多余源码"
        if path in (".hugo_build.lock",) or path.startswith("resources/"):
            continue
        out[path] = h
    return out


def mkdirs(items):
    """sftp 的 put 不会自动建目录，先把这次要传的文件的父目录全部 mkdir -p"""
    dirs = sorted({os.path.dirname(rel) for rel, _ in items if os.path.dirname(rel)})
    if not dirs:
        return
    # 目录太多时分批，避免命令行过长
    for i in range(0, len(dirs), 60):
        chunk = dirs[i:i + 60]
        mk = "mkdir -p " + " ".join("'%s/%s'" % (SRC_DIR, d) for d in chunk)
        r = run_ssh(["ssh", REMOTE, mk])
        if r.returncode != 0:
            sys.exit("❌ 创建远端子目录失败：\n" + r.stderr.decode("utf-8", "replace"))


def upload_sftp(items, batch_size=25):
    """分批 sftp 上传，每批单独一条连接。

    为什么不用一条大 sftp 会话 / 一次 tar 流：
      * tar 流在 Git Bash + 慢上行下会卡住（本地 tar 写满管道、远端解包进度不可见，
        中途失败还要重来）；
      * 分批 put 每批都是原子的，失败只影响当前批，重跑即可续传（按 MD5 重算差异）；
      * 每批打一行进度，慢链路下能看出到底有没有在走。
    """
    total = len(items)
    done = 0
    for i in range(0, total, batch_size):
        chunk = items[i:i + batch_size]
        fd, batch = tempfile.mkstemp(suffix=".txt")
        os.close(fd)
        try:
            with open(batch, "w", encoding="utf-8") as f:
                for rel, full in chunk:
                    f.write('put "%s" "%s/%s"\n' % (full.replace("\\", "/"), SRC_DIR, rel))
            # 慢链路 / 移动网络下 ssh 会话容易被 reset，单批失败重试三次再放弃
            for attempt in range(1, 4):
                r = run(["sftp", "-b", batch, REMOTE])
                if r.returncode == 0:
                    break
                err = (r.stderr.decode("utf-8", "replace")
                       + r.stdout.decode("utf-8", "replace")).strip()
                print("      ⚠️ 第 %d-%d 个失败（第 %d 次）：%s"
                      % (i + 1, i + len(chunk), attempt, err.splitlines()[:1]), flush=True)
                if attempt == 3:
                    sys.exit("❌ sftp 上传连续失败（第 %d-%d 个）：\n%s"
                             % (i + 1, i + len(chunk), err))
                time.sleep(3)
        finally:
            os.unlink(batch)
        done += len(chunk)
        print("      进度 %d/%d 个文件" % (done, total), flush=True)


def delete(paths):
    payload = ("\0".join(paths) + "\0").encode("utf-8", "surrogateescape")
    cmd = "cd %s && xargs -0 -r rm -f --" % SRC_DIR
    r = run_ssh(["ssh", REMOTE, cmd], stdin_bytes=payload)
    if r.returncode != 0:
        sys.exit("❌ 删除远端多余源码失败：\n" + r.stderr.decode("utf-8", "replace"))
    # 顺手清掉因删除而变空的目录（xargs rm 不会管目录）
    run(["ssh", REMOTE, "cd %s && find . -type d -empty -delete" % SRC_DIR])


def ensure_remote_src():
    """确保远端源码目录存在且当前用户可写。

    /www/wwwroot 属于 root，普通用户建不了子目录。首次部署需要（VPS 上执行一次）：
        sudo mkdir -p /www/wwwroot/milaiai.com/milaiai_blog-src
        sudo chown $USER:www /www/wwwroot/milaiai.com/milaiai_blog-src
    之后 mkdir -p 对已存在目录直接返回 0，不再需要 sudo。
    """
    r = run_ssh(["ssh", REMOTE, "mkdir -p %s && test -w %s" % (SRC_DIR, SRC_DIR)])
    if r.returncode != 0:
        sys.exit(
            "❌ 远端源码目录不可用（不存在或当前用户不可写）：%s\n"
            "   请在服务器执行一次：\n"
            "     sudo mkdir -p %s && sudo chown $USER:www %s" % (SRC_DIR, SRC_DIR, SRC_DIR)
        )


def build_remote():
    # hugo.toml 里的 publishDir/resourceDir 是给 Windows 本地构建写死的盘符路径，
    # 拿到 Linux 上会变成 <SRC_DIR>/C:/Home/Produced/... 这种怪目录。
    # 所以远端编译用 --destination 覆盖 publishDir，用 HUGO_RESOURCEDIR 覆盖 resourceDir，
    # 并把图片缓存放到源码目录之外（否则缓存文件会被当成"远端多余源码"反复删掉重建）。
    cmd = (
        "cd %s && HUGO_RESOURCEDIR=$HOME/.cache/milaiai-blog-res "
        "%s --gc --minify --cleanDestinationDir --baseURL %s --destination %s"
        % (SRC_DIR, HUGO_BIN, SITE_URL, TARGET)
    )
    print(">>> 远端编译：ssh %s  %s --baseURL %s → %s" % (REMOTE, HUGO_BIN, SITE_URL, TARGET))
    r = run_ssh(["ssh", REMOTE, cmd], echo=True)
    if r.returncode != 0:
        sys.exit("❌ 远端编译失败（见上面的 hugo 输出）")

    r = run_ssh(["ssh", REMOTE, "find %s -type f | wc -l" % TARGET])
    if r.returncode == 0:
        print("    远端产物 %s 个文件" % r.stdout.decode("utf-8", "replace").strip())


def main():
    if not (os.path.isfile("hugo.toml")):
        sys.exit("❌ 请在工程根目录执行（找不到 hugo.toml）")

    ensure_remote_src()
    print("    扫描本地源码（content 约 94M，稍等）…")
    local = local_files()
    remote = remote_manifest()

    changed = sorted(p for p, (_, h) in local.items() if remote.get(p) != h)
    removed = sorted(p for p in remote if p not in local)

    print("    本地源码 %d 个，远端 %d 个" % (len(local), len(remote)))
    print("    需要上传 %d 个%s" % (len(changed),
          "，远端多出 %d 个（默认保留，--delete 才删）" % len(removed) if removed else ""))
    for p in changed[:15]:
        print("      ↑ %s" % p)
    if len(changed) > 15:
        print("      ↑ … 其余 %d 个" % (len(changed) - 15))
    for p in removed[:10]:
        print("      ✕ %s" % p)

    if DRY_RUN:
        print("（--dry-run：未上传、未编译）")
        return

    if changed:
        items = [(p, local[p][0]) for p in changed]
        mkdirs(items)
        upload_sftp(items)
        print("    ✅ 已上传 %d 个源码文件" % len(changed))

    if removed and DELETE:
        delete(removed)
        print("    ✅ 已删除远端多余 %d 个" % len(removed))
    elif removed:
        print("    ℹ️ 远端多出 %d 个源码，已保留（要删加 --delete）" % len(removed))

    if NO_BUILD:
        print("（--no-build：未编译）")
        return

    build_remote()
    print("✅ 发布完成：%s" % SITE_URL)


if __name__ == "__main__":
    main()
