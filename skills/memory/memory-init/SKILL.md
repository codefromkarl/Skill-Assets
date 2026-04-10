---
name: memory-init
description: "Initialize project memory via ContextWeaver hub. Scans project structure, reads key docs, registers project and saves module memories. Use on first session or when project structure changes. Delegates to project-memory-hub workflow."
allowed-tools:
  - Read
  - Glob
  - Grep
  - Bash
  - "mcp__plugin_oh-my-claudecode_t__notepad_write_priority"
  - "mcp__plugin_oh-my-claudecode_t__notepad_write_working"
---

# /memory:init — Initialize Project Memory (via ContextWeaver)

Shortcut for `project-memory-hub` Phase 1+3: 扫描项目 → 注册 ContextWeaver → 写入模块记忆。

**主存储：ContextWeaver Hub**。不使用 OMC `project_memory_write`。

## Execution Steps

### 1. Scan Project Structure

```
1. List root directory, identify project type
2. Read README.md and key entry docs
3. Explore key subdirectories to understand system decomposition
4. Identify 2-5 major subsystems/modules
```

### 2. Check ContextWeaver Registration

```bash
# Check if project already registered
contextweaver hub:list-projects

# If not registered:
contextweaver hub:register-project <id> "<name>" <path>
```

### 3. Save Module Memories to ContextWeaver Hub

For each identified subsystem, save a structured memory:

```bash
contextweaver hub:save-memory <project-id> "<module-name>" \
  --desc "<responsibility + key classes/concepts>" \
  --dir "<source-directories>" \
  --files "<key-files>" \
  --type shared
```

Typical modules to save:
- `project-overview`: Tech stack, project goal, directory structure
- Per subsystem: combat, campaign, content-loading, etc.
- Migration status (if applicable)

### 4. Write OMC Notepad (Supplementary Only)

Only write the priority context (one-line summary, <500 chars) so it auto-loads at session start:

```
notepad_write_priority: "<concise project summary>"
notepad_write_working: "项目记忆已初始化到 ContextWeaver Hub, <N> 条记忆"
```

### 5. Verify & Report

```bash
# Verify searchability
contextweaver hub:fts "<project-keyword>"
contextweaver hub:stats
```

Output summary table:
- ContextWeaver project ID
- Number of memories saved (with names)
- Verification: FTS search hit count

## Principles

- **ContextWeaver is primary**: All structured module knowledge goes there
- **OMC notepad is secondary**: Only priority context + working notes
- **No OMC project_memory_write**: Don't duplicate data across two systems
- **Idempotent**: Re-running refreshes without duplicating
