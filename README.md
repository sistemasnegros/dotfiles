# Dotfiles

Repositorio local para configuraciones de Linux y macOS: `nvim/`, `kitty/`, `zsh/` y una base opcional de `git/`. Las copias se prueban sin reemplazar las configuraciones activas. No hay sincronización con Dropbox. Si más adelante la configuración activa apunta al repo, los cambios guardados aparecerán en Git sin hacer copias; el commit solo los registra en el historial.

Si vas a pedirle a un agente de IA que prepare otra máquina, empieza por [AGENTS.md](AGENTS.md): incluye detección del sistema, permisos, pruebas y respaldo antes de activar cualquier configuración.

## Primeros pasos en macOS

- [Atajos de macOS](docs/macos-atajos.md): cambiar de app, ventana o escritorio; maximizar, organizar ventanas y usar tus atajos de Kitty.
- [Herramientas opcionales en macOS](docs/macos-herramientas.md): qué probar primero y qué dejar para cuando haga falta.

## Neovim

Se mantienen el tema, los atajos, las especificaciones de plugins, `lazy-lock.json`, la configuración LSP y los snippets. No se copian sesiones, cachés, historiales de chat ni credenciales. Las sesiones nuevas se guardan bajo `stdpath('state')/sessions/`. `coc-settings.json` y `actions.json` se dejan en el origen: pertenecen a plugins desactivados y el primero incluye un diccionario personal.

### Prueba sin reemplazar la configuración activa

Tras autorizar las dependencias de terceros, ejecutar desde `~/dev/dotfiles`:

```sh
trial=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-nvim.XXXXXXXX")
mkdir -p "$trial/config"
cp -R nvim "$trial/config/nvim"
env NVIM_APPNAME=nvim XDG_CONFIG_HOME="$trial/config" XDG_DATA_HOME="$trial/data" \
  XDG_STATE_HOME="$trial/state" XDG_CACHE_HOME="$trial/cache" nvim
```

La primera ejecución puede descargar lazy.nvim, plugins, parsers y herramientas de Mason, y ejecutar pasos de compilación. La prueba escribe en el directorio temporal; puede eliminarse tras cerrar Neovim. Abrir primero archivos de prueba sin datos de trabajo. No crear el enlace a `~/.config/nvim` hasta validar la copia y guardar un respaldo de la configuración anterior.

### Dependencias y comprobaciones en macOS

- La configuración de origen usa API de Neovim 0.12+ y la copia se probó con Neovim 0.13 de desarrollo en Linux. La compatibilidad con otra versión y con macOS queda por comprobar.
- Base: Git, `curl`, `tar`, compilador C y CLI `tree-sitter` (la configuración de parsers pide 0.26.1 o superior). `rg`, `fd` y una Nerd Font ayudan a reproducir la búsqueda y la apariencia. `lazygit`, `kitty` y `uuidgen` respaldan atajos opcionales.
- Según el proyecto: Node/npm para herramientas web y la vista previa de Markdown; herramientas Go (`gopls`, `goimports`, `gofmt`, `golangci-lint`); formateadores adicionales como `stylua`, `google-java-format` y `sleek`. Mason pide `jsonls` y `clangd`, y la integración de Conform pide `prettier`.
- Java: instalar un JDK compatible con JDT LS y poner `jdtls` en el `PATH` de Neovim (también sirve el lanzador de Mason). El lanzador selecciona la configuración de plataforma. Para Lombok se detecta `lombok.jar` al lado del lanzador real o puede indicarse con `DOTFILES_JDTLS_LOMBOK`. Los workspaces de JDT LS van en `stdpath('state')/jdtls/`.
- Comprobar tema, iconos, `<Space>ss`, portapapeles, `:checkhealth`, búsqueda, completado, LSP y formateo en archivos de prueba. `<Space>vv` requiere que `kitty` esté en `PATH`.
- El override opcional de TypeScript en `nvim.config.lua` solo ejecuta Lua si Neovim confía en el archivo. No aprobarlo en proyectos no revisados.

### Integraciones de IA (desactivadas por defecto)

