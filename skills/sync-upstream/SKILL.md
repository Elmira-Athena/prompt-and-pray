---
name: sync-upstream
description: Use when SessionStart reports upstream updates available, or when the user asks to check or sync updates from obra/superpowers and mattpocock/skills into prompt-and-pray.
---

# Sync Upstream (Superpowers + Matt Pocock Skills)

Check `obra/superpowers` and `mattpocock/skills` against the SHAs recorded in
`../../upstream-state.json`, summarize what changed, ask your human partner
before modifying anything, and merge approved updates into `prompt-and-pray`
without losing fused customizations.

## The Gate

**NEVER modify `prompt-and-pray` files until your human partner explicitly
approves the update.** Checking and summarizing are read-only; applying updates
requires confirmation.

## Workflow

### 1. Check Upstream SHAs

Run the check script (from this skill's directory, or using its absolute path):

```bash
bash scripts/check-updates.sh --json
```

- If `has_updates` is `false` and no errors occurred: report that both
  `obra/superpowers` and `mattpocock/skills` are up to date, and stop.
- If a repo returned `error` (offline/sandbox): note that network access is
  required to check upstream, and offer to retry with network permission if
  the user wants.

### 2. Inspect What Changed (Read-Only)

For each repo where `has_update` is `true`:

1. Clone into a temporary directory under `$TMPDIR` (never the user's repo):
   ```bash
   git clone --depth 50 <url> "$TMPDIR/sync-<key>"
   ```
2. List new commits and changed skill files since `synced_sha` (if shallow
   clone doesn't contain `synced_sha`, inspect recent commits and diff against
   the current `prompt-and-pray/skills/`):
   - Which existing skills in `prompt-and-pray` changed upstream?
   - Are there any brand-new upstream skills worth adding?

### 3. Present Summary & Ask Permission

Give your human partner a concise summary:
- Repo name, old SHA → new SHA, and compare URL.
- Bullet list of meaningful changes (new skills vs updates to existing skills).
- Ask explicitly: **"Bạn có muốn cập nhật và bổ sung các thay đổi này vào `prompt-and-pray` không?"** (or ask which specific items they want).

Wait for their answer. If they decline, stop — do not change `upstream-state.json`
unless they ask to skip/mark those commits as seen.

### 4. Merge Approved Updates Safely

When approved, apply updates carefully to the `prompt-and-pray` plugin directory:

- **Never overwrite plugin identity files:** keep `plugin.json`, `hooks.json`,
  `hooks/session-start-jetski.sh`, `skills/sync-upstream/`, and the
  `skills/using-prompt-and-pray/` directory name.
- **Preserve fused skills:** for the 6 fused skills (`brainstorming`,
  `test-driven-development`, `systematic-debugging`, `requesting-code-review`,
  `finishing-a-development-branch`, `writing-skills`), **merge** upstream
  changes rather than blindly overwriting — keep both Superpowers discipline
  and Matt Pocock's fused sections (`Design-Tree Grilling`, `Seams & Vertical
  Slices`, `Red-Capable Feedback Loop`, `Two-Axis Parallel Review`, `PR Body`,
  `Writing for Agents`).
- **Maintain isolation:** rewrite any `superpowers:` skill references to
  `prompt-and-pray:` and `using-superpowers` to `using-prompt-and-pray`.

### 5. Validate & Update State

Before reporting completion:

1. Verify `plugin.json` and `hooks.json` are valid JSON.
2. Verify every `SKILL.md` has valid frontmatter (`name` matches folder), zero
   broken relative links, and zero leftover `superpowers:` skill references.
3. Run `bash <plugin_root>/hooks/session-start-jetski.sh` and confirm valid
   JSON output.
4. Update `<plugin_root>/upstream-state.json` with the new `synced_sha` and
   current `synced_at` timestamp for each updated repo.
5. Delete temporary clones in `$TMPDIR/sync-*`.
