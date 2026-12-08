#!/usr/bin/env bash
# new-post.sh — Auto-extract tags (≤20 taxonomy) and thumbnail for a Hugo post.
#
# Usage:
#   bash scripts/new-post.sh <slug>
#   bash scripts/new-post.sh content/post/<slug>/index.md
#
# Workflow:
#   1. Locate the post (create via `hugo new` if missing)
#   2. Extract tags from the approved 20-tag taxonomy (weighted by location)
#   3. Pick a category from the approved 9-category set (highest score)
#   4. Pick a thumbnail from first body image / bundle image
#   5. Patch frontmatter (preserves existing approved tags/title/date)
#   6. Verify the Hugo build

set -eu

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

TAGS=(
    "SLAM" "ROS" "LLM" "LangChain" "RAG"
    "Reinforcement Learning" "Computer Vision" "Deep Learning"
    "Hardware" "GPU" "Robotics" "Linux" "Tools"
    "Algorithm" "Study" "Interview" "Network"
    "Database" "具身智能" "多模态"
)
CATEGORIES=(
    "AI" "Algorithm" "Computer Vision" "Hardware"
    "Network" "Robotics" "SLAM" "Study" "Tools"
)

if [ $# -lt 1 ]; then
    echo "用法：make new <slug>" >&2
    echo "      make new ARGS=<slug>" >&2
    echo "      bash scripts/new-post.sh <slug>" >&2
    echo "示例：make new visual-jev     →  content/post/visual-jev/index.md" >&2
    exit 1
fi

INPUT="$1"
# Hugo 0.170 起，`hugo new` 的路径必须落到一个**文件名**（.md）上，
# 传目录（post/foo）会直接报 "failed to resolve ... to an archetype template"，
# 且不会创建任何东西。统一写成 post/<slug>/index.md，正好也是本站的 page bundle 形态。
create_post() {
    local slug="$1"
    local target="$2"
    echo "[new-post] Creating $target via archetype"
    if ! out="$(hugo new --kind post "post/${slug%/}/index.md" 2>&1)"; then
        printf '%s\n' "$out" | grep -v '^WARN' >&2 || true
        echo "[new-post] ERROR: hugo new 失败（见上）" >&2
        exit 1
    fi
    printf '%s\n' "$out" | grep -v '^WARN' || true
}

case "$INPUT" in
    */index.md) POST_PATH="$INPUT" ;;
    content/post/*)
        mkdir -p "$INPUT"
        POST_PATH="${INPUT%/}/index.md"
        if [ ! -f "$POST_PATH" ]; then
            SLUG_PART="$(echo "$INPUT" | sed 's|^content/post/||; s|/+$||')"
            create_post "$SLUG_PART" "$POST_PATH"
        fi
        ;;
    *)
        SLUG_PART="$INPUT"
        POST_PATH="content/post/$SLUG_PART/index.md"
        if [ ! -f "$POST_PATH" ]; then
            create_post "$SLUG_PART" "$POST_PATH"
        fi
        ;;
esac

[ -f "$POST_PATH" ] || { echo "[new-post] ERROR: $POST_PATH missing" >&2; exit 1; }

SLUG="$(echo "$POST_PATH" | sed 's|^content/post/||; s|/index.md$||')"
LOWERCASED_SLUG="$(echo "$SLUG" | tr '[:upper:]' '[:lower:]')"
echo "[new-post] Working on: $POST_PATH  (slug=$SLUG)"

FIRST_LINE="$(grep -m1 -v '^[[:space:]]*$' "$POST_PATH" | tr -d '\r' | tr -d '[:space:]')"
case "$FIRST_LINE" in
    +++) FMT="toml" ;;
    ---) FMT="yaml" ;;
    *)   echo "[new-post] ERROR: no frontmatter detected" >&2; exit 1 ;;
esac
echo "[new-post] Frontmatter format: $FMT"

extract_meta() { awk 'BEGIN{c=0} /^(\+\+\+|---)\s*$/{c++; next} c==1{print}' "$POST_PATH"; }
extract_body() { awk 'BEGIN{c=0} /^(\+\+\+|---)\s*$/{c++; next} c>=2{print}' "$POST_PATH"; }
META_TEXT="$(extract_meta)"
BODY="$(extract_body)"
BODY_NO_CODE="$(echo "$BODY" | python3 -c '
import sys, re
text = sys.stdin.read()
text = re.sub(r"```[\s\S]*?```", " ", text)
text = re.sub(r"`[^`]*`", " ", text)
print(text)
')"
BODY_HEAD="$(echo "$BODY_NO_CODE" | head -10)"
EXISTING_TITLE="$(echo "$META_TEXT" | grep -E '^title\s*=' | head -1 | sed -E 's/^title\s*=\s*//; s/^["\047]//; s/["\047]$//' || true)"

# ---------- Tag extraction (weighted) ----------
MATCHED_TAGS="$(SLUG="$SLUG" TITLE="$EXISTING_TITLE" \
    TAGS_INPUT="$(printf '%s\n' "${TAGS[@]}")" \
    BODY_HEAD="$BODY_HEAD" BODY="$BODY_NO_CODE" \
    python3 <<'PYEOF'
