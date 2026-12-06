#!/usr/bin/env python3
# ============================================================================
# 增量上传 milaiai_blog（本地 -> Oracle_180）
# ============================================================================
# 目标（线上已在跑，路径固定）：
#   Oracle_180  : ssh 别名 oracle180
#   仓库目录     : /www/wwwroot/milaiai.com/milaiai_blog
#   对外站点根   : /www/wwwroot/milaiai.com/milaiai_blog/public   （nginx root）
#   站点         : https://www.milaiai.com/
#
# 做法：本地算 MD5 → 和远端清单比对 → 只传内容有变化的文件（一条 sftp 批量 put）。
#   默认同步两棵树：
#     public/  → 远端 public/   （构建产物，直接影响线上）
#     content/ → 远端 content/  （源文件，保证服务器上重跑构建时内容一致）
#   默认**不删除**远端多余文件：服务器上还有本地没有的历史文章（Vins_Fusion、
#   算法-* 等 9 个文件），一删就下线。确需镜像删除时显式加 --delete。
#
# 用法：
#   python3 scripts/upload.py                 # 构建产物 + 源文件，增量上传
#   python3 scripts/upload.py --dry-run       # 只列要传什么
#   python3 scripts/upload.py --only public   # 只传构建产物
#   python3 scripts/upload.py --delete        # 同时删除远端多余文件（危险）
# 环境变量：REMOTE=oracle180  SITE_PATH=/www/wwwroot/milaiai.com/milaiai_blog
# ============================================================================
import hashlib
import os
import subprocess
import sys
import tempfile

REMOTE = os.environ.get("REMOTE", "oracle180")
SITE = os.environ.get("SITE_PATH", "/www/wwwroot/milaiai.com/milaiai_blog").rstrip("/")

# 构建产物放在 Google Drive 同步盘之外（同步盘里放 public/ 会让 Drive 反复上传
# 变化中的 index.html，报 "Can't upload some files" 并生成 xxx (1).html 冲突副本）
PUBLIC = os.environ.get("PUBLIC_DIR", "C:/Home/Produced/milaiai_blog/public")

# (本地目录, 远端目录)
PAIRS = [
    (PUBLIC, SITE + "/public"),
    ("content", SITE + "/content"),
]

ARGS = sys.argv[1:]
DRY_RUN = "--dry-run" in ARGS
WITH_DELETE = "--delete" in ARGS
ONLY = None
if "--only" in ARGS:
    ONLY = ARGS[ARGS.index("--only") + 1]

MAX_PRINT = 40


def run(args, stdin_bytes=None):
    return subprocess.run(args, input=stdin_bytes, stdout=subprocess.PIPE, stderr=subprocess.PIPE)


def local_manifest(root):
    manifest = {}
    for dirpath, _dirnames, filenames in os.walk(root):
        for name in filenames:
            full = os.path.join(dirpath, name)
            rel = os.path.relpath(full, root).replace(os.sep, "/")
            h = hashlib.md5()
            with open(full, "rb") as f:
                for chunk in iter(lambda: f.read(1 << 20), b""):
                    h.update(chunk)
            manifest[rel] = h.hexdigest()
    return manifest


def remote_manifest(remote_dir):
    probe = run(["ssh", REMOTE, "test -d %s && echo OK" % remote_dir])
    if probe.stdout.decode(errors="replace").strip() != "OK":
        sys.exit("❌ 远端目录不存在：%s:%s" % (REMOTE, remote_dir))

    out = run(["ssh", REMOTE, "cd %s && find . -type f -exec md5sum {} +" % remote_dir]).stdout
    manifest = {}
    for line in out.decode("utf-8", "surrogateescape").splitlines():
        if "  " not in line:
            continue
        digest, path = line.split("  ", 1)
        manifest[path[2:] if path.startswith("./") else path] = digest
    return manifest


def upload_files(local_root, remote_dir, paths):
    dirs = sorted({os.path.dirname(p) for p in paths if os.path.dirname(p)})
    if dirs:
        mk = "mkdir -p " + " ".join("'%s/%s'" % (remote_dir, d) for d in dirs)
        r = run(["ssh", REMOTE, mk])
        if r.returncode != 0:
            sys.exit("❌ 创建远端目录失败：\n" + r.stderr.decode(errors="replace"))

    lines = [
        'put "%s" "%s/%s"' % (os.path.join(local_root, p).replace(os.sep, "/"), remote_dir, p)
        for p in paths
    ]
    with tempfile.NamedTemporaryFile("w", suffix=".sftp", delete=False, encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
        batch = f.name
    try:
        r = run(["sftp", "-b", batch, REMOTE])
        if r.returncode != 0:
            sys.exit("❌ sftp 上传失败：\n" + r.stderr.decode(errors="replace") + r.stdout.decode(errors="replace"))
    finally:
        os.unlink(batch)


def delete_files(remote_dir, paths):
    payload = ("\0".join(paths) + "\0").encode("utf-8", "surrogateescape")
    r = run(["ssh", REMOTE, "cd %s && xargs -0 rm -f --" % remote_dir], stdin_bytes=payload)
    if r.returncode != 0:
        sys.exit("❌ 删除远端文件失败：\n" + r.stderr.decode(errors="replace"))


def main():
    if ONLY:
        pairs = [p for p in PAIRS if p[0] == ONLY or os.path.basename(p[0]) == ONLY]
        if not pairs:
            sys.exit("❌ --only 只支持 %s" % "/".join(p[0] for p in PAIRS))
    else:
        pairs = PAIRS

    if os.path.basename(pairs[0][0]) == "public" and not os.path.isfile(os.path.join(pairs[0][0], "index.html")):
        sys.exit("❌ public/index.html 不存在，先执行 make build")

    total_up = total_del = 0
    for local_root, remote_dir in pairs:
        print("=== %s/  →  %s:%s" % (local_root, REMOTE, remote_dir))
        local = local_manifest(local_root)
        remote = remote_manifest(remote_dir)
        print("    本地 %d 个文件，远端 %d 个文件" % (len(local), len(remote)))

        changed = sorted(p for p, h in local.items() if remote.get(p) != h)
        removed = sorted(p for p in remote if p not in local)

        if not changed and not removed:
            print("    ✅ 无变化")
            continue

        print("    需要上传 %d 个%s" % (len(changed), "，远端多余 %d 个" % len(removed) if removed else ""))
        for p in changed[:MAX_PRINT]:
            print("      ↑ %s" % p)
        if len(changed) > MAX_PRINT:
            print("      ↑ … 其余 %d 个" % (len(changed) - MAX_PRINT))
        if removed and not WITH_DELETE:
            print("      （远端多余文件保留，未删除：%s%s）"
                  % (", ".join(removed[:3]), " …" if len(removed) > 3 else ""))

        if DRY_RUN:
            print("    （--dry-run：未上传）")
            continue

        if changed:
            upload_files(local_root, remote_dir, changed)
            print("    >>> 已上传 %d 个" % len(changed))
        total_up += len(changed)

        if removed and WITH_DELETE:
            delete_files(remote_dir, removed)
            print("    >>> 已删除 %d 个" % len(removed))
            total_del += len(removed)

    if DRY_RUN:
        print("\n（--dry-run 结束，未实际上传）")
    else:
        print("\n✅ 完成：上传 %d 个文件%s" % (total_up, "，删除 %d 个" % total_del if total_del else ""))
        print("   站点：https://www.milaiai.com/  （静态文件，无需 reload nginx）")


if __name__ == "__main__":
    main()
