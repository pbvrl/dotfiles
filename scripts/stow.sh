#!/usr/bin/env bash

# Symlink dotfiles to where each program expects theirs.

mkdir -p "$HOME/.config/river"
mkdir -p "$HOME/.config/quickshell"
mkdir -p "$HOME/.config/nvim"
mkdir -p "$HOME/.config/fcitx5"
mkdir -p "$HOME/.config/fish"
mkdir -p "$HOME/.config/ghostty"
mkdir -p "$HOME/.config/git"
mkdir -p "$HOME/.config/helix"
mkdir -p "$HOME/.config/lazygit"
mkdir -p "$HOME/.config/yazi"
mkdir -p "$HOME/.claude"
mkdir -p "$HOME/.config/sioyek"
mkdir -p "$HOME/.config/fnott"
mkdir -p "$HOME/.config/sesh"
mkdir -p "$HOME/.config/direnv"
mkdir -p "$HOME/.config/bottom"
mkdir -p "$HOME/.config/qutebrowser"
mkdir -p "$HOME/.config/wezterm"
mkdir -p "$HOME/.local/share/com.pais.handy"
mkdir -p "$HOME/.config/opencode"
mkdir -p "$HOME/.config/opencode/plugin"
mkdir -p "$HOME/.config/mdfried"
mkdir -p "$HOME/.config/tenere"
mkdir -p "$HOME/.config/worktrunk"
mkdir -p "$HOME/.config/herdr"

cd "$HOME/.config/nixos/scripts_as_dotfiles" || exit  
stow --restow river         -t "$HOME/.config/river"
stow --restow quickshell    -t "$HOME/.config/quickshell"
stow --restow lazyvim       -t "$HOME/.config/nvim"
cd "$HOME/.config/nixos/scripts_as_dotfiles/opencode" || exit  
stow --restow plugin       -t "$HOME/.config/opencode/plugin"
cd "$HOME/.config/nixos/dotfiles" || exit  
stow --restow fcitx5        -t "$HOME/.config/fcitx5"
# rm $HOME/.config/fish/config.fish
stow --restow fish          -t "$HOME/.config/fish"
stow --restow ghostty       -t "$HOME/.config/ghostty"
stow --restow git           -t "$HOME/.config/git"
stow --restow helix         -t "$HOME/.config/helix"
stow --restow lazygit       -t "$HOME/.config/lazygit"
stow --restow yazi          -t "$HOME/.config/yazi"
stow --restow tmux          -t "$HOME/"
stow --restow claudecode    -t "$HOME/.claude"
stow --restow sioyek        -t "$HOME/.config/sioyek"
stow --restow fnott         -t "$HOME/.config/fnott"
stow --restow sesh          -t "$HOME/.config/sesh"
stow --restow direnv        -t "$HOME/.config/direnv"
stow --restow bottom        -t "$HOME/.config/bottom"
stow --restow qutebrowser   -t "$HOME/.config/qutebrowser"
stow --restow wezterm       -t "$HOME/.config/wezterm"
stow --restow handy         -t "$HOME/.local/share/com.pais.handy"
stow --restow opencode      -t "$HOME/.config/opencode"
stow --restow mdfried         -t "$HOME/.config/mdfried"
stow --restow tenere        -t "$HOME/.config/tenere"
stow --restow worktrunk     -t "$HOME/.config/worktrunk"
stow --restow herdr         -t "$HOME/.config/herdr"

private_stow=$HOME/.config/nixos/private/scripts/stow.sh
if [ -x "$private_stow" ]; then "$private_stow"; fi
