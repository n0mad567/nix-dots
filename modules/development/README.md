# Development Lab

Declarative dev lab for app/malware development across Android, Windows, and Linux.
Launched from Wofi ("Android Development" / "Windows Development" / "Linux Development").

## Components

| File | Purpose |
| --- | --- |
| `launch.sh <type>` | One script behind all three Wofi apps: workspace, master layout, sandbox, VS Code + kitty |
| `cleanup.sh <type>` | Wipe/reset a sandbox (AVD delete, VM snapshot restore, container remake) |
| `dev-run.sh <type>` | Build/run per type — the target of the global VS Code tasks |
| `windows-vm.sh <setup|restore> [iso]` | Windows VM install + golden snapshot restore |
| `setup.sh <type>` | One-time per-sandbox setup |
| `tasks/global-tasks.json` | User-level VS Code tasks (deployed to ~/.config/Code/User/tasks.json) |
| `vscode/*.json` | Extension lists per type |
| `desktops/*.desktop` | Wofi drun entries (deployed via home-manager xdg.dataFile) |

## Sandbox tech

| Type | Sandbox | Wipe |
| --- | --- | --- |
| Android | NixOS Android emulator (androidenv) + adb | avdmanager delete + create |
| Windows | libvirt VM (OVMF + swtpm TPM + virtio-win + SPICE) | golden snapshot restore |
| Linux | Docker container (Debian + SSH server) | docker rm + docker run |

## Project folders

One folder per type under `~/Projects/`: `windows/`, `android/`, `linux/`.
- Windows: virtiofs shared folder at `~/Projects/windows` (mounted in the VM at `/project`) — fallback SSH/scp
- Linux: docker container mounts `~/Projects/linux` at `/project`
- Android: adb/APK build output — `~/Projects/android`

## Connectivity

- Android: ADB localhost:5555/5556
- Windows: virtiofs shared folder (see Project folders) — fallback SSH/scp
- Linux: docker container with SSH, LAN-reachable (SSH on localhost:2222)

## Notes

- Wofi launchers run under Hyprland's Lua config (0.55+): workspace dispatch uses
  `hl.dsp.focus({ workspace = "empty" })` and layout via `hl.workspace_rule({ workspace = "empty", layout = "master" })`.
- Android requires the full Android SDK (`androidenv.androidPkgs.androidsdk`) from `modules/programs/development.nix`,
  which ships `avdmanager` alongside `adb` and `emulator`.
- virtiofs is added to newly-created Windows VMs at install time; existing VMs need a fresh `setup` to pick it up.
