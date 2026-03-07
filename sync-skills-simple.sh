#!/bin/bash

# Skills 同步脚本（简化版）
set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_SKILLS_SRC="$HOME/.claude/skills"
CODEX_SKILLS_SRC="$HOME/.config/codex/skills"
CLAUDE_SKILLS_DEST="$REPO_ROOT/claude-skills"
CODEX_SKILLS_DEST="$REPO_ROOT/codex-skills"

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
python3 "$REPO_ROOT/generate-index.py"

echo ""
echo "=== 同步完成 ==="
