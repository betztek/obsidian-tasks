# Decisions

Judgment calls made by Claude sessions without asking, for the owner to review later.
Format: question, reasoning, decision. Revert any of them freely.

## 2026-12-12 sync to upstream 8.7.0

The owner asked sessions to work without asking and log decisions (owner, 2026-12-12).

1. **Is the owner's autonomy message an OK to sync and release?** The skill requires an explicit OK
   in-session. The owner said to decide alone and that rollback cost is only tokens; the coordinator relayed
   it as approval. Rollback is BRAT's frozen-version install of 8.6.0-jb.2. Decision: sync and release.
2. **`verify.yml` conflict: keep upstream's new nightly `schedule` trigger?** The fork runs verify on
   `custom` pushes and PRs only; a nightly run of unchanged code adds nothing. Decision: dropped it,
   kept the custom triggers.
3. **Upstream workflows changed in 8.7.0 (`obsidian-checks.yml`, `update-docs-markdown.yml`) that the fork
   deleted.** Decision: keep them deleted, as the original custom commit intended.
4. **`manifest.json` conflict in the identity commit.** Decision: kept the fork's id/name; version becomes
   `8.7.0-jb.1` in a separate final commit, per the version scheme.
5. **Import style in custom code.** Upstream switched from relative imports to `Config/Settings`-style
   paths. Decision: custom `src/` code follows the new style; the one custom test import stays relative,
   like upstream's tests.
6. **`ci-ok` red after the push.** 8.7.0 added `if: github.repository == 'obsidian-tasks-group/obsidian-tasks'`
   to `verify.yml`'s `validate` job, so it skips on the fork and `ci-ok` fails. The release workflow has its
   own build and test steps and published 8.7.0-jb.1 fine. Decision: drop that guard in the fork (PR).
7. **Where this file lives.** `docs/` is upstream's user documentation, so it sits at the repo root next to
   `STATUS.md`.

Evidence before push: `yarn test` 5209 passed, 5 expected fail (186 files); `yarn run lint:no-fix` 0 errors
(2 upstream warnings); `yarn run build` ok.

## 2026-12-13 old version-bump commits in the stack

1. **Drop old `chore(custom): version` commits at each sync?** The owner left this to Claude
   (owner, 2026-12-13). A trial rebase of the stack onto a fake next tag (8.7.0 with its version bumped)
   gave 1 conflict with every commit kept, and 2 with `8.6.0-jb.2` dropped: each bump's diff expects the
   previous bump's version. `0e1a754e1` also carries `DECISIONS.md` and `STATUS.md` changes, so it can't be
   dropped whole. Decision: keep them; the skill says so.
