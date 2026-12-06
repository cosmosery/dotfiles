#!/usr/bin/env bash
set -euo pipefail

# Bootstrap Ubuntu 26.04+ development environment + Nord Hyprland desktop
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UBU_DIR="$REPO_DIR/ubuntu-hyprland"

sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
  zsh tmux neovim fzf ripgrep fd-find git-lfs gh lazygit xclip wl-clipboard htop \
  build-essential curl unzip \
  hyprland waybar fuzzel mako-notifier swaybg hyprlock hypridle \
  grim slurp brightnessctl pavucontrol \
  fcitx5 fcitx5-hangul fcitx5-configtool \
  xdg-desktop-portal-hyprland hyprland-qtutils hyprpolkitagent \
  fonts-jetbrains-mono fonts-nanum fonts-font-awesome \
  network-manager-gnome blueman nwg-displays nwg-look \
  gnome-themes-extra adwaita-icon-theme-legacy \
  python3-dev python3-gi python3-cairo \
  pkg-config libcairo2-dev libgirepository-2.0-dev gir1.2-gtk-4.0 gir1.2-adw-1 libadwaita-1-dev

mkdir -p ~/.local/bin ~/.local/share/applications ~/.local/share/fonts/JetBrainsMonoNerd
ln -sf "$(command -v fdfind)" ~/.local/bin/fd

# JetBrainsMono Nerd Font
if [ ! -d ~/.local/share/fonts/JetBrainsMonoNerd ] || [ -z "$(ls -A ~/.local/share/fonts/JetBrainsMonoNerd)" ]; then
  curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
    | tar -xJ -C ~/.local/share/fonts/JetBrainsMonoNerd
  fc-cache -f ~/.local/share/fonts
fi

# uv, pnpm, rust, claude, opencode
command -v uv >/dev/null 2>&1 || curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"
command -v pnpm >/dev/null 2>&1 || sudo npm install -g pnpm || true
[ -f ~/.cargo/bin/cargo ] || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
[ -x ~/.local/bin/claude ] || curl -fsSL https://claude.ai/install.sh | bash
[ -x ~/.opencode/bin/opencode ] || curl -fsSL https://opencode.ai/install | bash

# HyprMod & Waypaper
uv tool install --force --python /usr/bin/python3 git+https://github.com/BlueManCZ/hyprmod.git
hyprmod --install || true
uv tool install --force --python /usr/bin/python3 waypaper || true

# Copy configs
mkdir -p ~/.config/{hypr,waybar,fuzzel,mako,waypaper,fcitx5,herdr,nvim,nwg-displays}
cp -R "$REPO_DIR/common/nvim/." ~/.config/nvim/
cp "$REPO_DIR/common/herdr/config.toml" ~/.config/herdr/config.toml
cp "$REPO_DIR/common/herdr/move-pane.py" ~/.config/herdr/move-pane.py
chmod +x ~/.config/herdr/move-pane.py
sed -i 's/switch_ascii_input_source_in_prefix = true/switch_ascii_input_source_in_prefix = false/' ~/.config/herdr/config.toml

cp -R "$UBU_DIR/hypr/." ~/.config/hypr/
sed -i "s|/home/freerpcos|$HOME|g" ~/.config/hypr/hyprland.conf
cp -R "$UBU_DIR/waybar/." ~/.config/waybar/
cp -R "$UBU_DIR/fuzzel/." ~/.config/fuzzel/
cp -R "$UBU_DIR/mako/." ~/.config/mako/
cp -R "$UBU_DIR/waypaper/." ~/.config/waypaper/
cp -R "$UBU_DIR/fcitx5/." ~/.config/fcitx5/
cp -R "$UBU_DIR/nwg-displays/." ~/.config/nwg-displays/
cp "$UBU_DIR/applications/"*.desktop ~/.local/share/applications/
cp "$UBU_DIR/shell/.tmux.conf" ~/.tmux.conf
cp "$UBU_DIR/shell/.gitconfig" ~/.gitconfig
cp "$UBU_DIR/shell/.zshrc" ~/.zshrc

update-desktop-database ~/.local/share/applications 2>/dev/null || true
gsettings set org.gnome.desktop.interface color-scheme "prefer-dark" 2>/dev/null || true
gsettings set org.gnome.desktop.interface gtk-theme "Yaru-dark" 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme "Yaru" 2>/dev/null || true
gsettings set org.gnome.desktop.interface font-name "Ubuntu Sans 11" 2>/dev/null || true

echo "Bootstrap complete! Log into the Hyprland session from GDM."
