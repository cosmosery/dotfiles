# Personal Dotfiles & Infrastructure Configs

Multi-machine configurations across macOS (`clarinet`), Ubuntu 26.04 + Hyprland (`freerpcos` / ProBook), OCI (`home`), and Dorm (`dorm` / `dorm-windows` / `dorm-ubuntu`).

## Structure

- `common/` — Shared editor & multiplexer configs
  - `nvim/` — LazyVim configuration
  - `tmux/` — Nord-themed tmux config (`C-a` prefix)
  - `herdr/` — Nord-themed Herdr configuration + `move-pane.py` (neighbor swap / split-direction rotation)
- `macos/` — macOS (`clarinet`) configs
  - `.aerospace.toml` — AeroSpace tiling WM + Sketchybar hooks
  - `karabiner/karabiner.json` — Karabiner-Elements profile, including the hfd.cn knob mappings for display focus, brightness, and browser zoom. Restore to `~/.config/karabiner/karabiner.json`.
  - `.zshrc`, `.gitconfig`
- `ubuntu-hyprland/` — Ubuntu 26.04 (`freerpcos`) Nord Hyprland setup
  - `hypr/` — Hyprland `0.53.3` config (AeroSpace-aligned `Alt` bindings), `hyprlock`, `hypridle` (no suspend)
  - `waybar/` — Floating Nord pill bar (`JetBrainsMono Nerd Font`)
  - `fuzzel/`, `mako/`, `waypaper/`, `nwg-displays/`, `fcitx5/` (Hangul + Right-Alt `korean:ralt_hangul`)
  - `applications/` — Patched GNOME Settings (`env -u GTK_THEME XDG_CURRENT_DESKTOP=GNOME`), HyprMod, Waypaper `.desktop` entries
  - `shell/` — `.bashrc`, `.zshrc`, `.tmux.conf`, `.gitconfig`
  - `install.sh` — Reproducible Ubuntu bootstrap script
- `infra/` — Docker Compose definitions (public keys / non-secret configs only)
  - `oci-home/beszel/compose.yml` — Beszel Hub + Host Agent
  - `probook-freerpcos/portainer-agent/compose.yml`
  - `dorm-rpcoserver/boinc/docker-compose.yml` & `monitoring/docker-compose.yml`

## macOS Fn shortcuts

- `Fn+J` and `Fn+K` send Page Down and Page Up through the Karabiner profile.
- To open Emoji & Symbols with `Fn+E`, set **System Settings → Keyboard → Press 🌐 key to → Do Nothing**. macOS provides `Fn+E` as a built-in shortcut.

## Quick Restore (Ubuntu 26.04)

```bash
chmod +x ubuntu-hyprland/install.sh
./ubuntu-hyprland/install.sh
```
