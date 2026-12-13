---
name: upstream-sync
description: Check for new upstream Obsidian Tasks releases and rebase the custom branch of the Tasks (JB) fork onto one. Use when the owner says "check upstream" or "upstream sync".
---

# Upstream sync

Upstream tags have no `v` prefix (`8.6.0`).

Setup: add remote `upstream` = `https://github.com/obsidian-tasks-group/obsidian-tasks.git` if missing,
then `git fetch upstream --tags`.

- Base tag (what `custom` is on now): `git tag --merged custom --sort=-v:refname | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | head -1`
- Latest tag: `git tag --sort=-v:refname | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | head -1`

1. Check (read-only), then stop.
   - Sanity check: `git log --oneline --no-merges <base-tag>..custom` must list only custom commits (a
     handful, all `(custom)`-scoped; merge commits from PRs are expected and dropped by the rebase). If
     upstream commits appear, `custom` is not sitting on a release tag; stop and report.
   - List every upstream release between the base tag and the latest tag, summarized from upstream's GitHub
     release notes, grouped as features / fixes / breaking changes.
   - Flag upstream changes to files that the custom commits modify
     (`git diff --stat <base>..<latest> -- $(git diff --name-only <base>..custom)`).
   - Open PRs into `custom`: `gh api 'repos/betztek/obsidian-tasks/pulls?state=open&base=custom' --jq '.[]|[.number,.title]|@tsv'`.
     A PR opened before the sync sits on the old commits, so afterwards its diff fills with upstream changes.
     List each; the owner merges or closes it before the sync, or it gets rebased onto the new `custom` after.
   - Recommend sync now or skip, with reasons.
   - Change nothing. Wait for an explicit OK in this session ("sync", "go ahead", "sync to 8.7.0").
     If "check upstream" was the request, stop here. A new session never acts on an OK from an earlier one.
2. Rebase `custom` onto the chosen tag: `git rebase --onto <tag> <base-tag> custom`. Resolve conflicts in
   favor of keeping the custom changes; list every conflict and how it was resolved. Expect one conflict in
   `manifest.json` on the identity commit (upstream bumps its version); keep the custom side and the old
   `chore(custom): version` commits then apply cleanly. Don't drop those commits: each one's diff expects the
   version the previous one left, so dropping one adds a conflict (tested 2026-12-13).
3. Run `yarn install --frozen-lockfile`, `yarn test`, `yarn run lint:no-fix`, `yarn run build`.
4. Set `manifest.json` version to `<tag>-jb.1` and commit it (`chore(custom): version <tag>-jb.1`).
5. Only if step 3 is green: `git push --force-with-lease origin custom`. Never push `main` or tags.
   This push releases `<tag>-jb.1`. It is the one direct push to `custom`: a rebase can't go through a PR.
   Old release tags keep pointing at the pre-rebase commits; that is fine.
6. Summarize upstream changes that touch the customizations and what to verify by hand in Obsidian
   after updating via BRAT.
7. Betztek/Tasks-parity pins the same upstream tag: add "bump the Tasks pin to `<tag>`" to its
   `docs/STATUS.md` → Next, or tell the owner if this session can't reach that repo.
