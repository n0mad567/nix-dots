# NixOS Dotfiles

This repository contains my personal NixOS configuration.

> These dotfiles are primarily designed for my own machines and may require changes before being used on another system.

---

## Features

* Declarative NixOS configuration using flakes
* Home Manager configuration
* Hyprland desktop environment
* Dynamic wallpaper-based color scheme using Pywal
* Automatic Waybar recoloring
* Dynamic Hyprlock theme
* Wallpaper picker with previews
* Hypridle lock/idle management
* Waybar
* Wofi application launcher
* Kitty terminal
* Fastfetch system information
* Zen Browser (extensions, transparency, sidebar)
* Development Lab (Android emulator, Windows libvirt VM, Linux docker container — Wofi apps + VS Code global tasks)
* Waybar power menu (suspend / reboot / shutdown / lock)
* Separate desktop and laptop host configurations
* Syncthing starts at boot (system service running as the user; existing GUI-managed setup kept as-is)

---

# Desktop Environment

### Components

| Component | Purpose                                   |
| --------- | ----------------------------------------- |
| Hyprland  | Wayland compositor                        |
| Hyprlock  | Lock screen                               |
| Hypridle  | Idle management                           |
| Waybar    | Status bar                                |
| Wofi      | Application launcher                      |
| Kitty     | Terminal                                  |
| Zen Browser | Privacy-focused web browser            |
| Pywal     | Dynamic color generation                  |
| Awww      | Wallpaper daemon                          |
| Fastfetch | System information                        |

---

# Configuration Layout

## Hosts

Machine-specific configuration lives in:

```text
hosts/
```

Currently:

```text
hosts/desktop
hosts/laptop
```

Hosts only contain what is specific to the machine:

* Main NixOS configuration (hostName, swap/LUKS, hardware)
* Hardware configuration

Shared configuration lives in `modules/common.nix`, imported by every host.

---

## Modules

Reusable configuration is organized into:

```text
modules/
```

`modules/common.nix` imports the shared modules used by every host:

* System: bluetooth, nix, boot, networking, locale, users, fonts
* Desktop: hyprland, audio, sddm, environment
* Programs: apps, development, gaming

Hosts import `modules/common.nix` and add only what is host-specific.

### Desktop

```text
modules/desktop/
```

Contains desktop environment-related configuration such as:

* Audio
* Environment
* Hyprland
* SDDM

### Programs

```text
modules/programs/
```

Contains program and software configuration. `laptop.nix` is the one
host-specific module and is only imported by the laptop host.

### System

```text
modules/system/
```

Contains system-level configuration including:

* Boot
* Bluetooth
* Fonts
* Locale
* Networking
* Nix settings
* Users

---

# Development Lab

Dev lab for app/malware development across Android, Windows, and Linux.
Wofi apps: "Android Development", "Windows Development", "Linux Development".
All logic lives in `modules/development/` (scripts, desktop files, tasks, extension lists) —
see `modules/development/README.md` for details.

Sandbox tech: Android = NixOS Android emulator + adb (AVD under `~/.android/avd/`);
Windows = libvirt VM (OVMF + swtpm TPM + virtiofs shared folder) with golden snapshot;
Linux = docker container (Debian + SSH server).

---

# Home Manager

User-level configuration is located in:

```text
home/
```

The main Home Manager configuration is:

```text
home/home.nix
```

It declaratively deploys the configuration directories for:

* Hyprland
* Waybar
* Kitty
* Wofi
* Fastfetch
* OpenCode

Zen Browser is configured through a dedicated Home Manager module (`home/zen.nix`)
that manages the profile, `user.js`, and browser policies (including extensions)
for a declarative, non-personal setup. Personal data such as bookmarks, downloads,
sync username, workspaces, and theme choices remain in the browser.

The Development Lab is configured through its own module (`home/development.nix`),
which deploys the three Wofi drun desktop files and the user-level VS Code tasks
(`Code/User/tasks.json`) — all pointing at `modules/development/` in the repo.

Host-specific behaviour is selected via the `host` specialArg (e.g. `"desktop"`
vs `"laptop"`), which is passed from `flake.nix` into both the NixOS configuration
and the Home Manager configuration.

For Waybar, the config is a shared JSONC file (`home/waybar/config`). On the
desktop the AI toggle element (`custom/ai`) is included; on the laptop it is
stripped out at evaluation time.

---

# Installation

These dotfiles are configured for my own systems, so installation on another machine will likely require modification.

At a minimum, you should:

1. Clone the repository.

```bash
cd ~
git clone <https://github.com/n0mad567/nix-dots.git>
cd <nix-dots>
```

2. Review the host configuration(depending on what type of computer you're on).

```text
hosts/desktop/
```

or:

```text
hosts/laptop/
```

3. Replace the hardware configuration with one generated for your system.

4. Update usernames and home directories.

5. Review disk, bootloader, networking, and user settings before rebuilding.

6. Run the update.sh script in the scripts directory.

For a fresh NixOS installation, make sure you understand every configuration option before applying it.

---