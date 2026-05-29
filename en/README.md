<p align="center">
  <a href="/README.md">中文</a> · <a href="/en/README.md">English</a>
</p>

# ⏱ Claude Code Round Timer Hook

> **Every prompt. Measured.**
> Automatically tracks the total elapsed time of each Claude Code round — from the moment you hit Enter to the moment the task completes.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](/LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-Hooks-purple)](https://claude.ai)

---

## 📸 Preview

Once installed, every time Claude Code finishes a task, you'll **automatically see** a message like this:

```
Total time: 12.35s (from prompt submission to task completion)
```

For long-running tasks:

```
Total time: 3min 45.23s (from prompt submission to task completion)
```

Zero manual work — install once, it just works.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| **⏱ Auto-timing** | Starts timing when you submit a prompt, reports when the task ends |
| **📊 Millisecond precision** | Accurate to 0.01s; auto-formats to `Xmin Y.ZZs` for long tasks |
| **🔒 Session isolation** | Uses `session_id` to keep multiple rounds independent |
| **🪶 Zero dependencies** | Pure Bash + Python 3 — no npm, pip, or third-party packages |
| **🪄 Install & forget** | Works immediately after installation, no config needed |

---

## 🚀 Quick Install

### Option 1: One-line Installation (Recommended)

Run this in your **Claude Code project root**:

```bash
curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/install.sh | bash
```

> Requires: `curl` and `python3`.

### Option 2: Ready-made Prompt → Let Claude Code Install Itself

Copy the prompt below and paste it into your Claude Code — it will **install everything automatically**:

> **Prompt:**
>
> ```
> Please install the timer hooks plugin for Claude Code,
> which automatically measures how long each task takes.
>
> Installation steps:
> 1. Download https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/hooks/timer and save it as .claude/hooks/timer
> 2. Make it executable (chmod +x)
> 3. Register it in .claude/settings.json for events:
>    - UserPromptSubmit → timer script (record start time)
>    - Stop → timer script (calculate and display duration)
> 4. Create the .claude/timer/ directory
> 5. Verify the timer script can run independently
>
> The settings.json hook config should look like:
> {
>   "hooks": {
>     "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/timer" }] }],
>     "Stop": [{ "hooks": [{ "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/timer" }] }]
>   }
> }
>
> Please proceed with the installation directly.
> ```

**That's it — copy, paste, done.**

### Option 3: Manual Installation

1. **Download the hook script**

```bash
curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/hooks/timer -o .claude/hooks/timer
chmod +x .claude/hooks/timer
```

2. **Configure settings.json**

Add the following to your `.claude/settings.json`:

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

3. **Create the timer data directory**

```bash
mkdir -p .claude/timer
```

✅ Done! No restart needed — the next Claude Code task will show elapsed time automatically.

---

## 🎯 Usage

**Install and forget — zero actions required.**

| You do this | Hook does this |
|-------------|----------------|
| Type a prompt and hit Enter | Records the start time (`.claude/timer/<session_id>.start`) |
| Claude Code executes the task | Waits silently, no interference |
| Task completes | Calculates elapsed time and displays it as a system message |

---

## ⚙️ How It Works

```
You submit a prompt
    │
    ▼
[UserPromptSubmit event fires]
    │
    ▼
Timer hook writes current time → .claude/timer/<session_id>.start
    │
    ▼
┌──────────────────────────────────────────┐
│    Claude Code runs the task (N tool calls)│
└──────────────────────────────────────────┘
    │
    ▼
[Stop event fires]
    │
    ▼
Timer hook reads .start file → calculates delta → deletes .start file
    │
    ▼
Displays "Total time: XXs (from prompt submission to task completion)"
```

### Technical Details

- The script uses **Bash + embedded Python** — `exec python3 << 'PYEOF'` switches languages in one line
- Timing data is stored under **`.claude/timer/`**, keyed by `session_id`, supporting parallel sessions naturally
- Results are returned to Claude Code via `{"systemMessage": "..."}`, displayed in the conversation UI
- The `.start` file is automatically deleted after `Stop` processing, ensuring one-shot semantics with no double-counting

---

## 🧪 Run Tests

```bash
# Download and run the test (or run locally if the repo is cloned)
curl -fsSL https://raw.githubusercontent.com/yxthu27/timer-hooks-for-claude-code/main/tests/timer_hook_test.sh | bash
```

> Requires: `bash` and `python3`.

---

## 🗑️ Uninstall

Simply delete the relevant files:

```bash
rm -f .claude/hooks/timer
rm -rf .claude/timer
# Optional: remove the UserPromptSubmit and Stop entries from .claude/settings.json
```

---

## 📂 Repository Structure

```
timer-hooks-for-claude-code/
├── README.md              # Chinese documentation
├── en/
│   └── README.md          # English documentation (this file)
├── install.sh             # One-line install script
├── hooks/
│   └── timer              # ⏱ Core hook script (executable)
└── tests/
    ├── timer_hook_test.sh      # Hook functionality tests
    └── settings_hooks_test.sh  # Hook config validation tests
```

---

## 📄 License

[MIT](/LICENSE) © yxthu27

---

**If you find this project useful, feel free to ⭐ Star it!**
