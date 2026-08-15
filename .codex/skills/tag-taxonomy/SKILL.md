---
name: tag-taxonomy
description: Canonical 20-tag / 9-category taxonomy for the MILAI AI Hugo blog. Load this skill BEFORE classifying any post's tags or categories, and before auditing the global tag set. Use whenever the user mentions "标签", "tags", "分类", "categories", "tag taxonomy", "tag limit", or asks to add/normalize a post's frontmatter tags. Also trigger when the user asks why a post got a particular tag, or when the global unique tag count is approaching 20.
---

# Tag & Category Taxonomy (MILAI AI Blog)

This is the **canonical reference** for tags and categories on the blog at `/home/tinnove/Work/milaiai_blog/`. Any tag/category decision MUST come from this taxonomy. Do not invent new entries without explicit user approval.

## The 20 Tags (exact strings, exact casing)

| # | Tag | Use for |
|---|-----|---------|
| 1 | `SLAM` | All SLAM topics: ORB-SLAM, VINS, LIO, GMapping, MCL, DBoW, kalibr, ICE-BA, INS, Road-SLAM, SLAM-Chalenge |
| 2 | `ROS` | Anything specifically about ROS |
| 3 | `LLM` | LLMs, Ollama, Open-LLM-VTuber, Prompt Engineering, GPT |
| 4 | `LangChain` | LangChain only |
| 5 | `RAG` | RAG, graph-rag |
| 6 | `Reinforcement Learning` | RL |
| 7 | `Computer Vision` | OpenCV, YOLO, NeRF, 3DGS, Event camera, Lane Detection, VLA, VLN, colmap, anime, DALL-E, CLIP, InsightFace, Contrast Learning |
| 8 | `Deep Learning` | DeepLearning, DeepStream, Caffe, Pytorch |
| 9 | `Hardware` | Android, ARM, NEON, MTK, Nvidia, DSP, Apollo |
| 10 | `GPU` | CUDA, OpenCL, GPU programming |
| 11 | `Robotics` | Robotics, AGV, Ackerman |
| 12 | `Linux` | Linux, Ubuntu |
| 13 | `Tools` | Git, VIM, VirtualBox, Software, Alist, Cloudreve, dict, pcap, kalibr |
| 14 | `Algorithm` | Math, Algorithm, Probabilistic, Eigen, Frenet, EKF, Data Fusion |
| 15 | `Study` | 学习资料, Notes, 高效工作, blog |
| 16 | `Interview` | Interview prep |
| 17 | `Network` | NFS, Network |
| 18 | `Database` | Alist, Cloudreve (storage / cloud drive) |
| 19 | `具身智能` | Embodied AI / LLM-for-Robotics |
| 20 | `多模态` | Multimodal / CLIP / DALL-E |

## The 9 Categories (exact strings, exact casing)

| # | Category | Use for |
|---|----------|---------|
| 1 | `AI` | AI, ML, LLM, LangChain, RAG, etc. |
| 2 | `Algorithm` | Algorithms, math, probabilistic |
| 3 | `Computer Vision` | CV / image processing |
| 4 | `Hardware` | Hardware, embedded |
| 5 | `Network` | Networking |
| 6 | `Robotics` | Robots (SLAM lives separately) |
| 7 | `SLAM` | SLAM topics |
| 8 | `Study` | Learning resources |
| 9 | `Tools` | Dev tools, utilities |

## Why these numbers

- `hugo.toml` has `tagsLimit = 20` — the widget displays at most 20 tags.
- The taxonomy was distilled from the existing 42 unique tags (post-cleanup) to fit that widget.
- Categories don't have a widget cap, but staying under 20 keeps the UI tidy.

## Classification Heuristics

When assigning tags/categories to a post:

1. **Existing tags** — if any existing tag is already in the approved set, keep it.
2. **Folder name** — strong hint. `content/post/SLAM/` → `SLAM`. `content/post/Robotics/` → `Robotics`.
3. **Title** — second hint. Look for technical keywords (`YOLO`, `LangChain`, `ROS`).
4. **Body** — only when (1)–(3) are ambiguous. Don't read more than the first 100 lines.

## Normalization Map (legacy → approved)

When fixing legacy tags, map them as follows:

| Legacy | → Approved |
|--------|-----------|
| `AI`, `Ai`, `ai` | `LLM` (or `Computer Vision` / `Deep Learning` depending on context) |
| `RAG`, `rag` | `RAG` |
| `ARM`, `Arm` | `Hardware` |
| `apollo` | `Hardware` |
| `clip`, `CLIP` | `Computer Vision` |
| `RoboticsAGV` | `Robotics` |
| `RoboticsSLAM` | `Robotics` + `SLAM` |
| `DBoW SLAM` | `SLAM` |
| `NEON ARM` | `Hardware` |
| `ORB_SLAM` | `SLAM` |
| `DALL-E`, `DALL_E` | `Computer Vision` + `多模态` |
| `Nvidia` | `Hardware` + `GPU` |
| `Nerf` | `Computer Vision` |
| `3DGS`, `3dgs` | `Computer Vision` |
| `Ollama` | `LLM` |
| `Apollo` | `Hardware` |
| `Anime` | `Computer Vision` |
| `MTK`, `mtk` | `Hardware` |
| `INS`, `INS` | `SLAM` + `Algorithm` |
| `Eigen` | `Algorithm` |
| `Math` | `Algorithm` |

## Adding New Tags

Do **NOT** extend the taxonomy beyond 20 tags without explicit user approval. If a new post seems to need a 21st tag:

1. Stop and surface the question to the parent agent / user.
2. Suggest the closest existing tag as a fallback.
3. Wait for the user to either approve a new tag or accept the fallback.

## Verifying Compliance

```bash
# Count unique tags across all posts
python3 -c "
import os, re, yaml
from collections import Counter
c = Counter()
for d in os.listdir('content/post'):
    p = f'content/post/{d}/index.md'
    if not os.path.exists(p): continue
    with open(p) as f: content = f.read()
    stripped = content.lstrip()
    if stripped.startswith('+++'):
        end = stripped.find('+++', 3)
        for m in re.finditer(r'tags\s*=\s*\[(.*?)\]', stripped[3:end], re.DOTALL):
            c.update(re.findall(r'\"([^\"]+)\"', m.group(1)))
    elif stripped.startswith('---'):
        end = stripped.find('---', 3)
        try:
            meta = yaml.safe_load(stripped[3:end])
            if meta and 'tags' in meta: c.update(meta['tags'])
        except: pass
print(f'Unique tags: {len(c)}')
for t, n in sorted(c.items(), key=lambda x: (-x[1], x[0])):
    print(f'  {n:3d}  {t}')
"
```

The unique tag count MUST be exactly 20 (or less, only if user has approved removing a tag).
