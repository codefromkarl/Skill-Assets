# Skills 资产仓库

统一管理所有 AI 助手使用的 skills。

## 📋 目录结构

```
Skill-Assets/
├── README.md                 # 本文档
├── SKILLS_INDEX.md          # Skills 索引（自动生成）
├── sync-skills.sh           # 同步脚本
├── generate-index.py        # 索引生成器
├── .gitignore               # Git 忽略规则
└── skills/                  # 所有 skills
    ├── agent-browser/       # 浏览器自动化
    ├── command-guide/       # 命令指南
    ├── desktop-control-linux-x11/  # Linux 桌面控制
    └── frontend-debugging/  # 前端调试
```

## 🚀 快速开始

### 同步 Skills

```bash
./sync-skills.sh
```

同步操作会：
1. 从多个源目录同步 skills：
   - `~/.claude/skills/`
   - `~/.config/codex/skills/`
   - `~/.config/claude-code/skills/`
2. 自动生成/更新 `SKILLS_INDEX.md` 索引文件

### 查看索引

```bash
cat SKILLS_INDEX.md
```

## 📊 当前统计

- **Skills 总数**: 4 个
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
   ./sync-skills.sh
   ```

### 更新索引

索引会在每次同步时自动更新。如果只想重新生成索引：

```bash
python3 generate-index.py
```

## 📂 Skills 来源

- `~/.claude/skills/`
- `~/.config/codex/skills/`
- `~/.config/claude-code/skills/`

## 🕐 最后同步时间

查看 `SKILLS_INDEX.md` 文件头部的时间戳。

## 📝 版本控制

本仓库使用 Git 进行版本控制。建议定期提交更新：

```bash
git add -A
git commit -m "Update skills: $(date '+%Y-%m-%d')"
```
