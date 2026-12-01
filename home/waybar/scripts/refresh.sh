#!/usr/bin/env bash
set -euo pipefail

# Waybar may run either as plain "waybar" or as ".waybar-wrapped".
if pgrep -x "waybar" > /dev/null || pgrep -x ".waybar-wrapped" > /dev/null; then
    pkill -x "waybar" 2>/dev/null || true
    pkill -x ".waybar-wrapped" 2>/dev/null || true
else
    waybar &
fi
