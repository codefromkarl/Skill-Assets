#!/usr/bin/env bash
# lightpanda-ensure.sh - Ensure lightpanda binary is available
# Checks for existing binary, falls back to build from source.
set -euo pipefail

REPO_DIR="$HOME/Develop/tools/browser"
LOCAL_BIN="$REPO_DIR/zig-out/bin/lightpanda"
PID_FILE="/tmp/lightpanda-cdp.pid"

# Resolve lightpanda binary path
resolve_binary() {
    if [[ -x "$LOCAL_BIN" ]]; then
        echo "$LOCAL_BIN"
        return 0
    fi

    if command -v lightpanda &>/dev/null; then
        command -v lightpanda
        return 0
    fi

    return 1
}

# Build from source
build_from_source() {
    if ! command -v zig &>/dev/null; then
        echo "ERROR: zig not found in PATH. Install zig to build lightpanda." >&2
        return 1
    fi

    if [[ ! -d "$REPO_DIR" ]]; then
        echo "ERROR: Repository not found at $REPO_DIR" >&2
        return 1
    fi

    echo "Building lightpanda from source..." >&2
    if (cd "$REPO_DIR" && make build); then
        if [[ -x "$LOCAL_BIN" ]]; then
            echo "$LOCAL_BIN"
            return 0
        fi
    fi

    echo "ERROR: Build succeeded but binary not found at $LOCAL_BIN" >&2
    return 1
}

# Main
main() {
    local cmd="${1:-resolve}"
    case "$cmd" in
        resolve)
            local bin
            if bin=$(resolve_binary); then
                echo "$bin"
            else
                bin=$(build_from_source) || exit 1
                echo "$bin"
            fi
            ;;
        status)
            local bin
            if bin=$(resolve_binary); then
                echo "OK: $bin"
            else
                echo "MISSING: lightpanda binary not found"
                exit 1
            fi
            ;;
        build)
            build_from_source
            ;;
        *)
            echo "Usage: $0 {resolve|status|build}" >&2
            exit 1
            ;;
    esac
}

main "$@"
