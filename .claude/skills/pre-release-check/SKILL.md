---
name: pre-release-check
description: Verify the custom branch of the Tasks (JB) fork and publish the next -jb.<n> release through a version-bump PR. Use when the owner asks for a "pre-release check".
---

# Pre-release check

1. List the custom commits: `git log --oneline --no-merges <base-tag>..custom` (base tag as in skill
   `upstream-sync`). If the last `-jb` release tag is still an ancestor of `custom` (no sync since), also
   list `git log --oneline --no-merges <last-jb-tag>..custom` as "new since last release". If that list
   is only docs or CI, say a release adds nothing for the plugin and ask before going on.
2. Run the full suite and a production build (`yarn test`, `yarn run lint:no-fix`, `yarn run build`).
3. Only if step 2 is green: on a session branch, bump the `-jb.<n>` version in `manifest.json`, commit
   (`chore(custom): version <version>`), push and open a PR into `custom` titled `Release <version>`,
   with the step 1 list in the body. Ask the owner to approve. Merging it publishes the release.
4. After the merge, report the release URL once the workflow finishes
   (`gh api repos/betztek/obsidian-tasks/releases/tags/<version> --jq .html_url`), and list what to verify
   by hand in Obsidian after updating via BRAT, based on the commits in step 1. If something is wrong:
   roll back in BRAT, then fix.
