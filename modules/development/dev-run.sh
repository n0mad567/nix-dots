#!/usr/bin/env bash
# dev-run.sh <type> — build/run the project per type (called by VS Code global tasks).
set -euo pipefail
TYPE="${1:-}"
cd "$PWD"

case "$TYPE" in
    android)
        APK="$(find . -name '*.apk' -not -path './build/intermediates/*' 2>/dev/null | head -1 || true)"
        if [ -z "$APK" ]; then
            echo "No APK found; building…" >&2
            if [ -f gradlew ]; then ./gradlew assembleDebug; fi
            APK="$(find . -name '*.apk' -not -path './build/intermediates/*' 2>/dev/null | head -1 || true)"
        fi
        if [ -z "$APK" ]; then echo "No APK found. Build the project first." >&2; exit 1; fi
        echo "Installing $APK…"
        adb install -r "$APK"
        echo "Installed. Launcher: adb shell monkey -p <pkg> 1 (auto-detect skipped)"
        ;;
    windows)
        if [ -f package.json ]; then
            npm run build 2>/dev/null || npm run build:win 2>/dev/null || true
        elif ls *.csproj >/dev/null 2>&1; then
            dotnet build || msbuild || true
        elif [ -f Makefile ] || [ -f makefile ]; then
            make
        else
            echo "No known build system (package.json/csproj/Makefile). Running make if present." >&2
            make 2>/dev/null || true
        fi
        # Deploy: send the whole project folder to the guest, deleting what was there first
        VM_SSH="${DEVLAB_SSH:-main@192.168.122.61}"
        REMOTE_DIR="${DEVLAB_REMOTE_DIR:-C:/Users/main/Projects/windows}"
        SRC_DIR="$HOME/Projects/windows"
        if ssh -o ConnectTimeout=5 -o BatchMode=yes "$VM_SSH" "true" 2>/dev/null; then
            ssh "$VM_SSH" "powershell -NoProfile -Command \"if (Test-Path '$REMOTE_DIR') { Remove-Item -Recurse -Force '$REMOTE_DIR' }; New-Item -ItemType Directory -Force -Path '$REMOTE_DIR' | Out-Null\"" >/dev/null 2>&1
            scp -q -r "$SRC_DIR/." "$VM_SSH:$REMOTE_DIR/"
            echo "Deployed ~/Projects/windows to guest ($REMOTE_DIR)"
        else
            echo "SSH to guest unavailable (install OpenSSH server + key auth) — folder not deployed." >&2
        fi
        ;;
    linux)
        echo "Running in devlab-linux container…"
        docker exec devlab-linux bash -lc 'cd ~/project && (make 2>/dev/null || python3 -m pytest 2>/dev/null || echo "nothing to run")' || \
            docker exec devlab-linux bash -lc 'echo "container not running?"; exit 1'
        ;;
    *) echo "Usage: $0 <android|windows|linux>" >&2; exit 1 ;;
esac
