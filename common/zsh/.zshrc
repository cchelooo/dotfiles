# ~/.zshrc: vive en ~/Developer/dotfiles/common/zsh y ~/.zshrc es un symlink hacia aquí.
# Prompt con Starship y plugins sueltos (sin Oh My Zsh). Funciona en macOS y Linux.

# ── Historial ───────────────────────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # compartir historial entre terminales abiertas
setopt HIST_IGNORE_ALL_DUPS   # no guardar comandos repetidos
setopt HIST_IGNORE_SPACE      # un comando que empieza con espacio no se guarda

# ── Homebrew (macOS ARM / Intel / Linuxbrew) ────────────────────────
# ~/.zprofile ya lo carga en las shells de login; esto cubre las que no lo son.
if [[ -z $HOMEBREW_PREFIX ]]; then
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [[ -x $brew ]] && { eval "$($brew shellenv zsh)"; break; }
  done
fi

# ── Autocompletado ──────────────────────────────────────────────────
[[ -n $HOMEBREW_PREFIX ]] && fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'   # Tab sin importar mayúsculas
zstyle ':completion:*' menu select                       # menú navegable con flechas

# ── Plugins ─────────────────────────────────────────────────────────
# Busca <nombre>/<archivo> en Homebrew, en los paquetes de Linux y en ~/.local/share/zsh/plugins
# (install.sh clona ahí los que no vienen en Homebrew).
plugin_dirs=(
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share}
  /run/current-system/sw/share   # NixOS
  /usr/share/zsh/plugins   # Arch
  /usr/share               # Debian / Ubuntu
  ~/.local/share/zsh/plugins
)
load_plugin() {  # load_plugin <carpeta> <archivo>
  local dir
  for dir in $plugin_dirs; do
    [[ -r $dir/$1/$2 ]] && { source "$dir/$1/$2"; return 0; }
  done
  print -u2 "zshrc: no encontré el plugin $1"
}

load_plugin zsh-autosuggestions zsh-autosuggestions.zsh    # sugiere comandos del historial (→ para aceptar)
load_plugin zsh-shift-select    zsh-shift-select.plugin.zsh # seleccionar con Shift + flechas

# ── Herramientas ────────────────────────────────────────────────────
# zoxide: `cd` recuerda tus carpetas; `cd dotfiles` salta a ~/Developer/dotfiles desde cualquier lado
command -v zoxide >/dev/null && eval "$(zoxide init zsh --cmd cd)"
# fzf: Ctrl+R busca en el historial, Ctrl+T busca archivos
command -v fzf >/dev/null && source <(fzf --zsh)
# Starship: el prompt (config en ~/.config/starship.toml)
command -v starship >/dev/null && eval "$(starship init zsh)"

# ── Teclas ──────────────────────────────────────────────────────────
# La terminal envía códigos y zsh decide qué hace cada uno. Para ver el de una tecla: Ctrl+V y la tecla.
# En Linux, keyd convierte Option+Borrar y Option+←/→ en Ctrl+tecla.
bindkey '^H'      backward-kill-word   # Option+Borrar: borrar una palabra
bindkey '^[[1;5D' backward-word        # Option+←
bindkey '^[[1;5C' forward-word         # Option+→

# ── Resaltado de sintaxis (tiene que ir al final) ───────────────────
load_plugin zsh-syntax-highlighting zsh-syntax-highlighting.zsh
export PATH="$HOME/.local/bin:$PATH"