Solo si están autorizadas: `DOTFILES_NVIM_COPILOT=1` habilita Copilot y su fuente de completado; `DOTFILES_NVIM_COPILOT_CHAT=1` habilita además el chat cuando Copilot está activo; `DOTFILES_NVIM_OPENCODE=1` habilita OpenCode. Definir estas variables localmente, no guardar credenciales ni historial en el repo.

## Kitty

La copia conserva `MesloLGLDZ Nerd Font`, los atajos de splits y pestañas, y `tab_bar.py` para el título con carpeta y programa activo. El control remoto está desactivado; solo habilitarlo si hay un uso concreto y permitido.

Para una prueba interactiva desde el repo, con Kitty y la fuente ya instalados:

```sh
KITTY_CONFIG_DIRECTORY="$PWD/kitty" kitty
```

Probar los splits con `Ctrl+Shift+,` y `Ctrl+Shift+.`, la navegación, el título automático al ejecutar `nvim` y el título manual con `F2`. En macOS comprobar también el comportamiento de las teclas de función y si algún atajo lo intercepta el sistema.

## Zsh

`zsh/.zshrc` es común; carga `darwin.zsh` o `linux.zsh` según el sistema. Conserva el perfil de Powerlevel10k de `zsh/.p10k.zsh` y carga Oh My Zsh, fzf y los plugins de edición si están instalados. La configuración también arranca sin ellos. No descarga plugins ni gestiona claves SSH. No copia aliases SSH personales, interfaces de red, rutas de trabajo ni carga `~/.env`.

Para probar desde el repo sin tocar `~/.zshrc` ni su historial:

```sh
trial=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-zsh.XXXXXXXX")
ln -s "$PWD/zsh/.zshrc" "$trial/.zshrc"
env ZDOTDIR="$trial" HISTFILE="$trial/.zsh_history" XDG_CACHE_HOME="$trial/cache" \
  XDG_CONFIG_HOME="$trial/config" ZSH_CACHE_DIR="$trial/omz-cache" zsh
```

Validar prompt, completado, `Ctrl+B`, `Ctrl+A` y, con `fzf` disponible, sus atajos interactivos. `xcopy` usa `pbcopy` en macOS y `xclip` en Linux si está disponible. El archivo opcional `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/zsh.local.zsh` permite ajustes por equipo; debe quedarse fuera del repo.

## Git y LazyGit

`git/ignore` contiene la regla revisada para `**/.claude/settings.local.json`. No se activa automáticamente. Desde la raíz del repo puedes probarla en un repositorio temporal, sin modificar la configuración global:

```sh
trial=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-git.XXXXXXXX")
git -C "$trial" init --quiet
git -C "$trial" -c core.excludesFile="$PWD/git/ignore" check-ignore -v -- \
  .claude/settings.local.json ejemplo/.claude/settings.local.json
```

Si decides activarla, comprueba primero el origen del ajuste `core.excludesFile` con `git config --show-origin --get core.excludesFile`, y revisa también el archivo de ignore predeterminado `${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore` si el ajuste no está definido. Si ya hay reglas, incorpora solo la nueva al archivo autorizado; no lo sustituyas ni sobrescribas su configuración.

En Linux usabas `init.defaultBranch=master` y `pull.rebase=true`. Aquí quedan documentados, no se aplican globalmente. Respeta la rama y la estrategia de integración del equipo. La identidad, firma y autenticación se configuran por separado con los datos aprobados; no se guardan en el repo.

**LazyGit es opcional** para el atajo de Neovim. La configuración principal de Linux no tenía ajustes activos; no hace falta copiarla. No se incluye `lazycommit`, su prompt, su caché de modelos ni el ajuste `LG_CONFIG_FILE` personal.

## Herramientas por proyecto

Consulta [Herramientas de desarrollo](docs/toolchains.md) para detectar qué versiones pide cada repo de Node/pnpm, Go, Java/Maven o Python/uv, y qué validar sin copiar credenciales ni herramientas instaladas.

Antes de publicar o transferir, revisar la lista exacta de archivos y el historial que se compartiría. `.gitignore` no sustituye esa revisión.
