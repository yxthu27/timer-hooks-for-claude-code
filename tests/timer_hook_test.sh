#!/usr/bin/env bash
#===============================================================================
# 测试：验证 timer hook 的基本功能
#
# 测试场景：
#   1. UserPromptSubmit → Stop：正确计算耗时
#   2. 不配对的 Stop：不产生错误
#   3. 无关事件（PostToolUse）：静默处理
#
# 用法：./tests/timer_hook_test.sh
#===============================================================================

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
HOOK="$ROOT_DIR/.claude/hooks/timer"

if [ ! -f "$HOOK" ]; then
  # 从 hooks/ 目录查找
  HOOK="$ROOT_DIR/hooks/timer"
fi

if [ ! -f "$HOOK" ]; then
  echo "[FAIL] 找不到 timer hook 脚本"
  exit 1
fi

if [ ! -x "$HOOK" ]; then
  chmod +x "$HOOK"
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# 模拟项目目录结构
mkdir -p "$TMP_DIR/.claude/timer"

# 发送 hook 事件的辅助函数
send_hook() {
  local event=$1
  echo "{\"hook_event_name\": \"$event\", \"cwd\": \"$TMP_DIR\", \"session_id\": \"test-session\", \"transcript_path\": \"$TMP_DIR/.claude/transcript.jsonl\"}" \
    | CLAUDE_PROJECT_DIR="$TMP_DIR" "$HOOK" 2>/dev/null || true
}

echo "=== Timer Hook 功能测试 ==="
echo ""

# ---- 测试 1：UserPromptSubmit 应正常执行（无输出） ----
echo "[Test 1] UserPromptSubmit → 开始计时..."
send_hook "UserPromptSubmit"

# 验证 .start 文件是否已创建
START_FILE="$TMP_DIR/.claude/timer/test-session.start"
if [ -f "$START_FILE" ]; then
  echo "  [PASS] 开始文件已创建"
else
  echo "  [FAIL] 开始文件未创建"
  exit 1
fi
echo ""

# ---- 测试 2：Sleep 后 Stop 应输出耗时 ----
echo "[Test 2] 等待 1 秒后 Stop → 应输出耗时..."
sleep 1
OUTPUT=$(send_hook "Stop")

if echo "$OUTPUT" | python3 -c "
import sys, json
try:
    data = json.loads(sys.stdin.read().strip())
    msg = data.get('systemMessage', '')
    assert '耗时' in msg, f'消息中缺少\"耗时\": {msg}'
    print(f'  [PASS] {msg}')
except Exception as e:
    print(f'  [FAIL] {e}')
    sys.exit(1)
"; then
  :
else
  exit 1
fi

# 验证 .start 文件已被删除
if [ ! -f "$START_FILE" ]; then
  echo "  [PASS] 开始文件已自动清理"
else
  echo "  [FAIL] 开始文件未清理"
  exit 1
fi
echo ""

# ---- 测试 3：未配对的 Stop（没有对应的 UserPromptSubmit） ----
echo "[Test 3] 未配对的 Stop → 应静默返回 {}..."
OUTPUT=$(send_hook "Stop")
if [ "$OUTPUT" = "{}" ]; then
  echo "  [PASS] 返回了空对象"
else
  echo "  [FAIL] 预期 {}，实际: $OUTPUT"
  exit 1
fi
echo ""

# ---- 测试 4：无关事件（如 PostToolUse）----
echo "[Test 4] 无关事件 PostToolUse → 应静默返回 {}..."
OUTPUT=$(send_hook "PostToolUse")
if [ "$OUTPUT" = "{}" ]; then
  echo "  [PASS] 返回了空对象"
else
  echo "  [FAIL] 预期 {}，实际: $OUTPUT"
  exit 1
fi
echo ""

# ---- 测试 5：无 session_id 应安全退出 ----
echo "[Test 5] 无 session_id → 应静默返回 {}..."
OUTPUT=$(echo '{"hook_event_name":"UserPromptSubmit"}' | CLAUDE_PROJECT_DIR="$TMP_DIR" "$HOOK" 2>/dev/null || true)
if [ "$OUTPUT" = "{}" ]; then
  echo "  [PASS] 返回了空对象"
else
  echo "  [FAIL] 预期 {}，实际: $OUTPUT"
  exit 1
fi
echo ""

echo "=== 所有测试通过! ==="
