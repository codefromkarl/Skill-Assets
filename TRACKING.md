# Skills 跟踪文档

## 变更日志

### 2026-03-07
- ✅ 初始化仓库
- ✅ 创建同步脚本（sync-skills-simple.sh）
- ✅ 创建索引生成器（generate-index.py）
- ✅ 同步 4 个 Claude skills
  - agent-browser
  - command-guide
  - desktop-control-linux-x11
  - frontend-debugging
- ✅ 生成 SKILLS_INDEX.md
- ✅ 创建 README.md 和 .gitignore

## 待办事项

- [ ] 添加 Codex skills 支持
- [ ] 创建 skills 使用统计
- [ ] 添加 skills 依赖关系图
- [ ] 创建 skills 测试框架
- [ ] 添加 CI/CD 自动同步

## Skills 分类

### 自动化工具
- **agent-browser**: 浏览器自动化
- **desktop-control-linux-x11**: 桌面控制

### 开发辅助
- **command-guide**: 命令指南
- **frontend-debugging**: 前端调试

### 计划添加
- 后端开发 skills
- 测试自动化 skills
- 部署运维 skills

## 使用频率统计

| Skill | 使用次数 | 最后使用 |
|-------|---------|---------|
| agent-browser | - | - |
| command-guide | - | - |
| desktop-control-linux-x11 | - | - |
| frontend-debugging | - | - |

*注：统计功能待实现*

## 贡献指南

### 添加新 Skill

1. 在 `~/.claude/skills/` 创建新目录
2. 添加 `SKILL.md` 文件（必须包含 frontmatter）
3. 运行 `./sync-skills-simple.sh` 同步
4. 提交到 Git

### Skill 文件结构

```
skill-name/
├── SKILL.md              # 主文档（必需）
├── references/           # 参考文档
├── templates/            # 模板文件
└── examples/             # 示例代码
```

### SKILL.md 格式

```markdown
---
name: skill-name
description: 简短描述
allowed-tools: Bash(*), Read, Write
---

# Skill 名称

## 功能说明

...

## 使用方法

...
```

## 技术栈

- **Shell**: Bash 脚本用于同步
- **Python**: 索引生成和数据处理
- **Git**: 版本控制
- **Markdown**: 文档格式

## 相关资源

- [Claude Code 文档](https://docs.anthropic.com/claude/docs)
- [Skills 开发指南](https://github.com/anthropics/claude-code)
