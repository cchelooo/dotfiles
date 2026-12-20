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

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="$dst.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$dst" "$backup"
    echo "backup  $dst -> $backup"
  fi

  ln -s "$src" "$dst"
  echo "link    $dst -> $src"
}

# Zed (toda la carpeta: settings.json, keymap.json, themes/, etc.)
link zed "$HOME/.config/zed"
