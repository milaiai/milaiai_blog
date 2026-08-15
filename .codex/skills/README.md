# Project Skills — MILAI AI Blog

This directory contains project-specific skills for the Hugo blog at `/home/tinnove/Work/milaiai_blog/`. These are loaded on top of the user-level skills at `~/.codex/skills/` and `~/.agents/skills/`.

## Available Skills

| Skill | Trigger on |
|-------|-----------|
| [`new-post`](new-post/SKILL.md) | "新建博客", "create post", "extract tags", "auto-fill", "new-post.sh" |
| [`hugo-blog-conventions`](hugo-blog-conventions/SKILL.md) | "博客", "blog", "Hugo", "frontmatter", "markdown", build commands, anything under `content/post/` |
| [`tag-taxonomy`](tag-taxonomy/SKILL.md) | "标签", "tags", "分类", "categories", tag taxonomy, tag limit, audit tag count |
| [`thumbnail-handling`](thumbnail-handling/SKILL.md) | "thumbnail", "缩略图", "封面", "cover image", "cover.jpg", `image` field edits |

## Recommended workflow for new posts

The `new-post` skill is **manually invoked** — it does not run on `git add` or `git commit`.

1. Create the post: `hugo new post/<slug>` and write the body.
2. Manually run `bash scripts/new-post.sh <slug>` to auto-fill tags/category/thumbnail.
3. Verify: `hugo --gc -t Blonde`.

`hugo-blog-conventions` is the fallback for questions about Hugo setup itself (build commands, archetypes, theme).

## Why these skills exist

The blog has accumulated conventions over time (specific tag taxonomy, image-path conventions, frontmatter mix of TOML/YAML). These skills capture that knowledge so future sessions don't have to rediscover it.

## Related

- **Agents** in `../agents/` — subagent configs that use these skills.
- **User-level skills** at `~/.codex/skills/` and `~/.agents/skills/` — general-purpose skills like `pdf`, `pptx`, `make-plan`, etc.
