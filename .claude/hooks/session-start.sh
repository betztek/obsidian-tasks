#!/usr/bin/env bash
# SessionStart hook: install dependencies so tests run before the first prompt.
# Idempotent: skips the install when yarn.lock hasn't changed since the last one.
set -euo pipefail
cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"

stamp=node_modules/.jb-lock.sha
want="$(sha256sum yarn.lock | cut -d' ' -f1)"
if [ ! -f "$stamp" ] || [ "$(cat "$stamp")" != "$want" ]; then
  echo "session-start: yarn install --frozen-lockfile"
  yarn install --frozen-lockfile --silent --non-interactive
  echo "$want" > "$stamp"
fi
echo "session-start: ok (node $(node -v), manifest $(node -p "require('./manifest.json').version"))"
