#!/usr/bin/env python3
"""生成按分类组织的 Skills 索引文件。"""

from __future__ import annotations

import re
from collections import defaultdict
from datetime import datetime
from pathlib import Path

REPO_ROOT = Path(__file__).parent
SKILLS_DIR = REPO_ROOT / "skills"
INDEX_FILE = REPO_ROOT / "SKILLS_INDEX.md"


def extract_frontmatter(skill_file: Path) -> str:
    try:
        content = skill_file.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        content = skill_file.read_text(encoding="utf-8", errors="ignore")

    match = re.search(r"^---\n(.*?)\n---", content, re.DOTALL | re.MULTILINE)
    return match.group(1) if match else ""


def extract_description(skill_file: Path) -> str:
    frontmatter = extract_frontmatter(skill_file)
    if not frontmatter:
        return "无描述"

    lines = frontmatter.splitlines()
    for idx, line in enumerate(lines):
        stripped = line.strip()
        if not stripped.startswith("description:"):
            continue

        value = stripped.partition(":")[2].strip()
        if value in {">", "|"}:
            buffer = []
            for next_line in lines[idx + 1 :]:
                if not next_line.startswith("  "):
                    break
                buffer.append(next_line.strip())
            return " ".join(buffer).strip() or "无描述"

        return value.strip("\"'") or "无描述"

    return "无描述"


def count_files(skill_dir: Path) -> int:
    return sum(1 for item in skill_dir.rglob("*") if item.is_file())


def collect_skills():
    grouped: dict[str, list[tuple[str, Path]]] = defaultdict(list)
    if not SKILLS_DIR.exists():
        return grouped

    for skill_file in sorted(SKILLS_DIR.rglob("SKILL.md")):
        skill_dir = skill_file.parent
        rel_dir = skill_dir.relative_to(SKILLS_DIR)
        parts = rel_dir.parts

        if len(parts) == 1:
            category = "uncategorized"
            skill_name = parts[0]
        else:
            category = parts[0]
            skill_name = parts[-1]

        grouped[category].append((skill_name, skill_dir))

    return grouped


def generate_index():
    grouped = collect_skills()

    lines = []
    lines.append("# Skills 索引\n")
    lines.append(f"> 最后更新: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
    lines.append("\n## 概览\n")
    lines.append("本文档按分类列出仓库内的所有第一方 skills，并给出描述、路径和文件规模。\n")
    lines.append("\n---\n")

    total_skills = 0
    total_files = 0

    for category in sorted(grouped):
        skills = sorted(grouped[category], key=lambda item: item[0])
        total_skills += len(skills)

        lines.append(f"\n## {category}\n\n")

        for skill_name, skill_dir in skills:
            skill_file = skill_dir / "SKILL.md"
            description = extract_description(skill_file)
            file_count = count_files(skill_dir)
            total_files += file_count

            rel_path = skill_dir.relative_to(REPO_ROOT)
            lines.append(f"### {skill_name}\n\n")
            lines.append(f"{description}\n\n")
            lines.append(f"**路径**: `{rel_path}/`\n\n")
            lines.append(f"**文件数**: {file_count}\n\n")
            lines.append("---\n\n")

    lines.append("\n## 统计信息\n\n")
    lines.append(f"- **分类数**: {len(grouped)}\n")
    lines.append(f"- **Skills 总数**: {total_skills}\n")
    lines.append(f"- **总文件数**: {total_files}\n")

    INDEX_FILE.write_text("".join(lines), encoding="utf-8")
    print(f"✓ 索引文件已生成: {INDEX_FILE}")
    print(f"✓ 分类数: {len(grouped)}")
    print(f"✓ Skills 数: {total_skills}")


if __name__ == "__main__":
    generate_index()
