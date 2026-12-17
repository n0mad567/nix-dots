#!/usr/bin/env bash
# ssh-vm.sh [target] — connect to the Windows VM over SSH, retrying indefinitely
# until the host's sshd is reachable. Used by launch.sh (the terminal that
# spawns with VS Code).
set -u

TARGET="${1:-${DEVLAB_SSH:-main@192.168.122.61}}"
HOST="${TARGET#*@}"

# Wait for the guest's sshd to answer on port 22 (retries forever)
while ! nc -z -w3 "$HOST" 22 >/dev/null 2>&1; do
    echo "Waiting for VM ($HOST) — retrying…"
    sleep 2
done

# Open the interactive session (password / key auth as configured)
exec ssh "$TARGET"
