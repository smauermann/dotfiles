#!/usr/bin/env bash
cd "$(dirname "$0")"
source ../utils.sh

CONFIG_DIR=$HOME/.config
mkdir -p $CONFIG_DIR

# Use the brew zsh as login shell (needs sudo/chsh)
BREW_ZSH=$(brew --prefix)/bin/zsh
if [[ ! -x $BREW_ZSH ]]; then
  echo "error: $BREW_ZSH not found — is zsh installed via brew?" >&2
  exit 1
fi
if ! grep -qxF "$BREW_ZSH" /etc/shells; then
  echo "Adding $BREW_ZSH to /etc/shells"
  echo "$BREW_ZSH" | sudo tee -a /etc/shells
fi
if [[ $SHELL != $BREW_ZSH ]]; then
  echo "Setting login shell to $BREW_ZSH"
  chsh -s "$BREW_ZSH"
fi

# Link configs
safe_link $PWD/starship.toml $HOME/.config/starship.toml
safe_link $PWD/.zshrc $HOME/.zshrc
safe_link $PWD/.zimrc $HOME/.zimrc

# Install zimfw
ZIM_HOME=$HOME/.zim
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  curl -fsSL --create-dirs -o ${ZIM_HOME}/zimfw.zsh \
    https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
fi

# Create ~/.zsh structure (not symlinked, so cache stays out of the repo)
mkdir -p $HOME/.zsh/cache/completions
safe_link $PWD/.zsh/aliases.zsh $HOME/.zsh/aliases.zsh

COMP_DIR=$HOME/.zsh/cache/completions

# Cache brew prefix
brew --prefix > ~/.zsh/cache/brew-prefix

# Generate completions for tools without a zimfw module (zim-kubectl and zim-helm manage their own)
rm -f "$COMP_DIR/_kubectl" "$COMP_DIR/_helm"
export PATH="$HOME/.local/share/mise/shims:$PATH"
if command -v talosctl >/dev/null 2>&1; then
  if comp=$(talosctl completion zsh 2>/dev/null) && [[ -n $comp ]]; then
    printf '%s\n' "$comp" > "$COMP_DIR/_talosctl"
  fi
fi

# Rebuild zcompdump
rm -f ~/.zcompdump*
