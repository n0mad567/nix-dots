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
LAB_DIR="$DOTFILES/development"

# --- 1. Focused/current monitor ---
MONITOR="$(hyprctl monitors | awk '/^Monitor /{m=$2} /focused: yes/{f=$2} END{if (f=="yes") print m}')"
if [ -z "$MONITOR" ]; then
    MONITOR="$(hyprctl activeworkspace | sed -n 's/^workspace .* on monitor \(.*\):/\1/p')"
fi
if [ -z "$MONITOR" ]; then
    MONITOR="$(hostname -s 2>/dev/null)"   # fallback, hyprctl parse failed
fi
echo "Dev lab: using monitor $MONITOR"

# --- 2. Fresh empty workspace on that monitor + switch to it ---
hyprctl dispatch workspace emptym || hyprctl dispatch workspace empty

# --- 3. Workspace layout: master (VS Code = master pane) ---
hyprctl keyword general.layout master

# --- 4. Per-type sandbox setup ---
case "$TYPE" in
    android)
        AVD_NAME="devlab"
        mkdir -p "$HOME/.android/avd"
        if [ -z "$(avdmanager list avd 2>/dev/null | grep -i "$AVD_NAME")" ]; then
            echo "Android: creating AVD $AVD_NAME (first run)…"
            avdmanager create avd -n "$AVD_NAME" -k "system-images;android-34;google_apis;x86_64" 2>&1 || \
                avdmanager create avd -n "$AVD_NAME" -k "system-images;android-34;default;x86_64"
        fi
        # Launch emulator if not running
        if ! adb devices 2>/dev/null | grep -q 'emulator-'; then
            hyprctl dispatch exec -- emulator -avd "$AVD_NAME" >/dev/null 2>&1
            # Wait for boot (bounded)
            for i in $(seq 1 120); do
                BOOT=$(adb shell getprop sys.boot_completed 2>/dev/null || true)
                if [ "${BOOT:-}" = "1" ]; then break; fi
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
            virt-viewer --connect qemu:///system devlab &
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
code .
hyprctl dispatch exec -- kitty --title "dev-$TYPE" >/dev/null 2>&1

exit 0