import os, re
tags = [t for t in os.environ["TAGS_INPUT"].splitlines() if t.strip()]
slug = os.environ["SLUG"].lower()
title = os.environ.get("TITLE", "")
body_head = os.environ["BODY_HEAD"]
body = os.environ["BODY"]

scored = []
for tag in tags:
    tag_clean = tag.strip()
    if not tag_clean: continue
    is_ascii = bool(re.match(r"^[A-Za-z0-9 ]+$", tag_clean))

    def find_all(haystack):
        if is_ascii:
            pat = r"(?<![A-Za-z0-9])" + re.escape(tag_clean) + r"(?![A-Za-z0-9])"
            return len(re.findall(pat, haystack, re.IGNORECASE))
        else:
            return haystack.count(tag_clean)

    score = 0
    if is_ascii:
        slug_pat = r"(?<![A-Za-z0-9])" + re.escape(tag_clean) + r"(?![A-Za-z0-9])"
        if re.search(slug_pat, slug, re.IGNORECASE): score += 3
    else:
        if tag_clean in slug: score += 3
    score += 3 * find_all(title)
    score += 2 * find_all(body_head)
    score += 1 * find_all(body)

    if score >= 2:
        scored.append((score, tag_clean))

scored.sort(key=lambda x: -x[0])
print("\n".join(f"{s}\t{t}" for s, t in scored[:5]))
PYEOF
)"

if [ -n "$MATCHED_TAGS" ]; then
    MATCHED_TAGS="$(echo "$MATCHED_TAGS" | cut -f2 | tr '\n' '|' | sed 's/|$//')"
    echo "[new-post] Tags detected: ${MATCHED_TAGS//|/ }"
else
    echo "[new-post] No tags detected"
fi

# ---------- Category extraction ----------
CATEGORY="$(CATS_INPUT="$(printf '%s\n' "${CATEGORIES[@]}")" \
    BODY="$BODY_NO_CODE" BODY_HEAD="$BODY_HEAD" \
    SLUG="$SLUG" TITLE="$EXISTING_TITLE" \
    python3 <<'PYEOF'
import os, re
cats = [c for c in os.environ["CATS_INPUT"].splitlines() if c.strip()]
slug = os.environ["SLUG"].lower()
title = os.environ.get("TITLE", "")
body_head = os.environ["BODY_HEAD"]
body = os.environ["BODY"]

best_cat, best_score = "", 0
for cat in cats:
    cat_clean = cat.strip()
    if not cat_clean: continue
    is_ascii = bool(re.match(r"^[A-Za-z0-9 ]+$", cat_clean))

    def find_all(haystack):
        if is_ascii:
            pat = r"(?<![A-Za-z0-9])" + re.escape(cat_clean) + r"(?![A-Za-z0-9])"
            return len(re.findall(pat, haystack, re.IGNORECASE))
        else:
            return haystack.count(cat_clean)

    score = 0
    if is_ascii:
        slug_pat = r"(?<![A-Za-z0-9])" + re.escape(cat_clean) + r"(?![A-Za-z0-9])"
        if re.search(slug_pat, slug, re.IGNORECASE): score += 5
    else:
        if cat_clean in slug: score += 5
    score += 3 * find_all(title)
    score += 2 * find_all(body_head)
    score += 1 * find_all(body)
    if score > best_score:
        best_score = score
        best_cat = cat_clean

print(best_cat)
PYEOF
)"

if [ -n "$CATEGORY" ]; then
    echo "[new-post] Category detected: $CATEGORY"
else
    echo "[new-post] No category detected"
fi

# ---------- Thumbnail extraction ----------
THUMB=""
THUMB="$(echo "$BODY" | grep -oE '!\[[^]]*\]\((\.{0,2}/?[^)]+\.(png|jpg|jpeg|gif|webp|svg|avif))\)' | head -1 \
    | sed -E 's/^[^()]+\(([^)]+)\)$/\1/' || true)"
[ -z "$THUMB" ] && THUMB="$(echo "$BODY" | grep -oE '!\[[^]]*\]\(https?://[^)]+\)' | head -1 \
    | sed -E 's/^[^()]+\(([^)]+)\)$/\1/' || true)"
[ -z "$THUMB" ] && THUMB="$(echo "$BODY" | grep -oE '<img[^>]*src=["\047][^"\047]+["\047]' | head -1 \
    | sed -E 's/.*src=["\047]([^"\047]+)["\047].*/\1/' || true)"
if [ -z "$THUMB" ]; then
    BUNDLE_DIR="$(dirname "$POST_PATH")/index"
    if [ -d "$BUNDLE_DIR" ]; then
        FIRST_BUNDLE="$(find "$BUNDLE_DIR" -maxdepth 1 -type f \
            \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" \
            -o -iname "*.gif" -o -iname "*.webp" -o -iname "*.svg" \
            -o -iname "*.avif" \) | sort | head -1)"
        if [ -n "$FIRST_BUNDLE" ]; then
            THUMB="/post/${LOWERCASED_SLUG}/index/$(basename "$FIRST_BUNDLE")"
        fi
    fi
