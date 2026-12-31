#!/usr/bin/env bash
set -euo pipefail

DOTFILES_REPO="https://github.com/IanKelwin/my-dotfiles.git"

echo "======================================"
echo "Starting dotfiles installation"
echo "======================================"

# Install required packages
echo "Installing required dependencies..."

sudo apt-get update

sudo apt-get install -y \
    curl \
    git \
    zsh \
    unzip \
    zip \
    tar \
    findutils \
    sed \
    ca-certificates \
    emacs \
    ripgrep \
    fd-find

# ======================================
# Chezmoi
# ======================================

if command -v chezmoi >/dev/null 2>&1; then
    echo "Applying dotfiles with Chezmoi..."
    chezmoi init --apply "$DOTFILES_REPO"
else
    echo "Installing Chezmoi..."

    sh -c "$(curl -fsLS https://chezmoi.io/getlb)" -- \
        init --apply "$DOTFILES_REPO"
fi

# ======================================
# Oh My Zsh
# ======================================

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo "Installing Oh My Zsh..."

    RUNZSH=no CHSH=no \
        sh -c "$(
            curl -fsSL \
            https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh
        )" "" --unattended
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

mkdir -p "$ZSH_CUSTOM/plugins"
mkdir -p "$ZSH_CUSTOM/themes"

# Zsh Autosuggestions
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    echo "Installing Zsh Autosuggestions..."

    git clone --depth=1 \
        https://github.com/zsh-users/zsh-autosuggestions.git \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# Zsh Syntax Highlighting
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    echo "Installing Zsh Syntax Highlighting..."

    git clone --depth=1 \
        https://github.com/zsh-users/zsh-syntax-highlighting.git \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# ======================================
# SDKMAN
# ======================================

export SDKMAN_DIR="$HOME/.sdkman"

if [[ ! -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
    echo "Installing SDKMAN..."

    curl -fsSL \
        "https://get.sdkman.io?ci=true&rcupdate=false" | bash
fi

if [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then

    echo "Initializing SDKMAN..."

    # FIX: SDKMAN accesses variables that may not exist.
    # Temporarily disable nounset to avoid unbound variable errors.
    set +u

    source "$SDKMAN_DIR/bin/sdkman-init.sh"

    # Restore nounset protection.
    set -u

    echo "SDKMAN initialized successfully."

    # ==================================
    # Spring Boot CLI
    # ==================================

    if [[ ! -d "$SDKMAN_DIR/candidates/springboot" ]]; then
        echo "Installing Spring Boot CLI..."
        sdk install springboot
    else
        echo "Spring Boot CLI is already installed."
    fi

else
    echo "ERROR: SDKMAN installation failed."
    exit 1
fi

# ======================================
# Doom Emacs
# ======================================

DOOM_DIR="$HOME/.config/emacs"

if [[ ! -d "$DOOM_DIR/.git" ]]; then
    echo "Cloning Doom Emacs..."

    git clone --depth=1 \
        https://github.com/doomemacs/doomemacs.git \
        "$DOOM_DIR"
else
    echo "Doom Emacs repository already exists."
fi

if [[ ! -f "$DOOM_DIR/init.el" ]]; then
    echo "Installing Doom Emacs..."

    "$DOOM_DIR/bin/doom" install
else
    echo "Doom Emacs is already configured."
fi

# ======================================
# Doom Emacs PATH
# ======================================

touch "$HOME/.zshrc"

DOOM_PATH='export PATH="$HOME/.config/emacs/bin:$PATH"'

if ! grep -qF "$DOOM_PATH" "$HOME/.zshrc"; then
    echo "$DOOM_PATH" >> "$HOME/.zshrc"
fi

export PATH="$DOOM_DIR/bin:$PATH"

# ======================================
# Spaceship Prompt
# ======================================

if [[ ! -d "$ZSH_CUSTOM/themes/spaceship-prompt" ]]; then
    echo "Installing Spaceship Prompt..."

    git clone --depth=1 \
        https://github.com/spaceship-prompt/spaceship-prompt.git \
        "$ZSH_CUSTOM/themes/spaceship-prompt"
fi

ln -sf \
    "$ZSH_CUSTOM/themes/spaceship-prompt/spaceship.zsh-theme" \
    "$ZSH_CUSTOM/themes/spaceship.zsh-theme"

# ======================================
# Set Zsh as default shell
# ======================================

CURRENT_SHELL="$(
    getent passwd "$(id -un)" | cut -d: -f7
)"

ZSH_PATH="$(command -v zsh)"

if [[ "$CURRENT_SHELL" != "$ZSH_PATH" ]]; then
    echo "Setting Zsh as default shell..."

    sudo chsh "$(id -un)" --shell "$ZSH_PATH"
else
    echo "Zsh is already the default shell."
fi

# ======================================
# Finish
# ======================================

echo "======================================"
echo "Dotfiles installation completed!"
echo "======================================"

echo "Chezmoi: $(command -v chezmoi)"
echo "Zsh: $(command -v zsh)"
echo "Emacs: $(command -v emacs)"
echo "SDKMAN: $SDKMAN_DIR"
echo "Doom Emacs: $DOOM_DIR"
echo "Shell: $ZSH_PATH"

echo "======================================"
echo "Open a new terminal to apply changes."
echo "======================================"

exit 0
