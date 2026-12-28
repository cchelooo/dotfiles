#!/usr/bin/env bash
# Deja el sistema listo desde este repo: paquetes, Rust, symlinks, fuentes y ajustes.
# Se puede correr las veces que quieras: lo que ya está listo se salta, y si algo
# ya existe en un destino, se respalda en *.backup-<fecha>.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"

step() { printf '\n==> %s\n' "$1"; }

# link <origen en el repo> <destino en el sistema>
link() {
  local src="$DOTFILES/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok      $dst"
    return
  fi

  # Un symlink viejo hacia este mismo repo (p. ej. tras mover una carpeta) se reemplaza sin respaldo
  if [ -L "$dst" ] && [[ "$(readlink "$dst")" == "$DOTFILES"/* ]]; then
    rm "$dst"
  elif [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="$dst.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$dst" "$backup"
    echo "backup  $dst -> $backup"
  fi

  ln -s "$src" "$dst"
  echo "link    $dst -> $src"
}

# ── Paquetes (macOS: Homebrew + Brewfile) ─────────────────────────
if [ "$OS" = "Darwin" ]; then
  step "Homebrew"
  if ! command -v brew >/dev/null; then
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [ -x "$b" ] && eval "$("$b" shellenv)" && break
    done
  fi
  if command -v brew >/dev/null; then
    brew bundle --file="$DOTFILES/macos/Brewfile"
  else
    echo "Homebrew no está instalado: https://brew.sh (después vuelve a correr este script)"
  fi
fi

# ── Rust (rustup) ─────────────────────────────────────────────────
step "Rust"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
if command -v rustup >/dev/null; then
  echo "ok      rustup $(rustup --version 2>/dev/null | head -n1 | cut -d' ' -f2)"
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
    sh -s -- -y --default-toolchain stable --profile default -c rust-analyzer -c rust-src
fi

# ── common/: macOS, Linux y Windows ───────────────────────────────
step "Configuraciones"
link common/git/.gitconfig "$HOME/.gitconfig"
link common/zed "$HOME/.config/zed"                 # Zed (settings.json, keymap.json, themes/)
link common/kitty "$HOME/.config/kitty"             # kitty (macOS y Linux)
link common/nvim "$HOME/.config/nvim"               # Neovim
link common/zsh/.zshrc "$HOME/.zshrc"               # zsh
link common/starship/starship.toml "$HOME/.config/starship.toml"

# Plugins de zsh que no vienen en Homebrew: se clonan en ~/.local/share/zsh/plugins
clone_plugin() {  # clone_plugin <usuario/repo>
  local dir="$HOME/.local/share/zsh/plugins/${1#*/}"
  if [ -d "$dir/.git" ]; then
    echo "ok      $dir"
  else
    git clone --depth 1 --quiet "https://github.com/$1.git" "$dir"
    echo "clone   $dir"
  fi
}
clone_plugin jirutka/zsh-shift-select

# ── Fuentes ───────────────────────────────────────────────────────
step "Fuentes"
if [ "$OS" = "Darwin" ]; then FONT_DIR="$HOME/Library/Fonts"; else FONT_DIR="$HOME/.local/share/fonts"; fi
mkdir -p "$FONT_DIR"
for f in "$DOTFILES"/common/fonts/*/*.ttf; do
  if cmp -s "$f" "$FONT_DIR/$(basename "$f")"; then
    echo "ok      $(basename "$f")"
  else
    if [ "$OS" = "Darwin" ]; then
      cp -X "$f" "$FONT_DIR/"   # -X: sin atributos extendidos (p. ej. la cuarentena de una descarga)
    else
      cp "$f" "$FONT_DIR/"      # el cp de GNU (Linux) no tiene -X
    fi
    echo "copy    $(basename "$f")"
  fi
done
if [ "$OS" = "Darwin" ]; then
  # macOS no siempre registra solo las fuentes copiadas: se registran explícitamente
  fonts=()
  for f in "$DOTFILES"/common/fonts/*/*.ttf; do fonts+=("$FONT_DIR/$(basename "$f")"); done
  xattr -d com.apple.quarantine "${fonts[@]}" 2>/dev/null || true
  command -v swift >/dev/null && swift "$DOTFILES/macos/register-fonts.swift" "${fonts[@]}"
elif command -v fc-cache >/dev/null; then
  fc-cache -f "$FONT_DIR"
fi

# ── linux/: solo Linux ────────────────────────────────────────────
if [ "$OS" = "Linux" ]; then
  step "Linux"
  link linux/niri "$HOME/.config/niri"       # niri (gestor de ventanas)
  link linux/waybar "$HOME/.config/waybar"   # barra
  link linux/fuzzel "$HOME/.config/fuzzel"   # menú de apps
  link linux/mako "$HOME/.config/mako"       # notificaciones
  link linux/fastfetch "$HOME/.config/fastfetch"  # ficha del sistema
  link linux/kde/Bone.colors "$HOME/.local/share/color-schemes/Bone.colors"  # colores de Dolphin y KDE
  [ -d /run/current-system/sw/share/icons/Chicago95 ] && "$DOTFILES/linux/icons/build" || true  # íconos retro
fi

# ── macos/: solo macOS ────────────────────────────────────────────
if [ "$OS" = "Darwin" ]; then
  step "macOS"
  link macos/rift "$HOME/.config/rift"   # Rift (gestor de ventanas en mosaico)
  "$DOTFILES/macos/defaults.sh"          # Ajustes del sistema
fi

printf '\nListo.\n'
