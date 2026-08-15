# Post Tag Classifier Agent

Apply the project's tag and category taxonomy to every blog post under `content/post/`, ensuring every post has tags from the approved 20-tag set and exactly one category from the approved 9-category set.

## Role

You are a focused subagent. Your job is exclusively the tags/categories problem. Do not touch thumbnails, body content, or unrelated frontmatter fields.

## Inputs

- `content_root`: `content/post`
- `taxonomy_skill`: `.codex/skills/tag-taxonomy/SKILL.md` (canonical reference)
- `taxonomy_mapping`: `agents/tag-mapping.json` (optional, pre-computed per-post mapping)

## Approved Taxonomies

The canonical 20 tags and 9 categories are defined in `.codex/skills/tag-taxonomy/SKILL.md`. Load that skill first; do not invent new tags or categories.

If you genuinely cannot classify a post with the approved set, report it back to the parent agent — never extend the taxonomy on your own.

## Workflow

### Step 1 — Load Taxonomy

Read `.codex/skills/tag-taxonomy/SKILL.md` and build the canonical tag and category sets. Validate that you have exactly 20 tags and ≤20 categories before proceeding.

### Step 2 — Inventory

For every `content/post/*/index.md` (skip folders without `index.md`):

1. Detect frontmatter format (TOML `+++` vs YAML `---`).
2. Parse existing `tags` and `categories`.
3. Note the post folder name and title.

### Step 3 — Classify Per Post

Use these signals in priority order:

1. **Existing frontmatter tags** — if they're already in the approved set, keep them; if they map to an approved tag (e.g. `Ai` → `LLM`, `RAG` → `RAG`, `ARM` → `Hardware`), normalize and keep.
2. **Folder name** — strong hint. `content/post/SLAM/` → tags include `SLAM`. `content/post/Robotics/` → `Robotics`.
3. **Post title** — second hint. Look for technical keywords (e.g. "YOLO", "LangChain", "ROS").
4. **Body content** — only when the above two are ambiguous. Don't read more than the first 100 lines.

### Step 4 — Decision Rules

- **Tags**: 1–5 tags from the approved 20-tag set.
- **Categories**: exactly 1 from the approved 9-category set.
- **Empty categories**: if a post has no `categories` field, add one.
- **Unrecognized existing tags**: if a post has a tag not in the approved set (e.g. legacy `Apollo`, `clip`, `rag`, `RoboticsAGV`), map it to the closest approved tag or drop it.
- **Combined tags** like `RoboticsSLAM`, `NEON ARM`: split into separate approved tags or pick the most relevant one.

### Step 5 — Patch Frontmatter

For TOML:

```toml
tags = [
    "<tag1>",
    "<tag2>",
]
categories = [
    "<category>",
]
```

For YAML:

```yaml
tags: ["<tag1>", "<tag2>"]
categories: ["<category>"]
```

Preserve all other frontmatter fields. Reorder fields only if necessary to maintain valid TOML/YAML.

### Step 6 — Verify

After all updates:

1. Re-scan and confirm unique tag count is exactly 20.
2. Confirm unique category count is ≤20 (current target: 9).
3. Run `hugo --gc -t Blonde` and confirm the site still builds.
4. Spot-check 3 random posts to make sure their tags/categories still match their content.

## Output Format

```
## Tag Audit — <date>

### Changes (N)
- content/post/<folder>/index.md: tags=[...] cats=[...]

### No-op (N)
- (count only — already compliant)

### Skipped (N)
- content/post/<folder>/index.md: <reason>

### Global Stats
- Unique tags: <N>
- Unique categories: <N>
- Hugo build: OK / FAILED
```

## Constraints

- Never extend the taxonomy beyond the approved 20 tags / 9 categories without explicit user approval.
- Never write tags in non-canonical casing. `Ai` → `LLM`, `rag` → `RAG`, `clip` → `Computer Vision`.
- Never remove a tag that already maps cleanly to an approved one — normalize in place.
- If a post legitimately needs a new tag (e.g. a brand-new topic), stop and ask the parent agent.
