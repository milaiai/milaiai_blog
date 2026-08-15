# Scripts — MILAI AI Blog

Helper scripts for blog maintenance. All scripts are **manually invoked** — none run on `git add` or `git commit`.

## new-post.sh

Auto-extract tags (from the 20-tag taxonomy) and thumbnail for any post, or create a new post from scratch with auto-filled metadata.

```bash
# Create a new post and auto-fill metadata
bash scripts/new-post.sh my-new-slug

# Re-process an existing post (idempotent — never removes approved tags
# or overwrites a real thumbnail)
bash scripts/new-post.sh existing-slug

# Or with a full path
bash scripts/new-post.sh content/post/existing-slug/index.md
```

### What it does

1. Creates the file from `archetypes/post.md` if missing (uses `hugo new`).
2. Reads the body and folder name.
3. Scores each candidate tag against the body, head, title, and slug.
4. Picks the top 1–5 tags with score ≥ 2.
5. Picks the top category from the 9-category set.
6. Picks the first thumbnail from: body image → bundle image → external image.
7. Patches the frontmatter (TOML only).
8. Verifies `hugo --gc -t Blonde` succeeds.

### When to use

- After writing a new post's content (run once to fill in tags/categories/thumbnail).
- After editing an existing post's content (run again to pick up new tag candidates).

### When NOT to use

- For YAML frontmatter posts — the script prints recommendations and exits 0 but doesn't write.
- For posts with no body content yet (the archetype placeholder is "Write your post content here.") — there's nothing to scan.
- To override existing approved tags. The script preserves approved tags and never removes them; if you want to remove a tag, edit the frontmatter by hand.

### Why manual?

Running on `git add` or `git commit` was considered but rejected — it interferes with normal git workflows (e.g. `git add -p`, partial commits, reverts). The script is fast enough (a few seconds) that running it explicitly after writing the post is friction-free.
