#!/usr/bin/env python3
"""
# localize-images.py — 把 content/ 里引用的境外图片下载到 static/img/ext/，
#                      并把引用改写为站内根相对路径。
#
# 背景（2026-11 milaiai.com 首屏极慢排查）：
#   首屏 8 张图全部来自境外 CDN（jsDelivr / GitHub raw / microsoft.github.io /
#   zhimg / framerusercontent），每个都是一次独立跨境握手，首屏被拖到 30s。
#   收回站内后所有图片与文档同源同连接，只剩一次握手。
#
# 同时输出 data/imgdims.yaml（真实像素宽高），供 render-image.html 生成
# width/height 属性，消除布局抖动（CLS）。
#
# 用法：
#   python scripts/localize-images.py            # 下载 + 改写 + 生成尺寸表
#   python scripts/localize-images.py --dry-run  # 只列清单，不下载不改写
#   python scripts/localize-images.py --retry-failed  # 重试上次失败的 URL
#
# 依赖：仅标准库（图片宽高靠解析文件头，不依赖 Pillow）。
"""
import argparse
import hashlib
import json
import os
import re
import struct
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
CONTENT = REPO / "content"
IMG_DIR = REPO / "static" / "img" / "ext"
DIMS_OUT = REPO / "data" / "imgdims.yaml"
MANIFEST = REPO / "static" / "img" / "ext" / "_manifest.json"

UA = ("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
      "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36")

# --- 匹配三种引用形式 -------------------------------------------------------
# 1) markdown 图片：  ![alt](url "title")
MD_IMG = re.compile(r'(!\[[^\]]*\]\(\s*)(<?)(https?://[^\s)"<>]+)(>?)(\s*(?:"[^"]*")?\s*\))')
# 2) raw HTML：     <img ... src="url" ...>
HTML_IMG = re.compile(r'(<img\b[^>]*?\bsrc\s*=\s*")([^"]+)(")', re.IGNORECASE)
# 3) frontmatter：  image = "url"  /  image: "url"
FM_IMG = re.compile(r'^(\s*image\s*[:=]\s*")([^"]+)(")', re.IGNORECASE | re.MULTILINE)

SKIP_HOSTS = {
    "www.googletagmanager.com", "googletagmanager.com", "google-analytics.com",
    "mc.yandex.ru", "www.youtube.com", "youtube.com",
}


def is_image_url(url: str) -> bool:
    if not url.startswith(("http://", "https://")):
        return False
    host = urllib.parse.urlsplit(url).netloc.lower()
    if host in SKIP_HOSTS:
        return False
    # 明显的非图片（页面/接口/文档）
    path = urllib.parse.urlsplit(url).path.lower()
    if path.endswith((".pdf", ".mp4", ".webm", ".zip")):
        return False
    return True


def sanitize(base: str) -> str:
    base = re.sub(r'[^A-Za-z0-9._-]+', '-', base).strip('-')
    return base[:80] or "img"


def ext_from_url(url: str, ctype: str) -> str:
    path = urllib.parse.urlsplit(url).path
    ext = os.path.splitext(path)[1].lower().split('?')[0]
    if ext in (".jpg", ".jpeg", ".png", ".gif", ".webp", ".svg", ".avif", ".bmp"):
        return ".jpg" if ext == ".jpeg" else ext
    if ctype:
        m = {"image/jpeg": ".jpg", "image/png": ".png", "image/gif": ".gif",
             "image/webp": ".webp", "image/svg+xml": ".svg", "image/avif": ".avif"}
        if ctype.split(";")[0].strip().lower() in m:
            return m[ctype.split(";")[0].strip().lower()]
    return ".bin"


def download(url: str, dest: Path, timeout: int = 30, retries: int = 3):
    """下载到 dest；返回 (ok, bytes, content_type)。"""
    last = ""
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, headers={
                "User-Agent": UA,
                "Accept": "image/avif,image/webp,image/apng,image/*,*/*;q=0.8",
                "Accept-Language": "en-US,en;q=0.9",
            })
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                ctype = resp.headers.get("Content-Type", "")
                data = resp.read()
            if not data:
                last = "empty body"
                continue
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
            return True, len(data), ctype
        except urllib.error.HTTPError as e:
            last = f"HTTP {e.code}"
            if e.code in (404, 403, 401, 410):
                break
        except Exception as e:  # noqa: BLE001
            last = f"{type(e).__name__}: {e}"
        time.sleep(1.5 * (attempt + 1))
    return False, 0, last