fi

if [ -n "$THUMB" ] && [[ "$THUMB" != http* ]] && [[ "$THUMB" != /* ]]; then
    if [ -f "$(dirname "$POST_PATH")/$THUMB" ]; then
        THUMB="/post/${LOWERCASED_SLUG}/${THUMB#./}"
    else
        THUMB=""
    fi
fi

if [ -n "$THUMB" ]; then
    echo "[new-post] Thumbnail detected: $THUMB"
else
    echo "[new-post] No thumbnail detected"
fi

# ---------- Patch frontmatter (TOML only) ----------
if [ "$FMT" != "toml" ]; then
    echo "[new-post] YAML detected; auto-patch skipped."
    echo "  tags: ${MATCHED_TAGS//|/ }"
    echo "  categories: $CATEGORY"
    echo "  image: $THUMB"
    exit 0
fi

MATCHED_TAGS="$MATCHED_TAGS" CATEGORY="$CATEGORY" THUMB="$THUMB" \
POST_PATH="$POST_PATH" python3 <<'PYEOF'
import os
import re

post_path = os.environ["POST_PATH"]
raw_tags = os.environ["MATCHED_TAGS"]
tags = [t for t in raw_tags.split("|") if t.strip()] if raw_tags.strip() else []
category = os.environ["CATEGORY"].strip()
thumb = os.environ["THUMB"].strip()

with open(post_path, 'r', encoding='utf-8') as f:
    content = f.read()

m = re.match(r'^(\s*)(\+{3})\n(.*?)\n(\+{3})(.*)$', content, re.DOTALL)
if not m:
    raise SystemExit("ERROR: no TOML frontmatter found")
leading_ws, delim_open, meta, delim_close, body = m.groups()

# Preserve existing approved tags (inline OR multi-line)
inline_tags_raw = re.findall(r'^tags\s*=\s*\[([^\]]*)\]', meta, re.MULTILINE)
existing_tags = []
for raw in inline_tags_raw:
    existing_tags.extend(re.findall(r'"([^"]+)"', raw))
approved = {"SLAM","ROS","LLM","LangChain","RAG","Reinforcement Learning","Computer Vision",
            "Deep Learning","Hardware","GPU","Robotics","Linux","Tools","Algorithm",
            "Study","Interview","Network","Database","具身智能","多模态"}
preserved = [t for t in existing_tags if t in approved]
merged = list(dict.fromkeys(preserved + tags))
tags = merged[:5]

# Preserve existing approved category
inline_cats_raw = re.findall(r'^categories\s*=\s*\[([^\]]*)\]', meta, re.MULTILINE)
existing_cats = []
for raw in inline_cats_raw:
    existing_cats.extend(re.findall(r'"([^"]+)"', raw))
approved_cats = {"AI","Algorithm","Computer Vision","Hardware","Network","Robotics","SLAM","Study","Tools"}
if any(c in approved_cats for c in existing_cats):
    category = next((c for c in existing_cats if c in approved_cats), category)
elif not category and existing_cats:
    category = existing_cats[0]

# Preserve existing non-default thumbnail
m_img = re.search(r'^image\s*=\s*"([^"]+)"', meta, re.MULTILINE)
if m_img:
    existing_img = m_img.group(1)
    if existing_img and existing_img != "/img/cover.jpg":
        thumb = ""

def replace_block(meta, key, values):
    pattern = re.compile(
        rf'^{re.escape(key)}\s*=\s*(?:\[(?:\s*\n[^\]]*?)?\])',
        re.MULTILINE
    )
    if values:
        items = ',\n    '.join(f'"{v}"' for v in values)
        new_block = f'{key} = [\n    {items},\n]'
    else:
        new_block = f'{key} = []'
    if pattern.search(meta):
        return pattern.sub(new_block, meta)
    return new_block + '\n' + meta

def replace_field(meta, key, value):
    pattern = re.compile(rf'^{re.escape(key)}\s*=.*$', re.MULTILINE)
    if value:
        new_field = f'{key} = "{value}"'
    else:
        new_field = f'{key} = ""'
    if pattern.search(meta):
        return pattern.sub(new_field, meta)
    return new_field + '\n' + meta

meta = replace_block(meta, 'tags', tags)
meta = replace_block(meta, 'categories', [category] if category else [])

if thumb:
    meta = replace_field(meta, 'image', thumb)

new_content = f'{leading_ws}{delim_open}\n{meta}\n{delim_close}{body}'
with open(post_path, 'w', encoding='utf-8') as f:
    f.write(new_content)
print(f'[python] patched {post_path}')
PYEOF

echo "[new-post] Verifying build..."
if hugo --gc -t Blonde >/tmp/hugo-build.log 2>&1; then
    echo "[new-post] OK — Hugo build succeeded."
else
    echo "[new-post] Hugo build FAILED. Tail of log:" >&2
    tail -20 /tmp/hugo-build.log >&2
    exit 1
fi

echo "[new-post] Done: $POST_PATH"
