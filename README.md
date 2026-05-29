<p align="center">
  <a href="/README.md">中文</a> · <a href="/en/README.md">English</a>
</p>

# ⏱ Claude Code 轮次耗时统计 Hook

> **每一次提问，都看得见时间。**
> 自动统计 Claude Code 从「提交提示词」到「任务完成」的每轮总耗时，让你的工作效率一目了然。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](/LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-Hooks-purple)](https://claude.ai)

---

## 📸 效果预览

安装后，每次 Claude Code 完成一个任务，你会**自动看到**这样一条消息：

```
本轮任务总耗时：12.35秒（从提示词提交到主任务完成）
```

或者对于长时间任务：

```
本轮任务总耗时：3分45.23秒（从提示词提交到主任务完成）
```

无需任何手动操作，安装即生效。

---

## ✨ 功能特性

| 特性 | 说明 |
|------|------|
| **⏱ 自动计时** | 从你按下回车提交提示词开始计时，任务结束自动汇报 |
| **📊 精准到毫秒** | 精确到百分之一秒，长任务自动转为 `X分Y秒` 格式 |
| **🔒 会话隔离** | 基于 `session_id` 隔离，多轮任务互不干扰 |
| **🪶 零依赖** | 纯 Bash + Python 3 实现，无需安装任何第三方包 |
| **🪄 即装即用** | 安装后自动生效，无需配置、无需学习 |

---

## 🚀 快速安装

### 方式一：一行命令安装（推荐）

在你的 **Claude Code 项目根目录**下运行：

```bash
curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/install.sh | bash
```

> 要求：`curl`、`python3` 可用。

### 方式二：成品提示词 → 让 Claude Code 自己装

复制下面的提示词，粘贴到你的 Claude Code 中，它**会自动帮你完成安装**：

> **提示词：**
>
> ```
> 请帮我安装 timer hooks（Claude Code 轮次耗时统计插件）。
>
> 这是一个 Claude Code Hook，功能是自动统计每次任务的耗时。
>
> 安装步骤如下：
> 1. 下载脚本 https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/hooks/timer 保存到 .claude/hooks/timer
> 2. 给 timer 脚本添加可执行权限
> 3. 确保 .claude/settings.json 中存在以下钩子注册：
>    - UserPromptSubmit → 触发 timer 脚本（记录开始时间）
>    - Stop → 触发 timer 脚本（计算并显示耗时）
> 4. 创建 .claude/timer 目录（用于存放计时数据）
> 5. 验证 timer 脚本可独立运行
>
> settings.json 中 hooks 的配置格式如下：
> {
>   "hooks": {
>     "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/timer" }] }],
>     "Stop": [{ "hooks": [{ "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/timer" }] }]
>   }
> }
>
> 请直接执行安装，完成后告诉我是否成功。
> ```

**这就是「复制一行 → 粘贴 → 回车」的零门槛安装方式。**

### 方式三：手动安装

1. **下载 hook 脚本**

```bash
curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/hooks/timer -o .claude/hooks/timer
chmod +x .claude/hooks/timer
```

2. **配置 settings.json**

在 `.claude/settings.json` 中注册 hook：

```json
{
  "hooks": {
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
}
```

3. **创建计时数据目录**

```bash
mkdir -p .claude/timer
```

✅ 安装完成！无需重启，Claude Code 下一轮任务就会自动显示耗时。

---

## 🎯 使用方法

**安装即用，零操作。**

| 你的行为 | Hook 反应 |
|---------|----------|
| 输入提示词并回车 | 自动记录开始时间（文件：`.claude/timer/<session_id>.start`） |
| Claude Code 执行任务 | 静默等待，无干扰 |
| 任务完成 | 自动计算耗时并以系统消息展示在界面上 |

---

## ⚙️ 工作原理

```
你提交提示词
    │
    ▼
[UserPromptSubmit 事件触发]
    │
    ▼
timer hook 记录当前时间 → .claude/timer/<session_id>.start
    │
    ▼
┌─────────────────────────────────────┐
│    Claude Code 执行任务（N 轮工具调用）│
└─────────────────────────────────────┘
    │
    ▼
[Stop 事件触发]
    │
    ▼
timer hook 读取 .start 文件 → 计算差值 → 删除 .start 文件
    │
    ▼
显示 "本轮任务总耗时：XX秒（从提示词提交到主任务完成）"
```

### 技术细节

- 脚本主体为 **Bash + 嵌入式 Python**，一行 `exec python3 << 'PYEOF'` 完成语言切换
- 计时数据存储在 **`.claude/timer/`** 目录下，以 `session_id` 为文件名，天然支持多会话并行
- 通过 `{"systemMessage": "..."}` 格式返回消息给 Claude Code，显示在对话界面上
- `Stop` 事件处理完后自动删除 `.start` 文件，保证一次性语义，不会重复计时

---

## 🧪 运行测试

```bash
# 下载测试文件（如果已克隆仓库则直接运行）
curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/tests/timer_hook_test.sh | bash
```

> 要求：`bash`、`python3` 可用。

---

## 🗑️ 卸载

删除相关文件即可：

```bash
rm -f .claude/hooks/timer
rm -rf .claude/timer
# 可选：从 .claude/settings.json 中移除 UserPromptSubmit 和 Stop 配置
```

---

## 📂 仓库结构

```
timer-hooks-for-claude-code/
├── README.md              # 中文说明（本文件）
├── en/
│   └── README.md          # English documentation
├── install.sh             # 一键安装脚本
├── hooks/
│   └── timer              # ⏱ 核心 hook 脚本（可执行）
└── tests/
    ├── timer_hook_test.sh      # Hook 功能测试
    └── settings_hooks_test.sh  # Hook 配置验证测试
```

---

## 📄 许可证

[MIT](/LICENSE) © yxthu27

---

**如果这个项目对你有帮助，欢迎 ⭐ Star 支持！**
