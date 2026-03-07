#!/usr/bin/env python3
"""生成 Skills 索引文件"""

import os
import re
from pathlib import Path
from datetime import datetime

REPO_ROOT = Path(__file__).parent
SKILLS_DIR = REPO_ROOT / "skills"
INDEX_FILE = REPO_ROOT / "SKILLS_INDEX.md"


def extract_description(skill_file):
    """从 SKILL.md 提取 description"""
    try:
        with open(skill_file, 'r', encoding='utf-8') as f:
            content = f.read()
            # 提取 frontmatter
            match = re.search(r'^---\n(.*?)\n---', content, re.DOTALL | re.MULTILINE)
            if match:
                frontmatter = match.group(1)
                desc_match = re.search(r'^description:\s*(.+)$', frontmatter, re.MULTILINE)
                if desc_match:
                    return desc_match.group(1).strip()
    except Exception as e:
        print(f"警告: 无法读取 {skill_file}: {e}")
    return "无描述"


def count_files(skill_dir):
    """统计目录中的文件数"""
    return sum(1 for _ in skill_dir.rglob('*') if _.is_file())


def generate_index():
    """生成索引文件"""
    lines = []
    lines.append("# Skills 索引\n")
    lines.append(f"> 最后更新: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
    lines.append("\n## 概览\n")
    lines.append("本文档列出所有已同步的 skills，包括其描述、触发条件和主要功能。\n")
    lines.append("\n---\n")

    # 所有 Skills
    lines.append("\n## Skills 列表\n\n")

    if SKILLS_DIR.exists():
        skill_dirs = sorted([d for d in SKILLS_DIR.iterdir() if d.is_dir()])
        for idx, skill_dir in enumerate(skill_dirs, 1):
            skill_name = skill_dir.name
            skill_file = skill_dir / "SKILL.md"

            if skill_file.exists():
                lines.append(f"### {idx}. {skill_name}\n\n")

                description = extract_description(skill_file)
                lines.append(f"**描述**: {description}\n\n")
                lines.append(f"**路径**: `skills/{skill_name}/`\n\n")

                file_count = count_files(skill_dir)
                lines.append(f"**文件数**: {file_count}\n\n")
                lines.append("---\n\n")

        print(f"✓ 已索引 {len(skill_dirs)} 个 skills")
    else:
        lines.append("暂无 skills\n\n")

    # 统计信息
    lines.append("\n## 统计信息\n\n")

    skill_count = len([d for d in SKILLS_DIR.iterdir() if d.is_dir()]) if SKILLS_DIR.exists() else 0
    total_files = sum(1 for _ in SKILLS_DIR.rglob('*') if _.is_file()) if SKILLS_DIR.exists() else 0

    lines.append(f"- **Skills 总数**: {skill_count}\n")
    lines.append(f"- **总文件数**: {total_files}\n")

    # 写入文件
    with open(INDEX_FILE, 'w', encoding='utf-8') as f:
        f.writelines(lines)

    print(f"\n✓ 索引文件已生成: {INDEX_FILE}")


if __name__ == "__main__":
    generate_index()
