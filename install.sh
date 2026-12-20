#!/usr/bin/env bash
# Enlaza las configuraciones de este repo a su lugar en el sistema.
# Se puede correr las veces que quieras: si algo ya existe, lo respalda en *.backup-<fecha>.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

# ── common/: macOS, Linux y Windows ───────────────────────────────
# Zed (toda la carpeta: settings.json, keymap.json, themes/, etc.)
link common/zed "$HOME/.config/zed"

# kitty (terminal; macOS y Linux)
link common/kitty "$HOME/.config/kitty"

# ── macos/: solo macOS ────────────────────────────────────────────
if [ "$(uname -s)" = "Darwin" ]; then
  # Rift (gestor de ventanas en mosaico)
  link macos/rift "$HOME/.config/rift"

  # Ajustes del sistema (bordes de ventanas, etc.)
  "$DOTFILES/macos/defaults.sh"
fi
