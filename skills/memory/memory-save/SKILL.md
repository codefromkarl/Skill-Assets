---
name: memory-save
description: "Save module knowledge to ContextWeaver hub after development. Extracts stable conclusions about a module and writes to ContextWeaver. Delegates to project-memory-hub Phase 3 workflow."
allowed-tools:
  - Read
  - Glob
  - Grep
  - Bash
  - "mcp__plugin_oh-my-claudecode_t__notepad_write_working"
---

# /memory:save — Save Module Memory (via ContextWeaver)

Shortcut for `project-memory-hub` Phase 3: 开发后回写稳定模块知识。

**主存储：ContextWeaver Hub**。不使用 OMC `project_memory_write`。

## What Gets Saved

Only **stable, verified knowledge**:

- ✅ Module responsibility and boundaries
- ✅ Key files, exports, imports
- ✅ API endpoints / data flow
- ✅ Design patterns and conventions
- ✅ Dependency relationships

Do NOT record:

- ❌ Temporary / experimental code
- ❌ Unverified guesses
- ❌ Style-only changes
- ❌ One-off debug conclusions

## Execution Steps

### 1. Identify What to Save

Ask the user or infer from context:
- Which module was just developed/modified?
- What files were changed?
- What is the stable conclusion to record?

If the user provides a module name as argument (e.g. `/memory:save combat-weapon-system`), use that directly.

### 2. Extract Module Information

Read the relevant files and extract:

| Field | Source |
|-------|--------|
| name | Module/class name |
| desc | Responsibility (1-2 sentences) |
| dir | Source directory |
| files | Key file paths (comma-separated) |

### 3. Save to ContextWeaver Hub

```bash
contextweaver hub:save-memory <project> "<module-name>" \
  --desc "<responsibility>" \
  --dir "<source-dir>" \
  --files "<key-files>" \
  --type shared
```

### 4. Verify

```bash
contextweaver memory:find "<module-name>"
```

### 5. Log to Working Memory

```
notepad_write_working: "已保存模块记忆到 ContextWeaver: <module-name>"
```

### 6. Confirm

Output what was saved: module name, desc, files, and verification result.

## Usage

```
/memory:save                          # Save current work context
/memory:save combat-weapon-system     # Save specific module
```

Trigger phrases: "save memory", "开发完成记录", "remember this"
