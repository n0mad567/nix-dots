#!/usr/bin/env bash
# cleanup.sh <type> — wipe/reset the sandbox for the given type.
set -euo pipefail
TYPE="${1:-}"
LAB_DIR="$HOME/nix-dots/modules/development"

case "$TYPE" in
    android)
        echo "Android: wiping AVDs…"
        if ! command -v avdmanager >/dev/null 2>&1; then
            echo "Android: avdmanager not found (rebuild needed) — skipping AVD recreation" >&2
            exit 0
        fi
        avdmanager delete avd -n devlab 2>/dev/null || true
        adb kill-server 2>/dev/null || true
        adb start-server >/dev/null 2>&1 || true
        avdmanager create avd -n devlab -k "system-images;android-34;google_apis;x86_64" 2>&1 || \
            avdmanager create avd -n devlab -k "system-images;android-34;default;x86_64"
        echo "Android: fresh AVD created"
        ;;
    windows)
        echo "Windows: restoring golden snapshot…"
        "$LAB_DIR/windows-vm.sh" restore
        ;;
    linux)
        echo "Linux: removing container…"
        docker rm -f devlab-linux 2>/dev/null || true
        "$LAB_DIR/setup.sh" linux
        ;;
    *) echo "Usage: $0 <android|windows|linux>" >&2; exit 1 ;;
esac
