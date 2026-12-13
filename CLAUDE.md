# CLAUDE.md

Personal fork of [obsidian-tasks](https://github.com/obsidian-tasks-group/obsidian-tasks),
built as **Tasks (JB)** (`obsidian-tasks-jb`) and installed via BRAT alongside the official plugin.
A mistake here can corrupt task lines in the owner's real vault, which official Tasks and VaultMate
also read, and a version bump publishes a release straight to the owner's devices. Be conservative.

Conventions: betztek/dev-conventions `CONVENTIONS.md`. This file wins where they differ.

## Session start

1. `git pull`. Read `STATUS.md` (repo root; `docs/` is upstream's user documentation).
2. List open PRs: `gh api 'repos/betztek/obsidian-tasks/pulls?state=open' --jq '.[]|[.number,.title,.draft]|@tsv'`.
   Report each with its `ci-ok` state on the current head before other work.
   Never merge one without the owner's ask.
3. Repo hygiene: `gh api repos/betztek/obsidian-tasks --jq .delete_branch_on_merge` must be `true`.
   List branches with commits not on `custom` and no open PR (stranded work).
   Report either under "Needs you"; don't touch other sessions' branches.
4. Propose the next step from STATUS.

## Commands

| Task | Command |
| --- | --- |
| Install | `yarn install --frozen-lockfile` (the SessionStart hook does this) |
| Build | `yarn run build` |
| Test (all) | `yarn test` |
| Test (one file) | `yarn vitest run tests/Renderer/TaskLineRenderer.test.ts` |
| Lint (check only) | `yarn run lint:no-fix` |
| Markdown lint | `yarn run lint:markdown` |

`yarn test` and `yarn run lint:no-fix` (for TS/Svelte changes) pass before every push.

Procedures live in skills: `upstream-sync` ("check upstream", "upstream sync") and
`pre-release-check` ("pre-release check").

## Branch model

- `main` mirrors upstream `obsidian-tasks-group/obsidian-tasks:main`. Sessions never commit to or push it;
  the owner keeps it current with GitHub's Sync fork button if wanted. Nothing depends on it.
- `custom` (the default branch) holds all personal changes, kept as a small stack of commits rebased onto an
  upstream release tag (e.g. `8.6.0`), not upstream `main`. See skill `upstream-sync`.
- Keep the plugin-identity change (`manifest.json` id/name/version) as its own commit so rebases stay trivial.
- Work happens on a session branch and reaches `custom` through a PR (see Git).

## Version scheme

`<upstream-version>-jb.<n>`, e.g. `8.6.0-jb.1`.

- `<upstream-version>` is the upstream release tag `custom` is based on.
- Bump `n` for every release. Reset to `1` when rebasing onto a new upstream version.
- Only `manifest.json` `version` matters for releases. Do not run upstream's `release.sh`.
- Always keep the `-jb.<n>` suffix. Under semver a plain `8.6.0` would sort above every `8.6.0-jb.<n>`.
- betztek/Tasks-parity pins its Tasks submodule to the same upstream tag `custom` is based on, because this
  fork is the Tasks the owner runs. After a sync to a new tag, add "bump Tasks-parity pin to `<tag>`" to
  that repo's STATUS (or its next session). (owner, 2026-12-11; may be revisited.)

## Release process

A version bump is a release. Bumping `version` in `manifest.json` is the one explicit signal; only bump
when a release is wanted.

1. Bump `version` in `manifest.json` in a PR into `custom` (skill `pre-release-check`).
2. Merging that PR changes `manifest.json` on `custom`, which starts Release Obsidian Plugin (custom).
   It builds, tests, creates tag `<version>` (no `v` prefix) and publishes a Release with `main.js`,
   `manifest.json` and `styles.css` as separate assets. If that version is already released it exits quietly.
   Pushes that don't touch `manifest.json` don't start it. So the owner's merge approval is the release gate.
3. BRAT picks up the new release on its next update check.

Manual fallback: Actions → Release Obsidian Plugin (custom) → Run workflow on `custom`
(fails if the tag exists). Sessions can't start workflows (the GitHub App lacks Actions permission),
which is why the push trigger exists.

- Releases are published before a check by hand in Obsidian. That's deliberate: rollback is via BRAT's
  "Add a beta plugin with frozen version based on a release tag".
- Never delete releases or tags; they are the rollback targets. Never create or push tags from a
  session; the workflow creates them.
- Rolling back across an upstream version (e.g. `8.7.0-jb.1` → `8.6.0-jb.2`) can meet a settings file that
  the newer version already migrated. Rollbacks within the same upstream version are safe.

## Scope

Changes on `custom` are UI-only: rendering, styling, layout, settings UI.
They must not alter task syntax, serialization, parsing, query language, or any behavior that changes
what gets written to Markdown files. Both plugins may read the same vault; the files must stay
100% compatible with official Tasks.

The rule protects the parser and file format, not every written value. An action that writes a different
value in the same syntax is fine when official Tasks can already write that value through its own UI (e.g. the
postpone button moving an overdue date to today, which the upstream right-click menu also offers), provided
it's opt-in and off by default.

If a requested change would cross that line, stop and say so before implementing.

## Testing discipline

- Red-green TDD for any change to behavior or rendered output: write the test first, run it and confirm
  it fails for the expected reason (show the red run output, not just the green one), implement until it
  passes, refactor with tests green.
- Prefer extending existing tests (e.g. the approval tests in `tests/Renderer/`) over creating new test files.
  Approval tests: update `.approved.*` files only after inspecting the `.received.*` diff and explaining it.
- CSS-only changes are exempt from TDD. Instead, describe the visual change and exactly how to check it in
  Obsidian (which view, which query or task line, light and dark theme, desktop and mobile if relevant).
- Never edit or delete an existing test to make it pass without saying which test and why.

## Working agreements

- The owner works from a phone. Claude runs every command and does all git work. Replies open with a
  numbered "Needs you" list when the owner must act. Ask for approvals as short yes/no lists; letter sets
  of proposals (A, B, C).
- Before starting a task, state its "done when" and the command that proves it. Report the command and
  its output as evidence.
- Keep each change focused on what was asked. Don't bundle unrelated fixes or refactors; mention them as
  suggestions instead.
- Plan first for anything beyond a small, obvious tweak (new UI element, changes across several files,
  anything touching settings): propose the approach and wait for an explicit OK before coding.
- i18n: fork-only UI strings go in `src/i18n/locales/en.json` only; other locales fall back to English.
- Anything only the owner can do (checks in Obsidian, GitHub settings) goes in `STATUS.md` → Owner, with steps.
- Owner answers that matter later go into a file, marked `(owner, YYYY-MM-DD)`.
- When corrected on a convention or preference, propose a CLAUDE.md update so the next session gets it right.

## Git

- One branch per session; PR into `custom`. Never push to `custom` directly. The one exception is the
  force-push at the end of skill `upstream-sync`, because a rebase can't go through a PR.
- After the first pushed commit, open a draft PR: `gh api repos/betztek/obsidian-tasks/pulls
  -f title=<intent> -f head=<branch> -f base=custom -f body=<done when + proof command> -F draft=true`.
  A one-commit change gets a normal PR instead.
- Done and checks pass: mark it ready (`gh api -X POST repos/betztek/obsidian-tasks/pulls/<n>/ccr/ready_for_review`)
  and ask the owner to approve. Abandoned: close it with a one-line reason as a comment.
- Claude merges after the owner approves, squashed (`gh api -X PUT repos/betztek/obsidian-tasks/pulls/<n>/merge
  -f merge_method=squash -f commit_title='<type>(custom): …'`), never locally. One PR becomes one `(custom)`
  commit, so the stack stays small and each sync rebase has fewer commits to conflict. GitHub fills the body
  from the PR's commit messages, which keeps the `Claude-Session:` trailers. Exception to dev-conventions'
  merge commits: the sync rewrites `custom` anyway. (owner, 2026-12-13)
- Merge only with `ci-ok` (`verify.yml`) green on the PR's current head; pending is not green. The owner
  overrides only by naming the failure; record the reason in the merge commit.
- After a merge, confirm GitHub deleted the head branch; report it if not. A squashed branch's commits never
  reach `custom`, so more work in the same session starts on a fresh branch from `custom`, and a leftover
  squashed branch shows up as "commits not on `custom`" without being stranded work.
- Commit messages: conventional, scoped `(custom)`, e.g. `feat(custom): …`. Keep the `Claude-Session:` trailer.

## Status

`STATUS.md` (repo root) is the only task list. Any commit that finishes or advances an item updates it in
the same commit. No status in this file.

## Environment quirks

- `.claude/hooks/session-start.sh` installs dependencies at session start (skips when `yarn.lock` is
  unchanged). Hooks don't run in multi-repo sessions: run it by hand there.
- `gh pr …` and other GraphQL `gh` commands are refused. Use `gh api repos/…` (REST).
- Cross-fork compare (`compare/custom...owner:repo:tag`) is refused by the proxy. Fetch upstream tags and
  compare locally.
- Sessions can't push tags, delete remote branches or start workflows.

## Installing next to official Tasks

Only one of the two plugins is enabled at a time (per vault/device). Running both at once is unsupported:
they share the `tasks` code block, the `obsidian-tasks-plugin:*` event names on `app.workspace`
(`src/Obsidian/TasksEvents.ts`), and both would render and suggest on the same task lines.
Do not rename those identifiers; they are upstream's and the `tasks` code block is user-facing syntax.

What the new id changes for the user:

- Settings live in `.obsidian/plugins/obsidian-tasks-jb/data.json`, separate from official Tasks.
  Copy `data.json` across to carry settings over.
- Command ids are prefixed `obsidian-tasks-jb:`, so hotkeys must be rebound.
- Scripts that reach the API by id (`app.plugins.plugins['obsidian-tasks-plugin'].apiV1`) need
  `'obsidian-tasks-jb'`.
