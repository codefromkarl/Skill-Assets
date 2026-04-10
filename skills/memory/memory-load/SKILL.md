---
name: memory-load
description: "Load project memory from ContextWeaver hub before analysis. Retrieves existing module knowledge and project context. Delegates to project-memory-hub Phase 1 workflow."
allowed-tools:
  - Read
  - Glob
  - Bash
  - "mcp__plugin_oh-my-claudecode_t__notepad_read"
---

# /memory:load — Load Project Memory (via ContextWeaver)

Shortcut for `project-memory-hub` Phase 1: 分析前加载已有项目记忆。

**主存储：ContextWeaver Hub**。OMC notepad 仅读取辅助信息。

## Execution Steps

### 1. Read OMC Notepad (Quick Context)

```
notepad_read(section="all")
```

Extract: priority context + working memory + manual notes.

### 2. Read ContextWeaver Hub (Primary)

```bash
# Verify project registration
contextweaver hub:list-projects

# Search for specific module (if arg provided, e.g. /memory:load combat)
contextweaver hub:fts "<query>"
contextweaver memory:find "<query>"

# Full text search across all memories
contextweaver hub:fts ""
```

If no specific query: list all memories for the current project.

### 3. Synthesize and Present

Output structured summary:

```
## Project Memory

### Priority Context
<from notepad priority>

### ContextWeaver Hub Memories
1. <memory-name>: <desc>
   - dir: <dir>
   - files: <files>
2. ...

### Working Notes
<from notepad working>

### Gaps / Needs Verification
- <anything outdated or uncertain>
```

### 4. Cross-Validate (Optional)

If requested:
- Spot-check 2-3 key files against memory claims
- Flag mismatches
- Suggest updates via `/memory:save`

## Usage

```
/memory:load              # Load all project memory
/memory:load combat       # Search specific module context
```

Trigger phrases: "load memory", "项目分析前", "先看项目记忆", "读取项目记忆"
