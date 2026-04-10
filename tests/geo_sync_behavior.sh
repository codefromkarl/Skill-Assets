#!/bin/bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

assert_exists() {
    local path="$1"
    [ -e "$path" ] || fail "expected to exist: $path"
}

assert_not_exists() {
    local path="$1"
    [ ! -e "$path" ] || fail "expected to be absent: $path"
}

make_repo_fixture() {
    local repo="$1"
    mkdir -p "$repo"
    cp "$ROOT/sync-skills.sh" "$repo/"
    cp "$ROOT/deploy-skills.sh" "$repo/"
    cat > "$repo/generate-index.py" <<'PY'
print("index stub")
PY
}

test_sync_keeps_only_geo_entry() {
    local repo="$TMPDIR/sync-repo"
    local home="$TMPDIR/sync-home"

    make_repo_fixture "$repo"

    mkdir -p "$repo/skills/search-visibility/geo"
    cat > "$repo/skills/search-visibility/geo/SKILL.md" <<'EOF'
---
name: geo
description: geo
---
EOF

    mkdir -p "$home/.claude/skills/geo"
    mkdir -p "$home/.claude/skills/geo-audit"
    mkdir -p "$home/.claude/skills/geo-report"
    mkdir -p "$home/.claude/skills/seo"

    cat > "$home/.claude/skills/geo/SKILL.md" <<'EOF'
---
name: geo
description: geo
---
EOF
    cat > "$home/.claude/skills/geo-audit/SKILL.md" <<'EOF'
---
name: geo-audit
description: geo-audit
---
EOF
    cat > "$home/.claude/skills/geo-report/SKILL.md" <<'EOF'
---
name: geo-report
description: geo-report
---
EOF
    cat > "$home/.claude/skills/seo/SKILL.md" <<'EOF'
---
name: seo
description: seo
---
EOF

    HOME="$home" bash "$repo/sync-skills.sh" >/dev/null

    assert_exists "$repo/skills/search-visibility/geo/SKILL.md"
    assert_exists "$repo/skills/inbox/seo/SKILL.md"
    assert_not_exists "$repo/skills/inbox/geo-audit"
    assert_not_exists "$repo/skills/inbox/geo-report"
}

test_deploy_prunes_retired_geo_subskills() {
    local repo="$TMPDIR/deploy-repo"
    local home="$TMPDIR/deploy-home"

    make_repo_fixture "$repo"

    mkdir -p "$repo/skills/search-visibility/geo"
    mkdir -p "$repo/skills/search-visibility/seo"
    cat > "$repo/skills/search-visibility/geo/SKILL.md" <<'EOF'
---
name: geo
description: geo
---
EOF
    cat > "$repo/skills/search-visibility/seo/SKILL.md" <<'EOF'
---
name: seo
description: seo
---
EOF

    mkdir -p "$home/.claude/skills/geo-audit"
    mkdir -p "$home/.claude/skills/custom-local"
    mkdir -p "$home/.codex/skills/geo-report"
    touch "$home/.claude/skills/geo-audit/SKILL.md"
    touch "$home/.claude/skills/custom-local/SKILL.md"
    touch "$home/.codex/skills/geo-report/SKILL.md"

    HOME="$home" bash "$repo/deploy-skills.sh" >/dev/null

    assert_exists "$home/.claude/skills/geo/SKILL.md"
    assert_exists "$home/.claude/skills/seo/SKILL.md"
    assert_exists "$home/.claude/skills/custom-local/SKILL.md"
    assert_not_exists "$home/.claude/skills/geo-audit"
    assert_not_exists "$home/.codex/skills/geo-report"
}

test_sync_keeps_only_geo_entry
test_deploy_prunes_retired_geo_subskills

echo "PASS"
