# Agents — MILAI AI Blog

This directory contains subagent configurations for the Hugo blog at `/home/tinnove/Work/milaiai_blog/`. Each file describes a focused subagent that handles one specific category of work.

## Available Agents

| Agent | Purpose |
|-------|---------|
| [`post-auditor.md`](post-auditor.md) | Read-only audit of every post: frontmatter integrity, image hygiene, content hygiene, taxonomy compliance, file-system consistency, slug health. |
| [`post-thumbnail-fixer.md`](post-thumbnail-fixer.md) | Scan posts for missing/placeholder thumbnails and set a real `image` field picked from the post's own content. |
| [`post-tag-classifier.md`](post-tag-classifier.md) | Apply the canonical 20-tag / 9-category taxonomy (see `.codex/skills/tag-taxonomy/SKILL.md`) to every post. |

## Manual `new-post` workflow

For new posts, the recommended flow is:

1. Create the post: `hugo new post/<slug>` and write the body content.
2. Run `bash scripts/new-post.sh <slug>` once to auto-fill tags/category/thumbnail.

The script does **not** run automatically on `git add` or `git commit` — it's invoked manually. The `post-thumbnail-fixer` and `post-tag-classifier` agents are mostly useful for **back-filling** existing legacy posts, not new ones. The `post-auditor` agent is still useful as a periodic sanity check.

## How to Use

These are subagent configs — invoke them via the multi-agent tools. Example pattern:

```
spawn_agent with prompt = "Read agents/post-thumbnail-fixer.md and execute it.
Focus on the 6 posts that currently lack an `image` field in content/post/."
```

Each agent file is self-contained: it documents its role, inputs, workflow, constraints, and output format. Don't extract snippets — load the whole file into the subagent's context.

## When to Use Which Agent

- **After writing a new post**: just run `bash scripts/new-post.sh <slug>` (manual workflow). No agent needed.
- **When the user complains about a generic cover on a legacy post**: spawn `post-thumbnail-fixer`.
- **Periodically (or after big batch updates)**: spawn `post-auditor` for a health check.
- **After audit reports errors**: dispatch to `post-thumbnail-fixer` or `post-tag-classifier` based on the issue category.

## Related Skills

See `.codex/skills/`:

- `hugo-blog-conventions` — Hugo setup, build commands, frontmatter formats.
- `tag-taxonomy` — the canonical 20-tag / 9-category list (load BEFORE running `post-tag-classifier`).
- `thumbnail-handling` — how the theme picks thumbnails and how to set them (load BEFORE running `post-thumbnail-fixer`).
