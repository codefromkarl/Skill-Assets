#!/bin/bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DEST="$REPO_ROOT/skills"

SOURCE_ROOTS=(
    "$HOME/.codex/skills"
    "$HOME/.claude/skills"
    "$HOME/.claude/commands"
    "$HOME/.config/codex/skills"
    "$HOME/.config/claude-code/skills"
)

should_skip_sync() {
    local skill_name="$1"

    case "$skill_name" in
        geo-*)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

resolve_dest() {
    local skill_name="$1"
    local existing

    existing="$(find "$SKILLS_DEST" -mindepth 2 -maxdepth 2 -type d -name "$skill_name" | head -n 1)"
    if [ -n "$existing" ]; then
        printf '%s\n' "$existing"
        return 0
    fi

    printf '%s\n' "$SKILLS_DEST/inbox/$skill_name"
}

echo "=== Skills 同步开始 ==="
echo "仓库路径: $REPO_ROOT"
echo "同步范围: 顶层用户自维护 skills / commands"
echo ""

mkdir -p "$SKILLS_DEST"

declare -A synced=()
skill_count=0

for src in "${SOURCE_ROOTS[@]}"; do
    if [ ! -d "$src" ]; then
        continue
    fi

    echo "扫描来源: $src"

    while IFS= read -r skill_dir; do
        skill_name="$(basename "$skill_dir")"

        if should_skip_sync "$skill_name"; then
            echo "  - 跳过 $skill_name（GEO 子 skill 已收敛为单一 geo 入口）"
            continue
        fi

        if [ -n "${synced[$skill_name]:-}" ]; then
            continue
        fi

        dest="$(resolve_dest "$skill_name")"
        mkdir -p "$(dirname "$dest")"

        rsync -a \
            --exclude='.omc' \
            --exclude='node_modules' \
            --exclude='.git' \
            "$skill_dir/" "$dest/"

        synced["$skill_name"]=1
        skill_count=$((skill_count + 1))

        if [[ "$dest" == *"/inbox/"* ]]; then
            echo "  + $skill_name -> skills/inbox/$skill_name (待人工归类)"
        else
            rel_dest="${dest#"$REPO_ROOT"/}"
            echo "  + $skill_name -> $rel_dest"
        fi
    done < <(find "$src" -mindepth 1 -maxdepth 1 -type d | while read -r dir; do
        if [ -f "$dir/SKILL.md" ]; then
            printf '%s\n' "$dir"
        fi
    done | sort)

    echo ""
done

echo "生成索引文件..."
python3 "$REPO_ROOT/generate-index.py"

echo ""
echo "=== 同步完成 ==="
echo "已同步技能数: $skill_count"
