#!/usr/bin/env bash
# Ajustes de macOS con `defaults write`. Se puede correr varias veces.
# Algunos aplican al tiro (Dock, Finder); otros al reabrir las apps o tras cerrar sesión.
set -euo pipefail

# ── Ventanas ────────────────────────────────────────────────────────
# Bordes menos redondeados (radio 4) y barra lateral sin el estilo "flotante"
defaults write -g NSSplitViewItemSidebarDefaultsToFloatingAppearance -bool false
defaults write -g NSConvolutionOverride1 -float 4
# Color de acento: grafito
defaults write -g AppleAccentColor -int -1

# ── Teclado ─────────────────────────────────────────────────────────
# Repetición rápida al mantener una tecla (menor = más rápido)
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15

# ── Trackpad ────────────────────────────────────────────────────────
# Tocar para hacer clic, y clic con poca presión
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1
defaults write com.apple.AppleMultitouchTrackpad FirstClickThreshold -int 0

# ── Finder ──────────────────────────────────────────────────────────
defaults write -g AppleShowAllExtensions -bool true                  # mostrar extensiones
defaults write com.apple.finder NewWindowTarget -string "PfDe"       # ventana nueva abre el Escritorio
defaults write com.apple.finder FXRemoveOldTrashItems -bool true     # vaciar la papelera a los 30 días

# ── Escritorio ──────────────────────────────────────────────────────
# Ocultar los ítems del escritorio (Ajustes > Escritorio y Dock)
defaults write com.apple.WindowManager HideDesktop -bool true

# ── Dock ────────────────────────────────────────────────────────────
defaults write com.apple.dock autohide -bool true        # ocultar solo
defaults write com.apple.dock tilesize -int 58
defaults write com.apple.dock magnification -bool true   # lupa al pasar el mouse
defaults write com.apple.dock largesize -int 96
defaults write com.apple.dock show-recents -bool false   # sin apps recientes

# Reiniciar Dock y Finder para que tomen los cambios
killall Dock Finder 2>/dev/null || true

echo "defaults aplicados (algunos cambios se ven al reabrir las apps o cerrar sesión)"
