---
name: hugo-blog-conventions
description: Project conventions for the MILAI AI Hugo blog at /home/tinnove/Work/milaiai_blog/. Load this skill BEFORE creating a new post, editing frontmatter, adding images, or running any Hugo build. Use whenever the user mentions "博客", "blog", "Hugo", "新文章", "frontmatter", "markdown", or asks to add/modify anything under content/post/. Also trigger when the user runs hugo commands or asks about the build.
---

# Hugo Blog Conventions (MILAI AI)

The project at `/home/tinnove/Work/milaiai_blog/` is a Hugo blog using the **Blonde** theme. This skill captures the conventions and tooling you must follow when working with it.

## Quick Facts

- **Site URL**: `http://www.milaiai.com` (see `hugo.toml`)
- **Theme**: `Blonde` (extended version required, v0.147.9+)
- **Content root**: `content/post/<slug>/index.md`
- **Static assets**: `static/img/`, `static/css/`, `static/favicon/`
- **Layouts override**: `layouts/` (overrides theme defaults)
- **Output**: `public/`
- **Tag widget cap**: 20 (set in `hugo.toml`)
- **Default language**: English, with CJK content supported (`hasCJKLanguage = true`)

## Required Tools

```sh
# Hugo extended (must be the extended version for SCSS/SASS)
hugo version  # should say +extended

# Node.js (for theme assets)
node --version

# Build the site
hugo --gc -t Blonde

# Live preview
hugo server --bind=0.0.0.0 --baseURL=http://www.milaiai.com --port=1313
```

## Post Layout

Every blog post lives at:

```
content/post/<slug>/index.md
```

`<slug>` is the folder name. Hugo lowercases folder names and preserves underscores:
- `Ackerman_Turning_Geomery` → `/post/ackerman_turning_geomery/`
- `Open-LLM-VTuber` → `/post/open-llm-vtuber/`

If a post has images, put them in a page bundle:

```
content/post/<slug>/
├── index.md
└── index/         (page bundle)
    ├── 2026-03-04-image.png
    └── 2026-03-04-diagram.jpg
```

Image references in markdown use the bundle-relative path:

```markdown
![](index/2026-03-04-image.png)
```

## Frontmatter

The blog accepts **both TOML and YAML** frontmatter. Existing posts mix both. When creating new posts, pick TOML for consistency with the majority.

### TOML (preferred for new posts)

```toml
+++
author = "milaiai"
title = "Post Title"
date = "2026-08-15"
description = "Short summary"
image = "/post/<slug>/index/<image>.png"
tags = [
    "Tag1",
    "Tag2",
]
categories = [
    "Category",
]
draft = true
+++
```

### YAML (legacy, also supported)

```yaml
---
author:"milaiai"
title: "Post Title"
date: 2026-08-15
description: "Short summary"
image: "/post/<slug>/index/<image>.png"
tags: ["Tag1", "Tag2"]
categories: ["Category"]
draft: true
---
```

### Required Fields

- `title` — required
- `date` — required (YYYY-MM-DD or full ISO timestamp)

### Recommended Fields

- `description` — used in summary widgets
- `image` — thumbnail URL (see `thumbnail-handling` skill)
- `tags`, `categories` — see `tag-taxonomy` skill
- `archives` — `["YYYY/MM"]` for date-based archives

### Field Order Convention

Recommended order (Hugo doesn't enforce this, but it's readable):

1. `author`
2. `title`
3. `date`
4. `description`
5. `image`
6. `tags`
7. `categories`
8. `archives` (legacy, optional)
9. `draft`

## Image Conventions

### Thumbnail (`image` field)

- **Local in static**: `/img/<filename>` (served from `static/img/`)
- **Local in page bundle**: `/post/<lowercased-slug>/index/<filename>`
- **External URL**: full URL (e.g. `https://...`)

Always prefer the first image referenced in the body, or the first image in the page-bundle subfolder. Never use the `/img/cover.jpg` default if the post has any content image.

### Body images

- For local images, use bundle-relative paths: `![](index/image.png)`.
- Hugo resolves these to public URLs automatically.
- For external images, use full URLs.

## Taxonomy

The blog enforces a **20-tag, ≤20-category** taxonomy. See the `tag-taxonomy` skill for the canonical list. Never invent new tags without user approval.

## Hidden Gems

- **Hexagon post typo**: `content/post/Hexagon/` has `incex.md` (typo) instead of `index.md`. Hugo doesn't pick it up. Fix only if the user asks.
- **Folders without `index.md`**: `content/post/Docker/` and `content/post/assets/` are not posts — leave them alone.
- **`/img/cover.jpg` fallback**: only use this when a post genuinely has no content images.

## Common Commands

```sh
# Build (production)
hugo --gc -t Blonde

# Live preview with disk rendering
hugo server --renderToDisk -t Blonde

# Build with verbose output
hugo --gc -v -t Blonde

# Check a single page renders
hugo --gc -t Blonde --templateMetrics
```

## Before Making Changes

1. **Read first** — always read the post's current frontmatter before editing.
2. **Preserve casing** for `tags` and `categories` (see `tag-taxonomy`).
3. **Run `hugo --gc -t Blonde`** after any non-trivial change to verify the build.
4. **Don't touch `themes/`** — it's a git submodule. Theme overrides go in `layouts/`.
5. **Don't commit unless asked** — the user controls git operations.