# --- 纯 Python 图片宽高解析（不依赖 Pillow） --------------------------------
def image_size(path: Path):
    """返回 (width, height) 或 None。"""
    try:
        data = path.read_bytes()
    except OSError:
        return None
    if not data:
        return None

    # PNG
    if data[:8] == b"\x89PNG\r\n\x1a\n" and len(data) >= 24:
        w, h = struct.unpack(">II", data[16:24])
        return int(w), int(h)

    # GIF
    if data[:6] in (b"GIF87a", b"GIF89a") and len(data) >= 10:
        w, h = struct.unpack("<HH", data[6:10])
        return int(w), int(h)

    # WEBP
    if data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        chunk = data[12:16]
        if chunk == b"VP8 " and len(data) >= 30:
            w, h = struct.unpack("<HH", data[26:30])
            return int(w & 0x3FFF), int(h & 0x3FFF)
        if chunk == b"VP8L" and len(data) >= 25:
            b = data[21:25]
            bits = int.from_bytes(b, "little")
            return (bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1
        if chunk == b"VP8X" and len(data) >= 30:
            w = int.from_bytes(data[24:27], "little") + 1
            h = int.from_bytes(data[27:30], "little") + 1
            return w, h

    # BMP
    if data[:2] == b"BM" and len(data) >= 26:
        w, h = struct.unpack("<ii", data[18:26])
        return int(w), abs(int(h))

    # SVG：优先 width/height，其次 viewBox
    if data[:5] == b"<?xml" or b"<svg" in data[:512]:
        head = data[:4096].decode("utf-8", "ignore")
        m = re.search(r'<svg[^>]*\bwidth\s*=\s*"([\d.]+)', head)
        mh = re.search(r'<svg[^>]*\bheight\s*=\s*"([\d.]+)', head)
        if m and mh:
            return int(float(m.group(1))), int(float(mh.group(1)))
        mb = re.search(r'\bviewBox\s*=\s*"([-\d.]+)\s+([-\d.]+)\s+([\d.]+)\s+([\d.]+)"', head)
        if mb:
            return int(float(mb.group(3))), int(float(mb.group(4)))

    # JPEG：逐段扫描 SOFn
    if data[:2] == b"\xff\xd8":
        i = 2
        n = len(data)
        while i + 9 < n:
            if data[i] != 0xFF:
                i += 1
                continue
            marker = data[i + 1]
            if marker in (0xD8, 0xD9) or 0xD0 <= marker <= 0xD7:
                i += 2
                continue
            if i + 4 > n:
                break
            seglen = struct.unpack(">H", data[i + 2:i + 4])[0]
            if marker in (0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7,
                          0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF):
                if i + 9 < n:
                    h, w = struct.unpack(">HH", data[i + 5:i + 9])
                    return int(w), int(h)
            i += 2 + seglen
    return None


def collect_urls():
    """扫描 content/ 下所有 md，返回 {url: [文件路径...]}"""
    found = {}
    for md in sorted(CONTENT.rglob("*.md")):
        text = md.read_text(encoding="utf-8", errors="ignore")
        # 去掉代码块，避免误伤代码示例里的链接
        stripped = re.sub(r"```.*?```", "", text, flags=re.DOTALL)
        for rx in (MD_IMG, HTML_IMG, FM_IMG):
            for m in rx.finditer(stripped):
                url = m.group(3) if rx is MD_IMG else (m.group(2) if rx is HTML_IMG else m.group(2))
                if is_image_url(url):
                    found.setdefault(url, []).append(str(md.relative_to(REPO)))
    return found


def mask_code_fences(text: str):
    """返回 (代码块替换为等长空白的文本, 原始文本)。改写时只动非代码块部分。"""
    spans = []

    def repl(m):
        spans.append(m.span())
        return "\n" + "\n" * (m.group(0).count("\n")) + " " * (len(m.group(0)) - m.group(0).count("\n") - 1) + "\n"

    masked = re.sub(r"```.*?```", repl, text, flags=re.DOTALL)
    return masked, text


def rewrite_file(md: Path, mapping: dict):
    """把文件里的境外 URL 换成站内路径。mapping: {原URL: 新路径}"""
    raw = md.read_text(encoding="utf-8", errors="ignore")
    masked, _ = mask_code_fences(raw)

    def sub_md(m):
        url = m.group(3)
        if url in mapping:
            return f"{m.group(1)}{m.group(2)}{mapping[url]}{m.group(4)}{m.group(5)}"
        return m.group(0)

    def sub_html(m):
        url = m.group(2)
        if url in mapping:
            return f"{m.group(1)}{mapping[url]}{m.group(3)}"
        return m.group(0)

    def sub_fm(m):
        url = m.group(2)
        if url in mapping:
            return f"{m.group(1)}{mapping[url]}{m.group(3)}"
        return m.group(0)

    masked = MD_IMG.sub(sub_md, masked)
    masked = HTML_IMG.sub(sub_html, masked)
    masked = FM_IMG.sub(sub_fm, masked)

    if masked != raw:
        md.write_text(masked, encoding="utf-8")
        return True
    return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--timeout", type=int, default=30)
    ap.add_argument("--retry-failed", action="store_true")
    args = ap.parse_args()

    IMG_DIR.mkdir(parents=True, exist_ok=True)

    urls = collect_urls()
    print(f"[img] 在 content/ 中发现 {len(urls)} 个境外图片 URL")

    manifest = {}
    if MANIFEST.exists() and args.retry_failed:
        manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))

    # 已下载过的直接复用
    done = {u: v for u, v in manifest.items() if v.get("ok")}
    todo = [u for u in urls if u not in done]

    # 文件名分配（同名不同源时加哈希后缀）
    def target_name(url: str, taken: dict) -> str:
        path = urllib.parse.urlsplit(url).path
        base = sanitize(os.path.basename(path) or "img")
        if not os.path.splitext(base)[1]:
            base += ".bin"
        if taken.get(base) and taken[base] != url:
            stem, ext = os.path.splitext(base)
            h = hashlib.md5(url.encode()).hexdigest()[:6]
            base = f"{stem}-{h}{ext}"
        return base

    taken = {}
    for u, v in manifest.items():
        if v.get("ok"):
            taken[os.path.basename(v["path"])] = u

    mapping = {}
    fails = []
    if args.dry_run:
        print(f"[img] dry-run：待处理 {len(todo)}，可复用 {len(done)}")
        for u in todo:
            print(f"     {u}")
        return
    for i, url in enumerate(todo, 1):
        name = target_name(url, taken)
        dest = IMG_DIR / name
        ext = ext_from_url(url, "")
        # 已有同名文件且非空 → 复用（中断后重跑不必重下）
        cached = None
        if dest.exists() and dest.stat().st_size > 0:
            cached = dest
        if cached is None:
            tmp = IMG_DIR / ("." + name + ".part")
            ok, size, info = download(url, tmp, timeout=args.timeout)
            if not ok:
                tmp.unlink(missing_ok=True)
                fails.append((url, info))
                print(f"[img] {i}/{len(todo)} ✗ {url}  ({info})", flush=True)
                continue
            real_ext = ext_from_url(url, info if info.startswith("image") else "")
            if real_ext == ".bin":
                real_ext = ext if ext != ".bin" else ".bin"
            final = IMG_DIR / (os.path.splitext(name)[0] + real_ext)
            tmp.replace(final)
            size = final.stat().st_size
        else:
            final = cached
            size = final.stat().st_size
        taken[final.name] = url
        local = "/img/ext/" + final.name
        mapping[url] = local
        manifest[url] = {"ok": True, "path": str(final.relative_to(REPO)).replace("\\", "/"),
                         "bytes": size, "local": local}
        print(f"[img] {i}/{len(todo)} ✓ {size/1024:8.1f} KB  {local}   <- {url[:88]}", flush=True)

    # 复用历史成功的映射
    for u, v in done.items():
        mapping.setdefault(u, v["local"])

    if args.dry_run:
        print(f"[img] dry-run：待处理 {len(todo)}，可复用 {len(done)}")
        return

    # 改写 md
    changed = 0
    for md in sorted(CONTENT.rglob("*.md")):
        if rewrite_file(md, mapping):
            changed += 1
            print(f"[img] 改写 {md.relative_to(REPO)}")
    print(f"[img] 共改写 {changed} 个文件")

    # 尺寸表
    dims = {}
    for u, v in manifest.items():
        if not v.get("ok"):
            continue
        p = REPO / v["path"]
        size = image_size(p)
        if size:
            dims[v["local"]] = {"w": size[0], "h": size[1]}
    DIMS_OUT.parent.mkdir(parents=True, exist_ok=True)
    lines = ["# 由 scripts/localize-images.py 自动生成 —— 站内图片的真实像素尺寸",
             "# 供 layouts/_default/_markup/render-image.html 输出 width/height 属性",
             ""]
    for k in sorted(dims):
        lines.append(f'"{k}":')
        lines.append(f"  w: {dims[k]['w']}")
        lines.append(f"  h: {dims[k]['h']}")
    DIMS_OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"[img] 尺寸表 → {DIMS_OUT.relative_to(REPO)}（{len(dims)} 条）")

    # manifest
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[img] 清单 → {MANIFEST.relative_to(REPO)}")

    if fails:
        print(f"\n[img] 失败 {len(fails)} 个：")
        for u, why in fails:
            print(f"     {u}\n        {why}")
    total = sum(v.get("bytes", 0) for v in manifest.values() if v.get("ok"))
    print(f"[img] 完成：本地化 {len([v for v in manifest.values() if v.get('ok')])} 个，合计 {total/1024/1024:.1f} MB")


if __name__ == "__main__":
    main()
