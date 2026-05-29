#!/usr/bin/env bash
#===============================================================================
# 测试：验证 settings.json 中使用的 hook 事件名称是否合法
#
# 用法：./tests/settings_hooks_test.sh
# 要求：jq 可用
#===============================================================================

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SETTINGS="$ROOT_DIR/.claude/settings.json"

# Claude Code 所有合法 hook 事件
valid_events='[
  "PreToolUse",
  "PostToolUse",
  "PostToolUseFailure",
  "Notification",
  "UserPromptSubmit",
  "SessionStart",
  "SessionEnd",
  "Stop",
  "SubagentStart",
  "SubagentStop",
  "PreCompact",
  "PermissionRequest"
]'

if [ ! -f "$SETTINGS" ]; then
  echo "[SKIP] settings.json 不存在，跳过测试"
  exit 0
fi

if ! command -v jq &>/dev/null; then
  echo "[SKIP] 需要 jq，跳过测试"
  exit 0
fi

invalid_events=$(jq -r --argjson valid "$valid_events" '
  .hooks
  | keys[]
  | select(. as $event | $valid | index($event) | not)
' "$SETTINGS")

if [ -n "$invalid_events" ]; then
  echo "[FAIL] 检测到无效 hook 事件名称:"
  echo "$invalid_events"
  exit 1
fi

echo "[PASS] 所有 hook 事件名称均合法"
