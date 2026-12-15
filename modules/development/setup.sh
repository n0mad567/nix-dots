#!/usr/bin/env bash
# setup.sh <type> — one-time per-sandbox setup.
set -euo pipefail
TYPE="${1:-linux}"
LAB_DIR="$HOME/nix-dots/modules/development"

case "$TYPE" in
    linux)
        NAME="devlab-linux"
        IMAGE="debian:bookworm-slim"
        if docker ps --format '{{.Names}}' | grep -q "^${NAME}$"; then
            echo "Container $NAME already running"
            exit 0
        fi
        if docker ps -a --format '{{.Names}}' | grep -q "^${NAME}$"; then
            docker start "$NAME"
        else
            docker run -d --name "$NAME" -p 2222:22 \
                -v "$HOME/Projects/dev-shared:/project" \
                -w /project \
                "$IMAGE" bash -c 'apt-get update -qq && apt-get install -y -qq openssh-server >/dev/null 2>&1 && mkdir -p /run/sshd && /usr/sbin/sshd && exec bash -c "tail -f /dev/null"'
            sleep 5
            # ensure sshd actually runs inside
            docker exec "$NAME" pgrep sshd >/dev/null 2>&1 || docker exec "$NAME" /usr/sbin/sshd 2>/dev/null || true
        fi
        echo "Container $NAME up (SSH on localhost:2222, LAN IP via docker inspect)"
        ;;
    android)
        echo "Android: set up AVD via launch.sh (first run does this)"
        "$LAB_DIR/launch.sh" android
        ;;
    windows)
        "$LAB_DIR/windows-vm.sh" setup
        ;;
    *) echo "Usage: $0 <android|windows|linux>" >&2; exit 1 ;;
esac
