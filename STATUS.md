# Status

Updated: 2026-12-21

## Now

`custom` is on upstream 8.7.0; release 8.7.0-jb.1 (2026-12-12). CI: `verify.yml`, aggregate job `ci-ok`.

## Next session

1. Check the cloud environment is the project's intended one (on 2026-12-11 a session got the wrong one).
2. Confirm the 8.7.0-jb.1 release workflow succeeded and the release has `main.js`, `manifest.json`, `styles.css`.

## Next

- [ ] Tasks-parity pin bump to 8.7.0 (done in the same session if its PR merged; check that repo's STATUS).

## Blocked

- (none)

## Owner

- Update Tasks (JB) via BRAT to 8.7.0-jb.1. Check in Obsidian: a `tasks` query with an overdue task shows the
  postpone button and, with the fork's "postpone overdue to today" setting on, moves it to today; Settings tab
  opens and the fork's setting is there; the new Change status/priority commands work on a multi-line
  selection. Rollback: BRAT "frozen version" 8.6.0-jb.2 (crosses an upstream version, see CLAUDE.md).
- Allow only merge commits: GitHub → Settings → General → Pull Requests → untick "Allow squash merging" and
  "Allow rebase merging". Session start checks for `true false false`.
- Delete branch `ccr-44f61d20-jwwcp1` (the pre-8.7.0 `custom`, nothing unique): Code → Branches → trash icon.

## Dead ends

- Dropping old `chore(custom): version` commits during a sync to shrink the stack: adds a `manifest.json`
  conflict instead of saving one (trial rebase onto a fake 8.8.0, 2026-12-13). Leave them in.

## Done (recent)

- 2026-12-21 Back to merge commits, as in dev-conventions (squash tried in PR #5, reverted).
- 2026-12-13 `upstream-sync` lists open PRs before a sync.
- 2026-12-12 Synced `custom` from 8.6.0 to 8.7.0; released 8.7.0-jb.1. Decisions in `DECISIONS.md`.
- 2026-12-11 CLAUDE.md aligned with dev-conventions; procedures moved to skills; SessionStart hook; `ci-ok` job.
