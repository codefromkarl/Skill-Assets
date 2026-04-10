#!/usr/bin/env bash
# lightpanda-serve.sh - CDP server lifecycle management
# start|stop|status|restart for lightpanda serve process.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PID_FILE="/tmp/lightpanda-cdp.pid"
LOG_FILE="/tmp/lightpanda-cdp.log"
DEFAULT_HOST="127.0.0.1"
DEFAULT_PORT="9222"

# Resolve lightpanda binary
resolve_binary() {
    "$SCRIPT_DIR/lightpanda-ensure.sh" resolve
}

# Check if process is running
is_running() {
    local pid="${1:-}"
    [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null
}

get_pid() {
    if [[ -f "$PID_FILE" ]]; then
        cat "$PID_FILE"
    fi
}

# Start CDP server in background
do_start() {
    local host="${1:-$DEFAULT_HOST}"
    local port="${2:-$DEFAULT_PORT}"

    local pid
    pid=$(get_pid)
    if is_running "$pid"; then
        echo "Already running (PID: $pid, host: $host, port: $port)"
        return 0
    fi

    # Clean stale PID file
    rm -f "$PID_FILE"

    local bin
    bin=$(resolve_binary) || exit 1

    echo "Starting lightpanda serve on ${host}:${port}..."
    "$bin" serve --host "$host" --port "$port" > "$LOG_FILE" 2>&1 &
    local new_pid=$!
    echo "$new_pid" > "$PID_FILE"

    # Wait briefly and verify
    sleep 1
    if is_running "$new_pid"; then
        echo "Started (PID: $new_pid)"
        echo "CDP endpoint: ws://${host}:${port}"
        echo "Log: $LOG_FILE"
    else
        echo "ERROR: Process exited unexpectedly. Check $LOG_FILE" >&2
        rm -f "$PID_FILE"
        return 1
    fi
}

# Stop CDP server
do_stop() {
    local pid
    pid=$(get_pid)
    if ! is_running "$pid"; then
        echo "Not running"
        rm -f "$PID_FILE"
        return 0
    fi

    echo "Stopping lightpanda (PID: $pid)..."
    kill "$pid" 2>/dev/null || true

    # Wait for graceful shutdown (up to 5s)
    local i=0
    while is_running "$pid" && [[ $i -lt 50 ]]; do
        sleep 0.1
        ((i++))
    done

    if is_running "$pid"; then
        echo "Force killing..."
        kill -9 "$pid" 2>/dev/null || true
    fi

    rm -f "$PID_FILE"
    echo "Stopped"
}

# Show status
do_status() {
    local pid
    pid=$(get_pid)

    if is_running "$pid"; then
        echo "Running (PID: $pid)"
        # Check port
        if command -v ss &>/dev/null; then
            local port_info
            port_info=$(ss -tlnp 2>/dev/null | grep "$pid" || true)
            if [[ -n "$port_info" ]]; then
                echo "Port: $port_info"
            fi
        fi
    else
        echo "Not running"
        rm -f "$PID_FILE"
        return 1
    fi
}

# Main
main() {
    local cmd="${1:-status}"
    case "$cmd" in
        start)   do_start "${2:-}" "${3:-}" ;;
        stop)    do_stop ;;
        restart) do_stop; sleep 1; do_start "${2:-}" "${3:-}" ;;
        status)  do_status ;;
        *)
            echo "Usage: $0 {start [host] [port]|stop|restart [host] [port]|status}" >&2
            exit 1
            ;;
    esac
}

main "$@"
