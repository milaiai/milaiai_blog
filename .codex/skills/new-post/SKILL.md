---
name: new-post
description: Manually run the tag/thumbnail auto-extraction for a new blog post via `scripts/new-post.sh`. Use whenever the user wants to add tags or a thumbnail to a new blog post, or after writing a new post's body content. Trigger on "提取tags", "抽取缩略图", "auto-fill tags", "extract tags", "new-post.sh", or any mention of wanting to fill in metadata for a post that doesn't yet have proper tags/thumbnail.
---

# New Post Metadata Extraction (MILAI AI Blog)

Manually auto-fill `tags`, `categories`, and `image` for a blog post using `scripts/new-post.sh`. This is a **manual** workflow — the user runs the script when ready, not on `git add` or `git commit`.

## When to run

Run `scripts/new-post.sh <slug>` after writing a new post's body content (or after editing an existing post's content), to:

- Pick 1–5 tags from the approved 20-tag taxonomy based on content + folder name
- Pick 1 category from the approved 9-category set
- Pick a thumbnail from the first body image → bundle image → external image
- Verify the Hugo build still succeeds

## How to invoke

```bash
# After writing the post body
bash scripts/new-post.sh my-new-slug

# Or with full path
bash scripts/new-post.sh content/post/my-new-slug/index.md

# Re-run safely (idempotent — preserves existing approved tags/thumbnail)
bash scripts/new-post.sh my-existing-slug
```

The script:

- Creates the file from `archetypes/post.md` if missing (uses `hugo new`).
- Reads the body and folder name.
- Scores each candidate tag against the body, head, title, and slug.
- Picks the top 1–5 tags with score ≥ 2.
- Picks the top category from the 9-category set.
- Picks the first thumbnail from: body image → bundle image → external image.
- Patches the frontmatter (TOML only).
- Runs `hugo --gc -t Blonde` to verify the build.

## Important rules

- **Slug format**: lowercase, hyphens, no spaces. Example: `ros2-nav2-tuning`. The slug becomes the folder name and the URL.
- **TOML frontmatter**: required for auto-patch. YAML posts are not auto-patched (script prints recommendations and exits 0).
- **Date**: leave it as the archetype default (today's date) unless the user specifies otherwise.
- **Image filename convention**: when adding images to the post bundle, name them `YYYY-MM-DD-description.png` so they sort chronologically.
- **Don't extend the taxonomy**: if a topic doesn't fit any of the 20 tags, surface the question to the user. Never invent a 21st tag.

## What the script cannot do

- It does **not** write the post body. The user still writes the content. The script only fills in `tags`, `categories`, `image`.
- It does **not** handle YAML frontmatter (only TOML). For YAML, apply tags/categories manually using the `tag-taxonomy` skill.
- It does **not** run on `git add` or `git commit` — it's manual. Run it explicitly.
- It does **not** extract tags from external image alt text or image filenames.
- It cannot fix a post that has no body content yet (the archetype placeholder is "Write your post content here.").

## Failure modes and how to handle them

| Symptom | Cause | Fix |
|---------|-------|-----|
| `ERROR: no frontmatter detected` | File has stray bytes before the `+++` | Trim leading whitespace / BOM; rerun |
| `Hugo build FAILED: key tags is already defined` | Frontmatter already has a duplicate `tags` key | Manually remove the duplicate, rerun |
| `No thumbnail detected` for a post that has images | Body images use a syntax the script doesn't recognize | Add images to the page-bundle `index/` subfolder; rerun |
| `YAML frontmatter detected; auto-patch skipped` | Post uses YAML | Manually apply the recommendations the script printed |
| False-positive tag like `Tools` matching a `# Tools` header | Heuristic picks up section headings | Remove the unwanted tag from the frontmatter by hand |

## Related skills

- `tag-taxonomy` — the canonical 20-tag / 9-category list. Load this first if the user asks "why did this post get tag X?" or wants to override the script's classification.
- `hugo-blog-conventions` — overall Hugo setup, archetypes, build commands.
- `thumbnail-handling` — how the theme picks thumbnails; useful when the user wants to override the auto-picked image.

## Verification after every run

The script always runs `hugo --gc -t Blonde` and exits non-zero if the build fails. If it exits 0, the site builds. Spot-check by reading the resulting frontmatter and confirming:

1. `tags` has 1–5 entries, all from the approved set
2. `categories` has exactly 1 entry from the approved set
3. `image` is either a real image URL or `/img/cover.jpg` (acceptable fallback)
4. `title`, `date`, `author`, `description`, `draft` are untouched
