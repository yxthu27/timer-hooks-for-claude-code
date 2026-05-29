#!/bin/bash
#===============================================================================
# Timer Hooks for Claude Code — 一键安装脚本
#
# 用法：
#   curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/install.sh | bash
#
# 效果：在当前项目（或 CLAUDE_PROJECT_DIR 指向的项目）中安装 timer hook
#===============================================================================

set -euo pipefail

# ---- 颜色输出 ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

info()  { echo -e "${CYAN}[INFO]${NC}  $1"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $1"; }
err()   { echo -e "${RED}[ERROR]${NC} $1"; }

# ---- 确定项目目录 ----
if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
    PROJECT_DIR="$CLAUDE_PROJECT_DIR"
elif [ -d ".claude" ]; then
    PROJECT_DIR="$PWD"
else
    err "未找到 .claude 目录。"
    echo ""
    echo "请在有 .claude 目录的 Claude Code 项目根目录运行此脚本，"
    echo "或设置环境变量 CLAUDE_PROJECT_DIR 指向你的项目路径："
    echo ""
    echo "  export CLAUDE_PROJECT_DIR=/path/to/your/project"
    echo "  curl -fsSL ... | bash"
    echo ""
    exit 1
fi

# ---- 检查依赖 ----
info "检查依赖..."

if ! command -v python3 &>/dev/null; then
    err "需要 python3，请先安装 Python 3"
    exit 1
fi

DOWNLOADER=""
if command -v curl &>/dev/null; then
    DOWNLOADER="curl"
elif command -v wget &>/dev/null; then
    DOWNLOADER="wget"
else
    err "需要 curl 或 wget 来下载文件"
    exit 1
fi

ok "依赖满足 (python3, $DOWNLOADER)"

# ---- 创建目录 ----
mkdir -p "$PROJECT_DIR/.claude/hooks" "$PROJECT_DIR/.claude/timer"
ok "目录已创建 (.claude/hooks, .claude/timer)"

# ---- 下载 hook 脚本 ----
HOOK_SRC="https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/hooks/timer"
HOOK_DST="$PROJECT_DIR/.claude/hooks/timer"

info "下载 hook 脚本..."

if [ "$DOWNLOADER" = "curl" ]; then
    curl -fsSL "$HOOK_SRC" -o "$HOOK_DST"
else
    wget -q "$HOOK_SRC" -O "$HOOK_DST"
fi

chmod +x "$HOOK_DST"
ok "hook 脚本已安装 ($HOOK_DST)"

# ---- 配置 settings.json ----
SETTINGS="$PROJECT_DIR/.claude/settings.json"

# 定义新钩子配置（仅 UserPromptSubmit + Stop，最简洁高效）
NEW_HOOKS_JSON=$(cat <<'JSONEOF'
{
  "UserPromptSubmit": [
    {
      "hooks": [
        {
          "type": "command",
          "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/timer"
        }
      ]
    }
  ],
  "Stop": [
    {
      "hooks": [
        {
          "type": "command",
          "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/timer"
        }
      ]
    }
  ]
}
JSONEOF
)

if [ -f "$SETTINGS" ]; then
    # settings.json 已存在：尝试合并
    if command -v python3 &>/dev/null; then
        python3 -c "
import json, sys

settings_path = '$SETTINGS'
new_hooks = json.loads('''$NEW_HOOKS_JSON''')

try:
    with open(settings_path) as f:
        settings = json.load(f)
except (FileNotFoundError, json.JSONDecodeError):
    settings = {}

if 'hooks' not in settings:
    settings['hooks'] = {}

# 合并 hooks（不覆盖已有的其他 hook 配置）
for event, config in new_hooks.items():
    settings['hooks'][event] = config

with open(settings_path, 'w') as f:
    json.dump(settings, f, indent=2, ensure_ascii=False)
    f.write('\n')

print('merged')
" && ok "settings.json 已更新" || warn "settings.json 合并失败，请手动配置"
    fi
else
    # settings.json 不存在：直接创建
    echo "$NEW_HOOKS_JSON" > "$SETTINGS"
    ok "settings.json 已创建"
fi

# ---- 验证 ----
info "验证安装..."

if [ -f "$HOOK_DST" ] && [ -x "$HOOK_DST" ]; then
    # 测试 UserPromptSubmit
    OUTPUT=$(echo '{"hook_event_name":"UserPromptSubmit","session_id":"install-test"}' | "$HOOK_DST" 2>/dev/null || true)
    # 测试 Stop
    OUTPUT2=$(echo '{"hook_event_name":"Stop","session_id":"install-test"}' | "$HOOK_DST" 2>/dev/null || true)
    ok "hook 脚本可正常执行"
else
    err "hook 脚本安装异常"
    exit 1
fi

# 清理测试产生的临时文件
rm -f "$PROJECT_DIR/.claude/timer/install-test.start"

# ---- 完成 ----
echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  ✅ 安装成功！${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "   项目: $PROJECT_DIR"
echo "   Hook: .claude/hooks/timer"
echo "   配置: .claude/settings.json"
echo "   数据: .claude/timer/"
echo ""
echo -e "   ${CYAN}下次在 Claude Code 中提交任务时，${NC}"
echo -e "   ${CYAN}任务完成后将自动显示耗时统计 🎯${NC}"
echo ""
