# dotfiles

Configuración personal para macOS, Linux y Windows — empezando desde cero.

## Instalación en un Mac nuevo

1. Instalar [Homebrew](https://brew.sh).
2. Clonar y correr el instalador:

   ```bash
   git clone https://github.com/cchelooo/dotfiles.git ~/Developer/dotfiles
   ~/Developer/dotfiles/install.sh
   ```

3. Iniciar sesión en GitHub: `gh auth login`.
4. Activar Rift: `rift service install && rift service start`, dar el permiso que pide macOS
   (Privacidad y seguridad) y luego `rift service restart`.
5. Opcional, a mano (pide contraseña de administrador): en Privacidad y seguridad >
   System & App Protection Override, botón ⓘ de Rift y de Claude, apagar la Live Activity.
6. Los reemplazos de texto (Ajustes > Teclado) no están en el repo porque tienen datos personales.

`install.sh` se puede correr las veces que quieras. Hace esto:

- **macOS:** instala todo lo del [`macos/Brewfile`](macos/Brewfile) con `brew bundle`.
- **Rust:** instala rustup (stable + rust-analyzer + rust-src) si no está.
- **Configuraciones:** crea symlinks desde el sistema hacia este repo, así que cualquier cambio
  (por ejemplo, desde los ajustes de Zed) queda directamente aquí, listo para hacer commit.
  Si algo ya existía en el destino, se respalda como `*.backup-<fecha>`.
- **Plugins de zsh** que no están en Homebrew (`zsh-shift-select`): los clona en `~/.local/share/zsh/plugins`.
- **Fuentes:** copia `common/fonts/` a `~/Library/Fonts` (macOS, y las registra con
  `macos/register-fonts.swift`) o a `~/.local/share/fonts` (Linux).
- **macOS:** aplica [`macos/defaults.sh`](macos/defaults.sh), incluido el fondo `common/bg/lain-1.jpg`.

## Contenido

| Ruta                   | Destino                   | Sistema     | Qué es                                                          |
|------------------------|---------------------------|-------------|-----------------------------------------------------------------|
| `common/git/.gitconfig`| `~/.gitconfig`            | Todos       | Nombre, email privado de GitHub, `gh` como credenciales         |
| `common/zed/`          | `~/.config/zed`           | Todos       | Editor Zed (tema "Bone", Terminus, rust-analyzer de rustup)     |
| `common/nvim/`         | `~/.config/nvim`          | Todos       | Neovim 0.12+ (tema "bone"; Rust, JS/TS, Python, C/C++)          |
| `common/sonora/themes/` | se copia a `%APPDATA%\sonora\themes` | Windows | Tema "Bone" para Sonora; en `settings.toml`: `theme = "bone"` y `backdrops = false` (sin degradados) |
| `common/noxmera/bone.json` | Ajustes > Appearance > Import theme | Windows | Tema "Bone" para Noxmera Launcher |
| `common/rustyfiles/themes/Bone/` | se copia a `%APPDATA%\rustyfiles\themes` o `~/.config/rustyfiles/themes` | Windows/Linux | Tema "Bone" para rustyfiles, con el tema claro; en `settings.toml`: `theme_folder = "Bone"` y `windows_file_explorer_theme = true` (menos redondeos) |
| `common/kitty/`        | `~/.config/kitty`         | macOS/Linux | Terminal kitty (extras en `macos.conf` y `linux.conf`)          |
| `common/zsh/.zshrc`    | `~/.zshrc`                | macOS/Linux | zsh: historial, autocompletado, plugins, zoxide, fzf            |
| `common/starship/`     | `~/.config/starship.toml` | Todos       | Prompt Starship minimalista: ícono de carpeta, nombre y ›       |
| `common/fonts/`        | se copian                 | Todos       | OpenMono Nerd (licencia OFL, ver `OFL.txt` y `NERD-FONTS.md`)   |
| `common/bg/`           | fondo de pantalla         | Todos       | Fondos (`lain-1.jpg` es el que pone `defaults.sh`)              |
| `linux/niri/`          | `~/.config/niri`          | Linux       | niri, gestor de ventanas (atajos de Rift con Option)            |
| `linux/waybar/`, `fuzzel/`, `mako/` | `~/.config/...` | Linux   | Barra, menú de apps y notificaciones para niri                  |
| `linux/fastfetch/`, `kde/` | `~/.config/fastfetch`, `~/.local/share/color-schemes` | Linux | Ficha del sistema y colores "bone" para apps de KDE |
| `linux/icons/build` | `~/.local/share/icons/Bone95` | Linux | Íconos retro: Chicago95 más las apps que le faltan |
| `linux/helium/`        | `chrome://extensions`     | Linux       | Tema "Bone" para Helium (Load unpacked)                         |
| `macos/Brewfile`       | `brew bundle`             | macOS       | Paquetes y apps de Homebrew (incluye bacon y cargo-edit)        |
| `macos/helium/`        | `chrome://extensions`     | macOS       | Tema "Bone" para Helium en el Mac (Load unpacked)               |
| `macos/rift/`          | `~/.config/rift`          | macOS       | Rift, gestor de ventanas en mosaico (atajos con Option)         |
| `macos/defaults.sh`    | se ejecuta                | macOS       | Apariencia, teclado, trackpad, Finder, capturas, Dock, fondo    |
