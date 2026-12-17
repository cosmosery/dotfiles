[English](README.md) | [한국어](README.ko.md)

# dotfiles

My setup across four machines connected over Tailscale:

- **clarinet** — MacBook Pro 14 (M1 Pro, macOS) — main daily machine
- **freerpcos** — HP ProBook (Ubuntu 26.04 + Hyprland) — Linux laptop
- **home** — OCI Ubuntu (ARM64) — 24/7 hub (Atuin sync server, Beszel, monitoring)
- **dorm** — home lab server (Ubuntu x86_64)

The goal is simple: keep macOS and Linux feeling roughly the same from the keyboard, stay out of the mouse when possible, and keep shell history synced across all four boxes without sending it to a third-party cloud.

## Layout

```text
common/           Shared configs (LazyVim, tmux, Herdr, Atuin client)
macos/            AeroSpace, SketchyBar, Karabiner, Hammerspoon, shell, defaults, scripts
ubuntu-hyprland/  Hyprland, Waybar, fuzzel, mako, fcitx5, shell, install.sh
infra/            Docker Compose files for home / dorm / probook (no secrets)
```

## macOS (`clarinet`)

### Window management & top bar
- **AeroSpace** (`macos/.aerospace.toml`): i3-style tiling with `Alt` bindings matched to Hyprland on Ubuntu. Workspaces 1–9 are pinned per monitor, KakaoTalk main window tiles while chat popups float, and `Option+Shift+O` runs `macos/aerospace/restore-desk-layout.py` + `desk-window-geometry.swift` to put my 3-monitor desk layout back in place.
- **SketchyBar** (`macos/sketchybar/`): The Dock is hidden (`autohide-delay 1000`) and the native menu bar auto-hides. SketchyBar sits flush inside the MacBook notch (`41pt` tall, `237pt` notch cutout, pure black `#000000` background so the notch disappears into the mini-LED panel).
  - Left: active/occupied workspaces with app icons (`sketchybar-app-font`) and the focused app name.
  - Right: remote node reachability (`home`/`dorm`/`freerpcos`), live network throughput, live CPU and memory-pressure sparkline graphs, volume, battery, instant `EN`/`한` input indicator (`AppleSelectedInputSourcesChangedNotification`), and clock.
  - `plugins/display_filter.sh` automatically turns SketchyBar off on tablet virtual displays (`SideScreen`, `GalaxyTabS9`) where AeroSpace also sets `outer.top = 0`.
- **macOS defaults** (`macos/macos-defaults.sh`): fast key repeat (`KeyRepeat=2`, `InitialKeyRepeat=15`), no press-and-hold accent popup, `Ctrl+Cmd+drag` anywhere to move windows, and sharp square window corners (`NSConvolutionOverride1/2 = 0.01`).

### Keyboard & automation
- **Karabiner-Elements** (`macos/karabiner/karabiner.json`):
  - `Caps Lock` held = Hyper (`Ctrl+Opt+Cmd+Shift`), tapped = Caps Lock.
  - `Right Option + H/J/K/L` = arrow keys (works with `Shift`/`Cmd`/`Ctrl` for selection and line jumps, no conflict with Homerow).
  - `Right Cmd` (and `Right Opt` on the `hfd.cn` external keyboard) = instant `F19` for Korean/English toggle.
  - `Fn+J` / `Fn+K` = Page Down / Page Up.
  - External volume knob (`hfd.cn`): display focus switching, brightness, and browser zoom.
- **Hammerspoon** (`macos/hammerspoon/init.lua`):
  - `Vifari` Spoon for Safari Vim keys.
  - `h/j/k/l` navigation while holding `Cmd+Tab`.
  - `Hyper + T/B/O/K/D/M` to jump straight to `cmux`, `Chrome`, `Obsidian`, `KakaoTalk`, `Discord`, or `Token Monitor`.

### Desk layout helper build

`Option+Shift+O` expects Homebrew `aerospace` and `python3` in `/opt/homebrew/bin`, plus Accessibility access for AeroSpace:

```bash
mkdir -p "$HOME/.config/aerospace"
cp macos/aerospace/restore-desk-layout.py "$HOME/.config/aerospace/"
sdk="$(xcrun --sdk macosx --show-sdk-path)"
xcrun --sdk macosx swiftc -sdk "$sdk" -O macos/aerospace/desk-window-geometry.swift \
  -o "$HOME/.config/aerospace/desk-window-geometry"
```

### Other macOS notes
- **Fn+E for Emoji**: set *System Settings → Keyboard → Press 🌐 key to → Do Nothing* so macOS handles `Fn+E` natively.
- **Tablet second display** (`macos/scripts/tablet-display`): toggles a BetterDisplay 16:10 virtual screen for a Galaxy Tab S9 and points Sunshine at its live `displayID` (`tablet-display on|off|status`).

## Shell & CLI (macOS + Ubuntu)

Both `clarinet` (`macos/.zshrc`) and `freerpcos` (`ubuntu-hyprland/shell/.bashrc`, `.zshrc`) share the same CLI workflow:

- **Atuin** (`common/atuin/config.toml` + `infra/oci-home/atuin/docker-compose.yml`): encrypted shell history synced across all 4 machines via a Tailscale-only Atuin server on `home`. `Ctrl+R` searches globally, `↑` searches the current directory.
- **zoxide** (`z`, `zi`) and **direnv**: fast directory jumps and per-project `.envrc` auto-loading.
- **Yazi** (`y`): terminal file manager; pressing `q` drops the shell into the directory you navigated to.
- **eza** + **fzf-tab** + **bat** (`bcat`): `ls`/`ll`/`lt` with icons and git status, automatic `eza` listing on `cd`/`z`, and fuzzy `Tab` completion with previews.
- **sesh** (`t` in shell, `C-a T` inside tmux): fuzzy switcher across running tmux sessions and zoxide directories.
- **lazydocker** (`ld`), **git-delta** (Nord theme, `rerere.enabled`, `push.autoSetupRemote`), `vim` → `nvim`, and `del` → safe trash (`trash` / `gio trash`).

## Quick Restore (Ubuntu 26.04)

```bash
chmod +x ubuntu-hyprland/install.sh
./ubuntu-hyprland/install.sh
```
