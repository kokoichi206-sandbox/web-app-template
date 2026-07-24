#!/bin/bash

# PostToolUse(Edit|Write) hook: 編集したファイルを Prettier で整形し、CI の format:check を機械的に通す。
# 対象判定は Prettier に委ねる（--ignore-unknown と .prettierignore が非対象を除外する）。
# 構文が壊れたファイルは Prettier が exit 2 を返し、stderr がそのまま Claude へのフィードバックになるため、
# エラーを自前で握りつぶさない。

set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[ -n "$file" ] && [ -f "$file" ] || exit 0

# プロジェクト外のファイル（scratchpad 等）は整形対象外。
case "$file" in
  "$CLAUDE_PROJECT_DIR"/*) ;;
  *) exit 0 ;;
esac

cd "$CLAUDE_PROJECT_DIR" || exit 0

if [ ! -x node_modules/.bin/prettier ]; then
  echo "prettier が未導入のため自動整形をスキップした。pnpm install を実行すること。" >&2
  exit 1
fi

exec node_modules/.bin/prettier --write --ignore-unknown --log-level warn "$file"
