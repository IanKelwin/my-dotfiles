#!/usr/bin/env bash
set -euo pipefail

dotfiles_repo="https://github.com/IanKelwin/my-dotfiles.git"

# Codespaces uses Ubuntu and provides sudo for the codespace user.
if ! command -v zsh >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y zsh
fi

if command -v chezmoi >/dev/null 2>&1; then
  chezmoi init --apply "$dotfiles_repo"
else
  sh -c "$(curl -fsLS https://chezmoi.io/getlb)" -- init --apply "$dotfiles_repo"
fi

# Install Oh My Zsh without changing the shell during its own setup.
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

zsh_custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
mkdir -p "$zsh_custom/plugins" "$zsh_custom/themes"

if [[ ! -d "$zsh_custom/plugins/zsh-autosuggestions" ]]; then
  git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$zsh_custom/plugins/zsh-autosuggestions"
fi

if [[ ! -d "$zsh_custom/plugins/zsh-syntax-highlighting" ]]; then
  git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$zsh_custom/plugins/zsh-syntax-highlighting"
fi
# SDKMAN + Spring Boot CLI
export SDKMAN_DIR="$HOME/.sdkman"

if [[ ! -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
  echo "Installing SDKMAN..."
  curl -s "https://get.sdkman.io?ci=true&rcupdate=false" | bash
fi

source "$SDKMAN_DIR/bin/sdkman-init.sh"

if ! sdk list springboot 2>/dev/null | grep -q 'installed'; then
  echo "Installing Spring Boot CLI..."
  sdk install springboot
else
  echo "Spring Boot CLI is already installed."
fi

# Doom Emacs
DOOM_DIR="$HOME/.config/emacs"

if [[ ! -d "$DOOM_DIR" ]]; then
  echo "Installing Doom Emacs..."

  git clone --depth 1 https://github.com/doomemacs/core "$DOOM_DIR"

  "$DOOM_DIR/bin/doom" install
else
  echo "Doom Emacs is already installed."
fi

# Add Doom CLI to PATH
if ! grep -qF 'export PATH="$HOME/.config/emacs/bin:$PATH"' "$HOME/.zshrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.config/emacs/bin:$PATH"' >> "$HOME/.zshrc"
fi

export PATH="$DOOM_DIR/bin:$PATH"

if [[ ! -d "$zsh_custom/themes/spaceship-prompt" ]]; then
  git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt.git "$zsh_custom/themes/spaceship-prompt"
fi
ln -sf "$zsh_custom/themes/spaceship-prompt/spaceship.zsh-theme" "$zsh_custom/themes/spaceship.zsh-theme"

# Codespaces runs dotfiles as the user; make Zsh the login shell for new terminals.
if [[ "$(getent passwd "$(id -un)" | cut -d: -f7)" != "$(command -v zsh)" ]]; then
  sudo chsh "$(id -un)" --shell "$(command -v zsh)"
fi
