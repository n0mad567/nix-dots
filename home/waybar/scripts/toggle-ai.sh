#!/usr/bin/env bash
# Toggle/status for local AI stack (docker compose project).
# Usage: toggle-ai.sh [toggle|status]
set -euo pipefail

PROJECT_DIR="${AI_STACK_DIR:-$HOME/Projects/AI/desktop}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SERVE_SCRIPT="$SCRIPT_DIR/tailscale-serve.sh"

running_count() {
  docker compose -f "$PROJECT_DIR/compose.yaml" ps --status running --quiet 2>/dev/null | wc -l
}

total_count() {
  docker compose -f "$PROJECT_DIR/compose.yaml" ps --quiet 2>/dev/null | wc -l
}

case "${1:-toggle}" in
  status)
    if [[ "$(running_count)" -gt 0 ]]; then
      echo '{"text":"","class":"on"}'
    else
      echo '{"text":"","class":"off"}'
    fi
    ;;
  toggle)
    if [[ "$(running_count)" -gt 0 ]]; then
      docker compose -f "$PROJECT_DIR/compose.yaml" stop
      "$SERVE_SCRIPT" stop
    else
      docker compose -f "$PROJECT_DIR/compose.yaml" start
      "$SERVE_SCRIPT" start
    fi
    ;;
  *)
    echo "Usage: $0 [toggle|status]" >&2; exit 2 ;;
esac