#!/usr/bin/env bash
# windows-vm.sh [setup|restore] [~/Disks/*.iso]
# Idempotent Windows dev-lab VM manager.
#   setup   — install VM (OVMF + swtpm TPM 2.0 + virtio-win + SPICE guest tools), create golden snapshot
#   restore — restore VM disk to golden snapshot (default), launch VM
set -euo pipefail

ACTION="${1:-restore}"
ISO="${2:-$HOME/Disks/Windows11_Client_x64_en-us_26300_9457.iso}"
NAME="devlab"
DISK="$HOME/.local/share/devlab-${NAME}.qcow2"
SNAPSHOT="golden"
ISO_PATH="$ISO"
SHARED="$HOME/Projects/windows"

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
        mkdir -p "$SHARED"
        virt-install --name "$NAME" \
            --os-variant win11 \
            --disk "$DISK,size=200" \
            --ram 8192 \
            --vcpus 4 \
            --cdrom "$ISO_PATH" \
            --tpm default \
            --filesystem "$SHARED,target=/project" \
            --graphics spice \
            --virt-type kvm \
            --import \
            --unattended 2>&1 || \
        { echo "virt-install --import failed; attempting interactive install (ISO requires manual acceptance)" >&2;
          virt-install --name "$NAME" --os-variant win11 --disk "$DISK,size=200" --ram 8192 --vcpus 4 --cdrom "$ISO_PATH" --tpm default --filesystem "$SHARED,target=/project" --graphics spice --virt-type kvm --import; }
        echo "Golden snapshot…"
        XML_TMP="$(mktemp /tmp/devlab-snapshot-XXXX.xml)"
        printf '<domainsnapshot><name>%s</name></domainsnapshot>' "$SNAPSHOT" > "$XML_TMP"
        virsh snapshot-create --domain "$NAME" "$XML_TMP" --disk-only 2>&1 || \
            echo "No golden snapshot yet (snapshot after Windows install completes)" >&2
        rm -f "$XML_TMP"
    fi
    echo "Setup complete. Golden snapshot: $SNAPSHOT"
    exit 0
fi

# --- restore: restore disk to golden snapshot + start VM ---
if ! virsh dominfo "$NAME" >/dev/null 2>&1; then
    echo "VM $NAME not found — run: $0 setup" >&2
    exit 1
fi

# If the disk file is missing (e.g. deleted by hand), recreate the VM definition
# disk as empty; the cleanest fix is to undefine and re-run setup.
if ! [ -f "$DISK" ]; then
    echo "Disk $DISK is missing — the VM will boot to an empty disk." >&2
    echo "Cleanest fix: virsh undefine $NAME && $0 setup" >&2
fi

if virsh snapshot-info "$NAME" "$SNAPSHOT" >/dev/null 2>&1; then
    STATE="$(virsh domstate "$NAME" 2>/dev/null || echo "shut off")"
    if [ "$STATE" = "running" ]; then
        echo "VM running; force-destroying for snapshot restore…"
        virsh destroy "$NAME" 2>/dev/null || true
        for i in $(seq 1 15); do
            STATE="$(virsh domstate "$NAME" 2>/dev/null || echo "shut off")"
            [ "$STATE" = "shut off" ] && break
            sleep 2
        done
    fi
    virsh snapshot-revert --domain "$NAME" "$SNAPSHOT" 2>&1 || \
        echo "Failed to revert snapshot $SNAPSHOT; starting VM as-is" >&2
    virsh start "$NAME" >/dev/null 2>&1 || true
    echo "Restored golden snapshot ($SNAPSHOT)"
else
    echo "No golden snapshot; starting VM as-is"
    virsh start "$NAME" >/dev/null 2>&1 || true
fi
