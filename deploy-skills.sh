#!/bin/bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$REPO_ROOT/skills"

TARGETS=(
    "$HOME/.claude/skills"
    "$HOME/.codex/skills"
)

RETIRED_GEO_SKILLS=(
    "geo-audit"
    "geo-brand-mentions"
    "geo-citability"
    "geo-compare"
    "geo-content"
    "geo-crawlers"
    "geo-llmstxt"
    "geo-platform-optimizer"
    "geo-proposal"
    "geo-prospect"
    "geo-report"
    "geo-report-pdf"
    "geo-schema"
    "geo-technical"
)

collect_skill_dirs() {
    find "$SKILLS_SRC" -mindepth 2 -maxdepth 2 -type d | while read -r dir; do
        if [ -f "$dir/SKILL.md" ]; then
            printf '%s\n' "$dir"
        fi
    done | sort
}

echo "=== Skills 部署开始 ==="
echo "源目录: $SKILLS_SRC"
echo "部署模式: 分类存储 -> 扁平部署"

mapfile -t SKILL_DIRS < <(collect_skill_dirs)

if [ "${#SKILL_DIRS[@]}" -eq 0 ]; then
    echo "未发现可部署的 skill 目录"
    exit 1
fi

for target in "${TARGETS[@]}"; do
    mkdir -p "$target"
    echo ""
    echo "部署到: $target"

    for retired_skill in "${RETIRED_GEO_SKILLS[@]}"; do
        if [ -d "$target/$retired_skill" ]; then
            rm -rf "$target/$retired_skill"
            echo "  - 清理退役 skill: $retired_skill"
        fi
    done

    for skill_dir in "${SKILL_DIRS[@]}"; do
        skill_name="$(basename "$skill_dir")"
        rsync -a \
            --delete \
            --exclude='.git' \
            --exclude='node_modules' \
            --exclude='.DS_Store' \
            "$skill_dir/" "$target/$skill_name/"
        echo "  + $skill_name"
    done

    echo "✓ 已同步 ${#SKILL_DIRS[@]} 个 skills 到 $target"
done

echo ""
echo "=== Skills 部署完成 ==="
