#!/bin/bash

# PreToolUse(Edit|Write) hook: prisma/migrations 配下の既存ファイルの改変を拒否する。
# 適用済みマイグレーションを書き換えると Prisma の checksum 検証が壊れ、適用済み環境と履歴が食い違う。
# スキーマ変更は prisma migrate dev による新規マイグレーションとして追加する。

set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[ -n "$file" ] || exit 0

if [[ "$file" == */prisma/migrations/* ]] && [ -f "$file" ]; then
  cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "prisma/migrations 配下の既存ファイルは編集禁止。適用済みマイグレーションを書き換えると checksum 検証が壊れる。スキーマ変更は prisma/schema.prisma を編集し、prisma migrate dev で新規マイグレーションとして追加すること。"
  }
}
EOF
fi

exit 0
