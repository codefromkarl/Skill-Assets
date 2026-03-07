# Skills 资产仓库

这个仓库用于跟踪和管理 Claude Code 和 Codex 使用的 skills。

## 📋 目录结构

```
Skill-Assets/
├── README.md                 # 本文档
├── SKILLS_INDEX.md          # Skills 索引（自动生成）
├── sync-skills-simple.sh    # 同步脚本（推荐）
├── sync-skills.sh           # 同步脚本（备用）
├── generate-index.py        # 索引生成器
├── .gitignore               # Git 忽略规则
├── claude-skills/           # Claude skills 副本
│   ├── agent-browser/       # 浏览器自动化
│   ├── command-guide/       # 命令指南
│   ├── desktop-control-linux-x11/  # Linux 桌面控制
│   └── frontend-debugging/  # 前端调试
└── codex-skills/            # Codex skills 副本（待添加）
```

## 🚀 快速开始

### 同步 Skills

```bash
# 推荐使用简化版脚本
./sync-skills-simple.sh

# 或使用原始脚本
./sync-skills.sh
```

同步操作会：
1. 从 `~/.claude/skills/` 同步 Claude skills
2. 从 `~/.config/codex/skills/` 同步 Codex skills（如果存在）
3. 自动生成/更新 `SKILLS_INDEX.md` 索引文件

### 查看索引

```bash
# 查看完整索引
cat SKILLS_INDEX.md

# 或在浏览器中查看
xdg-open SKILLS_INDEX.md
```

## 📊 当前统计

- **Claude Skills**: 4 个
  - agent-browser (11 文件)
  - command-guide (105 文件)
  - desktop-control-linux-x11 (4 文件)
  - frontend-debugging (1 文件)
- **Codex Skills**: 0 个
- **总文件数**: 121 个

## 📖 Skills 说明

### agent-browser
浏览器自动化 CLI 工具，用于网页导航、表单填写、截图、数据提取等任务。

### command-guide
Claude Code Workflow 命令指南，包含 78 个命令的文档和使用示例。

### desktop-control-linux-x11
Linux/X11 桌面控制工具，支持鼠标键盘控制、截图反馈等功能。

### frontend-debugging
系统化的 CSS/前端问题诊断和修复流程。

## 🔧 维护指南

### 添加新 Skill

1. 在源目录创建 skill：
   ```bash
   mkdir -p ~/.claude/skills/my-new-skill
   ```

2. 创建 SKILL.md 文件（包含 frontmatter）

3. 运行同步脚本：
   ```bash
   ./sync-skills-simple.sh
   ```

### 更新索引

索引会在每次同步时自动更新。如果只想重新生成索引：

```bash
python3 generate-index.py
```

## 📂 Skills 来源

- **Claude Skills**: `~/.claude/skills/`
- **Codex Skills**: `~/.config/codex/skills/`

## 🕐 最后同步时间

查看 `SKILLS_INDEX.md` 文件头部的时间戳。

## 📝 版本控制

本仓库使用 Git 进行版本控制。建议定期提交更新：

```bash
git add -A
git commit -m "Update skills: $(date '+%Y-%m-%d')"
```
