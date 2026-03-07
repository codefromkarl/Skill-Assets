#!/bin/bash

# Skills 同步脚本
# 用途：从系统目录同步 skills 到本仓库，并生成索引

set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_SKILLS_SRC="$HOME/.claude/skills"
CODEX_SKILLS_SRC="$HOME/.config/codex/skills"
CLAUDE_SKILLS_DEST="$REPO_ROOT/claude-skills"
CODEX_SKILLS_DEST="$REPO_ROOT/codex-skills"
INDEX_FILE="$REPO_ROOT/SKILLS_INDEX.md"

echo "=== Skills 同步开始 ==="
echo "仓库路径: $REPO_ROOT"
echo ""

# 创建目标目录
mkdir -p "$CLAUDE_SKILLS_DEST"
mkdir -p "$CODEX_SKILLS_DEST"

# 同步 Claude skills
echo "同步 Claude skills..."
if [ -d "$CLAUDE_SKILLS_SRC" ]; then
    rsync -av --delete \
        --exclude='.omc' \
        --exclude='node_modules' \
        --exclude='.git' \
        "$CLAUDE_SKILLS_SRC/" "$CLAUDE_SKILLS_DEST/"
    echo "✓ Claude skills 同步完成"
else
    echo "⚠ Claude skills 目录不存在: $CLAUDE_SKILLS_SRC"
fi

# 同步 Codex skills
echo ""
echo "同步 Codex skills..."
if [ -d "$CODEX_SKILLS_SRC" ]; then
    rsync -av --delete \
        --exclude='node_modules' \
        --exclude='.git' \
        "$CODEX_SKILLS_SRC/" "$CODEX_SKILLS_DEST/"
    echo "✓ Codex skills 同步完成"
else
    echo "⚠ Codex skills 目录不存在: $CODEX_SKILLS_SRC"
fi

# 生成索引
echo ""
echo "生成索引文件..."
{
echo "# Skills 索引"
echo ""
echo "> 最后更新: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "## 概览"
echo ""
echo "本文档列出所有已同步的 skills，包括其描述、触发条件和主要功能。"
echo ""
echo "---"
echo ""
} > "$INDEX_FILE"

# 添加 Claude skills 到索引
echo "## Claude Skills" >> "$INDEX_FILE"
echo "" >> "$INDEX_FILE"

if [ -d "$CLAUDE_SKILLS_DEST" ]; then
    skill_count=0
    for skill_dir in "$CLAUDE_SKILLS_DEST"/*; do
        if [ -d "$skill_dir" ]; then
            skill_name=$(basename "$skill_dir")
            skill_file="$skill_dir/SKILL.md"

            if [ -f "$skill_file" ]; then
                ((skill_count++))
                echo "### $skill_count. $skill_name" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"

                # 提取 frontmatter 中的 description
                description=$(awk '/^---$/,/^---$/{if(!/^---$/){print}}' "$skill_file" | grep "^description:" | sed 's/^description: *//')

                if [ -n "$description" ]; then
                    echo "**描述**: $description" >> "$INDEX_FILE"
                else
                    echo "**描述**: 无描述" >> "$INDEX_FILE"
                fi

                echo "" >> "$INDEX_FILE"
                echo "**路径**: \`claude-skills/$skill_name/\`" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"

                # 统计文件数
                file_count=$(find "$skill_dir" -type f | wc -l)
                echo "**文件数**: $file_count" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"
                echo "---" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"
            fi
        fi
    done

    echo "✓ 已索引 $skill_count 个 Claude skills"
fi

# 添加 Codex skills 到索引
echo "" >> "$INDEX_FILE"
echo "## Codex Skills" >> "$INDEX_FILE"
echo "" >> "$INDEX_FILE"

if [ -d "$CODEX_SKILLS_DEST" ] && [ "$(ls -A "$CODEX_SKILLS_DEST" 2>/dev/null)" ]; then
    skill_count=0
    for skill_dir in "$CODEX_SKILLS_DEST"/*; do
        if [ -d "$skill_dir" ]; then
            skill_name=$(basename "$skill_dir")
            skill_file="$skill_dir/SKILL.md"

            if [ -f "$skill_file" ]; then
                ((skill_count++))
                echo "### $skill_count. $skill_name" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"

                description=$(awk '/^---$/,/^---$/{if(!/^---$/){print}}' "$skill_file" | grep "^description:" | sed 's/^description: *//')

                if [ -n "$description" ]; then
                    echo "**描述**: $description" >> "$INDEX_FILE"
                else
                    echo "**描述**: 无描述" >> "$INDEX_FILE"
                fi

                echo "" >> "$INDEX_FILE"
                echo "**路径**: \`codex-skills/$skill_name/\`" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"

                file_count=$(find "$skill_dir" -type f | wc -l)
                echo "**文件数**: $file_count" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"
                echo "---" >> "$INDEX_FILE"
                echo "" >> "$INDEX_FILE"
            fi
        fi
    done

    echo "✓ 已索引 $skill_count 个 Codex skills"
else
    echo "暂无 Codex skills" >> "$INDEX_FILE"
    echo "" >> "$INDEX_FILE"
fi

# 添加统计信息
echo "" >> "$INDEX_FILE"
echo "## 统计信息" >> "$INDEX_FILE"
echo "" >> "$INDEX_FILE"
echo "- **Claude Skills 总数**: $(find "$CLAUDE_SKILLS_DEST" -maxdepth 1 -type d | tail -n +2 | wc -l)" >> "$INDEX_FILE"
echo "- **Codex Skills 总数**: $(find "$CODEX_SKILLS_DEST" -maxdepth 1 -type d 2>/dev/null | tail -n +2 | wc -l || echo 0)" >> "$INDEX_FILE"
echo "- **总文件数**: $(find "$CLAUDE_SKILLS_DEST" "$CODEX_SKILLS_DEST" -type f 2>/dev/null | wc -l)" >> "$INDEX_FILE"

echo ""
echo "✓ 索引文件已生成: $INDEX_FILE"
echo ""
echo "=== 同步完成 ==="
