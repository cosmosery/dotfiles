# Personal Dotfiles & Infrastructure Configs

Multi-machine configurations across macOS (`clarinet`), Ubuntu 26.04 + Hyprland (`freerpcos` / ProBook), OCI (`home`), and Dorm (`dorm` / `dorm-windows` / `dorm-ubuntu`).

## Structure

- `common/` — Shared editor, multiplexer & shell history configs
  - `nvim/` — LazyVim configuration
  - `tmux/` — Nord-themed tmux config (`C-a` prefix)
  - `herdr/` — Nord-themed Herdr configuration + `move-pane.py` (neighbor swap / split-direction rotation)
  - `atuin/config.toml` — Cross-machine encrypted shell history client config (syncs to `oci-home` over Tailscale)
- `macos/` — macOS (`clarinet`) configs
  - `.aerospace.toml` — AeroSpace tiling WM + SketchyBar hooks + per-monitor top gaps
  - `sketchybar/` — Nord-themed SketchyBar config, AeroSpace workspace/app-icon & memory pressure plugins, LaunchAgent
  - `hammerspoon/init.lua` — Vifari, `Cmd+Tab` Vim navigation, `Hyper + T/B/O/K/D/M` one-shot app launcher
  - `karabiner/karabiner.json` — Karabiner-Elements profile, including `Caps Lock` Hyper & hfd.cn knob mappings. Restore to `~/.config/karabiner/karabiner.json`.
  - `macos-defaults.sh` — Reproducible macOS defaults (fast `KeyRepeat`, Dock seal, Menu Bar auto-hide, 3-finger drag, `Ctrl+Cmd` window drag)
  - `.zprofile`, `.zshrc`, `.gitconfig` — Clean deduplicated PATH + `zoxide`, `direnv`, `atuin`, `yazi` (`y`) hooks
- `ubuntu-hyprland/` — Ubuntu 26.04 (`freerpcos`) Nord Hyprland setup
  - `hypr/` — Hyprland `0.53.3` config (AeroSpace-aligned `Alt` bindings), `hyprlock`, `hypridle` (no suspend)
  - `waybar/` — Floating Nord pill bar (`JetBrainsMono Nerd Font`)
  - `fuzzel/`, `mako/`, `waypaper/`, `nwg-displays/`, `fcitx5/` (Hangul + Right-Alt `korean:ralt_hangul`)
  - `applications/` — Patched GNOME Settings (`env -u GTK_THEME XDG_CURRENT_DESKTOP=GNOME`), HyprMod, Waypaper `.desktop` entries
  - `shell/` — `.bashrc`, `.zshrc` (with Atuin sync), `.tmux.conf`, `.gitconfig`
  - `install.sh` — Reproducible Ubuntu bootstrap script
- `infra/` — Docker Compose definitions (public keys / non-secret configs only)
  - `oci-home/atuin/docker-compose.yml` — Self-hosted Atuin sync server + Postgres (Tailscale-only)
  - `oci-home/beszel/compose.yml` — Beszel Hub + Host Agent
  - `probook-freerpcos/portainer-agent/compose.yml`
  - `dorm-rpcoserver/boinc/docker-compose.yml` & `monitoring/docker-compose.yml`

## macOS AeroSpace desk layout

Press `Option+Shift+O` to restore the desk layout on connected displays. Extra tiled windows move to workspaces 2, 6, or 8. The built-in display uses KakaoTalk, Token Monitor, and Apple Music in workspace 9.

From the repository root, install the helper with Xcode's macOS SDK. The binding uses Homebrew's Python 3 and AeroSpace at `/opt/homebrew/bin`. AeroSpace needs Accessibility access to restore minimized windows and position the optional floating panel.

```bash
mkdir -p "$HOME/.config/aerospace"
cp macos/aerospace/restore-desk-layout.py "$HOME/.config/aerospace/"
sdk="$(xcrun --sdk macosx --show-sdk-path)"
xcrun --sdk macosx swiftc -sdk "$sdk" -O macos/aerospace/desk-window-geometry.swift \
  -o "$HOME/.config/aerospace/desk-window-geometry"
```

Use `macos/.aerospace.toml` as `~/.aerospace.toml`, or merge its binding, gaps, and monitor assignments into your active AeroSpace config. Run `aerospace reload-config` after installation. The latest restore result is recorded in `~/.config/aerospace/restore-desk-layout.last.log`.

## macOS Fn shortcuts

- `Fn+J` and `Fn+K` send Page Down and Page Up through the Karabiner profile.
- To open Emoji & Symbols with `Fn+E`, set **System Settings → Keyboard → Press 🌐 key to → Do Nothing**. macOS provides `Fn+E` as a built-in shortcut.

## Quick Restore (Ubuntu 26.04)

```bash
chmod +x ubuntu-hyprland/install.sh
./ubuntu-hyprland/install.sh
```
