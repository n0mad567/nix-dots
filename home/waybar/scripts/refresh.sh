#!/usr/bin/env bash
set -euo pipefail

# Waybar may run either as plain "waybar" or as ".waybar-wrapped".
pkill -x "waybar" 2>/dev/null || true
pkill -x ".waybar-wrapped" 2>/dev/null || true

sleep 0.5
waybar &
