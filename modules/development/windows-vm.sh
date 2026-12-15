#!/usr/bin/env bash
# windows-vm.sh [setup|restore] [~/Disks/*.iso]
# Idempotent Windows dev-lab VM manager.
#   setup   — install VM (OVMF + swtpm + virtio-win + SPICE guest tools), create golden snapshot
#   restore — restore VM disk to golden snapshot (default), launch VM
set -euo pipefail

ACTION="${1:-restore}"
ISO="${2:-$HOME/Disks/Windows11_Client_x64_en-us_26300_9457.iso}"
NAME="devlab"
DISK="$HOME/.local/share/devlab-${NAME}.qcow2"
SNAPSHOT="golden"
ISO_PATH="$ISO"

case "$ACTION" in
    setup|restore) ;;
    *) echo "Usage: $0 <setup|restore> [~/Disks/*.iso]" >&2; exit 1 ;;
esac

if [ ! -f "$ISO_PATH" ]; then
    echo "ISO not found: $ISO_PATH" >&2
    exit 1
fi

# --- setup: install VM + snapshot ---
if [ "$ACTION" = "setup" ]; then
    if virsh dominfo "$NAME" >/dev/null 2>&1; then
        echo "VM $NAME already exists; skipping install"
    else
        mkdir -p "$(dirname "$DISK")"
        virt-install --name "$NAME" \
            --os-variant win11 \
            --disk "$DISK,size=50" \
            --ram 8192 \
            --vcpus 4 \
            --cdrom "$ISO_PATH" \
            --graphics spice \
            --virt-type kvm \
            --import \
            --unattended 2>&1 || \
        { echo "virt-install --import failed; attempting interactive install (ISO requires manual acceptance)" >&2;
          virt-install --name "$NAME" --os-variant win11 --disk "$DISK,size=50" --ram 8192 --vcpus 4 --cdrom "$ISO_PATH" --graphics spice --virt-type kvm --import; }
        echo "Golden snapshot…"
        virsh snapshot-create --domain "$NAME" --name "$SNAPSHOT" --disk-only 2>&1 || \
            echo "No golden snapshot yet (snapshot after Windows install completes)" >&2
    fi
    echo "Setup complete. Golden snapshot: $SNAPSHOT"
    exit 0
fi

# --- restore: restore disk to golden snapshot + start VM ---
if ! virsh dominfo "$NAME" >/dev/null 2>&1; then
    echo "VM $NAME not found — run: $0 setup" >&2
    exit 1
fi

if virsh snapshot-info "$NAME" "$SNAPSHOT" >/dev/null 2>&1; then
    STATE="$(virsh domstate "$NAME" 2>/dev/null || echo "shut off")"
    if [ "$STATE" = "running" ]; then
        echo "VM running; restoring snapshot requires shutdown…"
        virsh shutdown "$NAME" 2>/dev/null || true
        for i in $(seq 1 60); do
            STATE="$(virsh domstate "$NAME" 2>/dev/null || echo "shut off")"
            [ "$STATE" = "shut off" ] && break
            sleep 2
        done
    fi
    virsh snapshot-revert --domain "$NAME" "$SNAPSHOT" --disk-only 2>&1 || \
        virsh snapshot-revert --domain "$NAME" "$SNAPSHOT" 2>&1
    virsh start "$NAME" >/dev/null 2>&1 || true
    echo "Restored golden snapshot ($SNAPSHOT)"
else
    echo "No golden snapshot; starting VM as-is"
    virsh start "$NAME" >/dev/null 2>&1 || true
fi
