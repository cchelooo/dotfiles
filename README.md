# dotfiles

Configuración personal para macOS, Linux y Windows — empezando desde cero.

## Instalación

```bash
git clone https://github.com/cchelooo/dotfiles.git ~/Developer/dotfiles
~/Developer/dotfiles/install.sh
```

`install.sh` crea symlinks desde el sistema hacia este repo, así que cualquier cambio
(por ejemplo, desde los ajustes de Zed) queda directamente aquí, listo para hacer commit.
Si algo ya existía en el destino, se respalda como `*.backup-<fecha>`.

## Contenido

| Carpeta | Destino          | Qué es                                                       |
|---------|------------------|--------------------------------------------------------------|
| `zed/`  | `~/.config/zed`  | Editor Zed (rust-analyzer de rustup vía `path_lookup`)       |
