---
name: Nix Dots
description: Work on the nix-dots flake — layout, host differences, and pitfalls. Read this before editing any config in ~/nix-dots.
metadata:
  opencode/autoinvoke: true
---

# Nix Dots (~/nix-dots)

Personal NixOS dotfiles. Flakes-based, with two hosts: **desktop** and **laptop**.

## Layout

- `flake.nix` — builds `desktop` and `laptop` via `mkHost` (shared `system = "x86_64-linux"`, `host` specialArg). Exports `nixosConfigurations.desktop` / `.laptop`.
- `modules/common.nix` — imported by every host: `system/` (bluetooth, nix, boot, networking, locale, users, fonts), `desktop/` (hyprland, audio, sddm, environment), `programs/` (apps, development, gaming). Laptop adds `programs/laptop.nix` (tlp, logind suspend, polkit/fprintd).
- `hosts/desktop/default.nix` — LUKS cryptswap, no swap devices otherwise, `hostName = "desktop"`.
- `hosts/laptop/default.nix` — LUKS, no swapDevices override, `hostName = "laptop"`, imports `modules/programs/laptop.nix`.
- `hosts/<host>/hardware-configuration.nix` — generated, gitignored. Don't edit by hand.
- `home/home.nix` — home-manager: deploys hypr, waybar, kitty, wofi, fastfetch, zen, and the opencode theme/skills/cli.json. Host-specific behavior via the `host` specialArg.
- `home/zen.nix` — Zen Browser profile + policies via the home-manager Firefox mkFirefoxModule. Personal browser data stays in the browser.
- `home/development.nix` — Development Lab: deploys the three Wofi drun desktop files (`xdg.dataFile.applications`) and the global VS Code tasks (`xdg.configFile.Code/User/tasks.json`, force = true). Scripts live in `modules/development/` at repo root; desktop files and tasks reference them by absolute path.
- `modules/development/` — the Development Lab: `launch.sh`, `cleanup.sh`, `dev-run.sh`, `windows-vm.sh`, `setup.sh`, `tasks/global-tasks.json`, `vscode/*.json`, `desktops/*.desktop`. Wofi apps: "Android Development" / "Windows Development" / "Linux Development". Android = NixOS Android emulator (androidenv) + adb; Windows = libvirt VM (OVMF + swtpm TPM + virtiofs) with golden snapshot restore; Linux = docker container (Debian + SSH server).
- `scripts/update.sh` — the rebuild path: checks `git status` (flake.lock ignored); if clean, runs `nix flake update` (and later commits flake.lock); runs `nix flake check --no-build`; builds + switches; cleans system generations (keeps 10 newest if <10 in 30 days, otherwise deletes older than 30d); `nix-store --optimise`.

## Pitfalls

- **Home-manager `force = true` clobbers local edits.** Anything under the managed `opencode/` paths (cli.json, themes/, skills/) will be overwritten on rebuild. Don't keep live edits there; change them in `home/opencode/` instead.
- **Waybar is shared JSONC with host-specific bits.** `home/waybar/config` contains a `custom/ai` block (AI toggle). On desktop it's kept; on laptop it's stripped at evaluation time in `home/home.nix` (the `builtins.replaceStrings` trick). If you edit the AI block, edit it here and in the strip logic together, not just the file.
- **`custom/ai` references `~/Projects/local-ai`** via `toggle-ai.sh` — that path is a desktop assumption; the laptop simply doesn't include the element.
- **Zen is declarative but personal data stays in the browser.** Don't add personal preferences (bookmarks, downloads, sync username) to `home/zen.nix`. Disable self-updates (`DisableAppUpdate = true`) — NixOS owns the package, not Zen.
- **README.md documents the design.** When you add/remove a managed directory or change the OpenCode split, update `README.md` (Home Manager section + Features list) in the same commit. 
- **Edit this skill.** If you change the layout, add a host, or change the rebuild process, update this skill to reflect that it any information in the skill is now incorrect or needs updating. It is the canonical reference for working on nix-dots. Do not modify this skill if it is not necessary to reflect changes in the flake layout or rebuild process.
- **Rebuild via `scripts/update.sh`, not raw `nixos-rebuild`.** It handles the flake update, dirty-tree detection (flake.lock excluded), `nix flake check`, builds, GC/generation pruning, and the flake.lock commit. Raw rebuilds skip the GC and lock commit. **`scripts/update.sh` is a button the user presses — you should never run it yourself.** When a rebuild is needed, prompt the user to run it; do not switch the system until they do.
- **Generations**: system profile is `/nix/var/nix/profiles/system`. Keep >=10 recent generations; otherwise deleting older than 30d. Don't delete generations by hand when the script has run it.
- **Host-specific changes go through the `host` specialArg**, not through if/else in `common.nix`. `host` is passed from `flake.nix` into both the NixOS config and home-manager. Laptop-specific modules are in `modules/programs/laptop.nix`, not in `common.nix`.
- **Fonts, hypr, kitty etc. are deploy-to-`~/.config` via home-manager** (`xdg.configFile` with `source`), so repo paths are relative to `home/` in home.nix. The Development Lab desktop files are `xdg.dataFile`s whose sources live in `modules/development/desktops/` at the repo root (`../modules/development/...` in home/development.nix), not relative to `home/`.
