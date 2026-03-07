#!/bin/bash

# Skills 同步脚本（统一版）
set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DEST="$REPO_ROOT/skills"

# Skills 源目录列表
SKILLS_SOURCES=(
    "$HOME/.claude/skills"
    "$HOME/.config/codex/skills"
    "$HOME/.config/claude-code/skills"
)

echo "=== Skills 同步开始 ==="
echo "仓库路径: $REPO_ROOT"
echo ""

# 创建目标目录
mkdir -p "$SKILLS_DEST"

# 同步所有 skills 源
for src in "${SKILLS_SOURCES[@]}"; do
    if [ -d "$src" ]; then
        echo "同步: $src"
        rsync -av \
            --exclude='.omc' \
            --exclude='node_modules' \
            --exclude='.git' \
            "$src/" "$SKILLS_DEST/"
        echo "✓ 同步完成"
        echo ""
    fi
done

# 生成索引
echo ""
echo "生成索引文件..."
python3 "$REPO_ROOT/generate-index.py"

echo ""
echo "=== 同步完成 ==="
