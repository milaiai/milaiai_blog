---
name: thumbnail-handling
description: How thumbnails work in the MILAI AI Hugo blog and how to fix posts that don't have them. Load this skill BEFORE editing the `image` field of any post, when the user asks about thumbnails/cover images, or when adding a new post. Use whenever the user mentions "thumbnail", "缩略图", "封面", "cover image", "cover.jpg", "blog image", or asks why a post shows a generic image.
---

# Thumbnail Handling (MILAI AI Blog)

This skill explains how the blog picks a thumbnail for each post and how to set one correctly.

## How the Theme Picks a Thumbnail

The `Blonde` theme renders post summaries from `layouts/_default/summary.html`:

```html
{{ if .Site.Params.post.thumbnail }}
  {{ if .Params.image }}
    <img ... src="{{ .Params.image | relURL }}" />
  {{ else }}
    {{ if .Site.Params.post.noimage }}
      <img ... src='{{ "/img/cover.jpg" | relURL }}' />
    {{ end }}
  {{ end }}
{{ end }}
```

In plain words:

1. If `params.post.thumbnail = true` (default in `hugo.toml`) and the post has an `image` field, use that URL.
2. Otherwise, fall back to `/img/cover.jpg` (a single generic placeholder in `static/img/`).

`params.post.noimage = true` controls whether step 2 happens at all.

## What "Without a Thumbnail" Means

A post is considered "without a real thumbnail" if either condition holds:

1. The `image` field is missing entirely from frontmatter.
2. The `image` field is set to `/img/cover.jpg`.

Both cases result in the same generic placeholder on the post listing pages.

## Picking a Real Thumbnail

When a post lacks a real thumbnail, pick one in this priority order:

### Priority 1 — First image referenced in the body

```markdown
![](relative-path.png)
```

For images that live in the post's page-bundle subfolder (`content/post/<slug>/index/<file>`), the public URL is:

```
/post/<lowercased-slug>/index/<file>
```

Example:
- Source: `content/post/SLAM-Chalenge/index.md` references `image-20240719152425490.png` (in same folder)
- Thumbnail value: `/post/slam-chalenge/image-20240719152425490.png`

Note: Hugo lowercases folder names (`SLAM-Chalenge` → `slam-chalenge`) but preserves underscores. Hyphens in the folder name are kept.

### Priority 2 — First image in the page-bundle subfolder

If the post has no body image references but has an `index/` subfolder with images:

```
content/post/<slug>/
├── index.md
└── index/
    ├── 2026-03-04-image.png   ← use this
    └── 2026-03-04-diagram.jpg
```

Thumbnail URL: `/post/<lowercased-slug>/index/2026-03-04-image.png`

### Priority 3 — External image referenced first in body

Some posts reference remote images (e.g. B站 `hdslb.com`). Use the full URL as-is:

```toml
image = "https://i0.hdslb.com/bfs/article/b730151c71f8adcb68b638bfd5f5f37e9878f798.png@1256w_952h_!web-article-pic.avif"
```

### Priority 4 — No image available

If the post has no body images AND no bundle images AND no external references, leave it alone. The theme's `/img/cover.jpg` fallback is acceptable here.

## Setting the Thumbnail

For TOML frontmatter:

```toml
image = "/post/<slug>/index/<filename>"
```

For YAML frontmatter:

```yaml
image: "/post/<slug>/index/<filename>"
```

If the post has no frontmatter at all (e.g. `Ackerman_Turning_Geomery` originally had only image references), prepend a complete block including `image`:

```toml
+++
author = "milaiai"
title = "Ackerman Turning Geometry"
date = "2026-03-04"
description = "Ackerman Turning Geometry"
image = "/post/ackerman_turning_geomery/index/2026-03-04-18-46-44-image.png"
tags = ["Robotics"]
categories = ["Robotics"]
draft = true
+++
```

## Don'ts

- ❌ Don't pick `/img/cover.jpg` as a "thumbnail" — it's the fallback, not a real thumbnail.
- ❌ Don't pick the last image in the post. The first one is almost always the most topical.
- ❌ Don't modify or move existing image files. Just reference them.
- ❌ Don't set `image` to a local path that doesn't exist after Hugo's URL transform. Always use the public URL form.
- ❌ Don't change `slug`, `aliases`, or `archives` while editing the thumbnail.

## Verifying

After editing, build the site to confirm:

```sh
hugo --gc -t Blonde
```

Then check the rendered HTML for one of the changed posts:

```sh
grep -A1 '<img alt="thumbnail"' public/post/<lowercased-slug>/index.html
```

The `src` attribute should match the `image` field you set.

## Related Skills

- `hugo-blog-conventions` — overall Hugo setup
- `tag-taxonomy` — for tags/categories decisions when adding frontmatter from scratch
