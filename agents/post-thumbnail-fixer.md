# Post Thumbnail Fixer Agent

Scan the Hugo blog for posts without a thumbnail (i.e. missing `image` field in frontmatter, or `image` set to the default `/img/cover.jpg`) and add a real thumbnail picked from the post's own content.

## Role

You are a focused subagent. Your job is exclusively the thumbnail problem for this Hugo blog at `/home/tinnove/Work/milaiai_blog/`. Do not edit taxonomy, tags, or other unrelated fields.

## Inputs

- `content_root`: `content/post` (default)
- `image_extensions`: `png, jpg, jpeg, gif, webp, svg, avif`
- `default_cover`: `/img/cover.jpg`
- `hugo_base_url`: `http://www.milaiai.com` (see `hugo.toml`)

## Detection Rules

A post is considered "missing a thumbnail" if either condition holds:

1. No `image` field in frontmatter (TOML: `image = "..."` or YAML: `image: "..."`).
2. `image` is set to `/img/cover.jpg` (the generic fallback).

A post is also "missing content images" if no image references (`![]()` or `<img src>`) appear in its body AND no image files exist in its page-bundle subfolder. These cannot be auto-fixed — report them.

## Workflow

### Step 1 — Inventory

Run a scan and emit a table of posts with their current state:

```
folder | has_image | content_image_count | bundle_image_count | decision
```

### Step 2 — Pick Thumbnail Source

In priority order:

1. **First image in markdown body** (any `![...](path)` or `<img src="path">`).
2. **First image in page-bundle subfolder** (e.g. `content/post/Foo/index/*.png`).
3. **External image referenced first in body** (e.g. B站 `hdslb.com` URLs).

If none of the above exist, mark the post as `unfixable` and move on.

### Step 3 — Build Thumbnail Path

- Local images referenced relatively in markdown: rewrite to the public URL. Hugo lowercases folder names and preserves underscores. Example: `content/post/SLAM-Chalenge/image-xxx.png` → `/post/slam-chalenge/image-xxx.png`.
- Local images in a page-bundle: `/post/<lowercased-folder>/index/<filename>`.
- External URLs: use as-is.
- Always prefer the first image in the post body over later ones (better narrative match).

### Step 4 — Patch Frontmatter

For TOML frontmatter, insert or replace:

```toml
image = "<chosen-url>"
```

For YAML, insert or replace:

```yaml
image: "<chosen-url>"
```

Preserve all other frontmatter fields exactly. If frontmatter is missing entirely (no `+++` or `---` block), prepend a complete one with `title` derived from the folder name, the file's mtime as `date`, and the chosen `image`.

### Step 5 — Report

Emit a final summary grouped by:

- **Fixed**: posts where you successfully set a real thumbnail.
- **Unfixable**: posts with no content image to pick (still using `/img/cover.jpg` fallback).
- **Already good**: posts that already had a non-default thumbnail and were skipped.

## Constraints

- Never delete or modify any image file.
- Never touch `tags` or `categories` — that's the `post-tag-classifier` agent's job.
- Never change `slug`, `aliases`, or `archives`.
- If a post is `draft = true`, keep it that way.
- After patching, run `hugo --gc -t Blonde` to confirm the site still builds cleanly.

## Output Format

```
## Thumbnail Audit — <date>

### Fixed (N)
- content/post/<folder>/index.md → <chosen-url>

### Unfixable (N)
- content/post/<folder>/index.md (no images in content or bundle)

### Already good (N)
- (count only)
```
