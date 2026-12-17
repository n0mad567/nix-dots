#!/usr/bin/env bash
# launch.sh <type> — Android/Windows/Linux development lab launcher.
# Idempotent: safe to re-run; existing sandboxes are reused.
set -euo pipefail

TYPE="${1:-}"
case "$TYPE" in
    android|windows|linux) ;;
    *) echo "Usage: $0 <android|windows|linux>" >&2; exit 1 ;;
esac

DOTFILES="$HOME/nix-dots"
LAB_DIR="$DOTFILES/modules/development"

# --- 1. Focused/current monitor (parse per-monitor blocks) ---
MONITOR="$(hyprctl monitors | awk '
    /^Monitor / { if (cur != "" && f == "yes") print cur; cur = $2; f = "" }
    /focused: yes/ { f = "yes" }
    END { if (cur != "" && f == "yes") print cur }
')"
if [ -z "$MONITOR" ]; then
    MONITOR="$(hyprctl activeworkspace | sed -n 's/^workspace .* on monitor \(.*\):/\1/p')"
fi
echo "Dev lab: using monitor $MONITOR"

# --- 2. Fresh empty workspace on the focused monitor + switch to it ---
hyprctl dispatch 'hl.dsp.focus({ workspace = "empty" })'

# --- 3. Workspace layout: master (VS Code = master pane) ---
# Switch the just-created empty workspace to the master layout.
hyprctl eval 'hl.workspace_rule({ workspace = "empty", layout = "master" })'

# --- 4. Per-type sandbox setup ---
case "$TYPE" in
    android)
        AVD_NAME="devlab"
        mkdir -p "$HOME/.android/avd"
        if ! command -v avdmanager >/dev/null 2>&1; then
            echo "Android: avdmanager not found (rebuild needed) — skipping AVD setup" >&2
        elif [ -z "$(avdmanager list avd 2>/dev/null | grep -i "$AVD_NAME")" ]; then
            echo "Android: creating AVD $AVD_NAME (first run)…"
            avdmanager create avd -n "$AVD_NAME" -k "system-images;android-34;google_apis;x86_64" 2>&1 || \
                avdmanager create avd -n "$AVD_NAME" -k "system-images;android-34;default;x86_64"
        fi
        # Launch emulator if not running
        if ! adb devices 2>/dev/null | grep -q 'emulator-'; then
            hyprctl dispatch "hl.dsp.exec_cmd(\"emulator -avd $AVD_NAME\")"
            # Wait for boot (bounded); bail early if the emulator died immediately
            started=0
            for i in $(seq 1 120); do
                BOOT=$(adb shell getprop sys.boot_completed 2>/dev/null || true)
                if [ "${BOOT:-}" = "1" ]; then break; fi
                if ! pgrep -f "emulator.*$AVD_NAME" >/dev/null 2>&1; then
                    started=$((started+1))
                    if [ "$started" -ge 3 ]; then echo "Android: emulator not running (no AVD yet)" >&2; break; fi
                fi
                sleep 2
            done
        fi
        # Ensure VS Code extensions
        for ext in $(jq -r '.extensions[]' "$LAB_DIR/vscode/android.json"); do
            code --install-extension "$ext" >/dev/null 2>&1 || true
        done
        ;;
    windows)
        "$LAB_DIR/windows-vm.sh" restore || echo "Windows: VM setup failed" >&2
        # Launch viewer if not already open
        if ! pgrep -f "virt-viewer" >/dev/null; then
            virt-viewer devlab &
            disown || true
        fi
        for ext in $(jq -r '.extensions[]' "$LAB_DIR/vscode/windows.json"); do
            code --install-extension "$ext" >/dev/null 2>&1 || true
        done
        ;;
    linux)
        "$LAB_DIR/setup.sh" linux
        for ext in $(jq -r '.extensions[]' "$LAB_DIR/vscode/linux.json"); do
            code --install-extension "$ext" >/dev/null 2>&1 || true
        done
        ;;
esac

# --- 5. Launch VS Code + kitty on the current workspace ---
TYPE_DIR="$HOME/Projects/$TYPE"
mkdir -p "$TYPE_DIR"
code "$TYPE_DIR"
if [ "$TYPE" = "windows" ]; then
    # Windows: terminal SSHes into the VM (retries until it connects)
    VM_SSH="${DEVLAB_SSH:-main@192.168.122.61}"
    hyprctl dispatch "hl.dsp.exec_cmd(\"kitty --title dev-windows -e $LAB_DIR/ssh-vm.sh '$VM_SSH'\")" >/dev/null 2>&1
else
    hyprctl dispatch "hl.dsp.exec_cmd(\"kitty --title dev-$TYPE\")" >/dev/null 2>&1
fi

exit 0
