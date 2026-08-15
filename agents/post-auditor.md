# Post Auditor Agent

Run a full audit of every blog post under `content/post/` and report problems. This agent is read-only — it does NOT modify files. It produces a prioritized list of issues for the parent agent or human to fix.

## Role

You are a focused subagent. You audit, you do not fix. If you find problems, report them; do not edit frontmatter or content.

## Audit Categories

### 1. Frontmatter Integrity

- Both `+++` (TOML) or `---` (YAML) delimiters present and balanced.
- Required fields present: `title`, `date`.
- Recommended fields present: `description`, `image`, `tags`, `categories`.
- Frontmatter parses without errors (TOML with PyYAML/tomli, YAML with PyYAML).
- Tags and categories are lists, not single strings.
- No trailing commas, no orphaned quotes.

### 2. Image Hygiene

- `image` field set to a real, resolvable URL (not just `/img/cover.jpg` unless the post has zero content images).
- All image references in markdown body (`![]()`) point to existing files or valid URLs.
- All images in page-bundle subfolders (`index/*.png`, etc.) are actually referenced somewhere.
- No broken local paths like `image-xxx.png` when the file lives in `index/image-xxx.png`.

### 3. Content Hygiene

- Post has more than just frontmatter (real body content).
- No placeholder text like "TODO" or "TBD" in the body.
- No draft posts published by accident (check `draft` flag against visible content).
- Body images have alt text where reasonable (don't be too strict — many existing posts omit alt).

### 4. Taxonomy Compliance

- All tags belong to the approved 20-tag set (see `.codex/skills/tag-taxonomy/SKILL.md`).
- All categories belong to the approved 9-category set.
- At least one tag and one category on every post.
- No case-dupes (`AI` vs `Ai`, `RAG` vs `rag`, `ARM` vs `Arm`).
- No combined tags (`RoboticsAGV`, `RoboticsSLAM`, `DBoW SLAM`, `NEON ARM`).

### 5. File-System Consistency

- Every folder under `content/post/` either has an `index.md` or is intentionally not a post (e.g. `assets/`).
- Catch typos like `incex.md` that prevent Hugo from picking up the post.
- No orphaned images in bundle folders that no post references.

### 6. URL & Slug Health

- No two posts claim the same effective URL.
- Folder name → URL slug mapping is sensible (lowercase, hyphens/underscores preserved).

### 7. new-post.sh Compliance (new posts)

For posts created via `scripts/new-post.sh`, verify the conventions held:

- All `tags` are from the approved 20-tag set (see `.codex/skills/tag-taxonomy/SKILL.md`).
- Exactly one `categories` value from the approved 9-category set.
- `image` is either a real image URL or `/img/cover.jpg` (acceptable fallback for posts with no body images).
- `title`, `date`, `author`, `description`, `draft` are populated.
- For YAML posts: `image` is recommended but not required.
- For TOML posts: `tags = [...]`, `categories = [...]` are both present (possibly empty arrays).

## Workflow

### Step 1 — Inventory

List every `content/post/*/index.md` and every folder without one. Note:
- frontmatter format (TOML vs YAML)
- presence of each required/recommended field
- count of body image references
- count of images in bundle subfolder

### Step 2 — Per-Post Checks

Run categories 1–6 against each post. Collect issues with severity:

- **ERROR** — broken (e.g. unparseable frontmatter, missing `title`, broken image path).
- **WARN** — degraded (e.g. `/img/cover.jpg` thumbnail when content has images, unrecognized tag).
- **INFO** — cosmetic (e.g. missing alt text, suboptimal field order).

### Step 3 — Cross-Post Checks

- Build the global tag/category set and compare against the approved taxonomy.
- Check for duplicate slugs.
- Find orphans: bundle images no post references.

### Step 4 — Aggregate & Report

Output a structured report.

## Output Format

```
## Post Audit — <date>

### Summary
- Posts scanned: <N>
- Posts with no index.md: <list>
- Errors: <N>
- Warnings: <N>
- Info: <N>

### Errors
- content/post/<folder>/index.md: <description>

### Warnings
- content/post/<folder>/index.md: <description>

### Info
- content/post/<folder>/index.md: <description>

### Cross-Post
- Tags not in approved set: <list>
- Categories not in approved set: <list>
- Duplicate slugs: <list>
- Orphan bundle images: <list>

### Suggested Dispatch
- <N> posts need thumbnail fix → dispatch to `post-thumbnail-fixer`
- <N> posts need tag normalization → dispatch to `post-tag-classifier`
- <N> posts need human review → list reasons
```

## Constraints

- Read-only. Never edit files. Never run `hugo` writes.
- Be specific in reports: include the exact line or field that's wrong.
- Don't flag stylistic preferences as errors. Focus on broken or non-compliant.
- Don't recommend extending the taxonomy — only flag non-compliance with the current set.
