#!/usr/bin/env bash
# Expose the local AI stack on the tailnet via tailscale serve.
# Usage: tailscale-serve.sh [start|stop|status]
set -euo pipefail

case "${1:-start}" in
  start)
    # / -> open-webui (port 3000); /v1/ -> strata model API (port 8081)
    tailscale serve --bg http://127.0.0.1:3000
    tailscale serve --bg --set-path=/v1/ http://127.0.0.1:8081/v1
    ;;
  stop)
    tailscale serve --https=443 off >/dev/null 2>&1 || true
    ;;
  status)
    tailscale serve status
    ;;
  *)
    echo "Usage: $0 [start|stop|status]" >&2
    exit 2
    ;;
esac
