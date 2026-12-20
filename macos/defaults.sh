#!/usr/bin/env bash
# Ajustes de macOS con `defaults write`. Se puede correr varias veces.
# Los cambios aplican a las apps que se abran después (o tras cerrar sesión).
set -euo pipefail

# Ventanas: bordes menos redondeados (radio 4) y barra lateral sin el estilo "flotante".
defaults write -g NSSplitViewItemSidebarDefaultsToFloatingAppearance -bool false
defaults write -g NSConvolutionOverride1 -float 4

echo "defaults aplicados (reabre las apps para ver los cambios)"
