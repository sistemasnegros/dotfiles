# Guía para agentes: configurar estos dotfiles

Trabaja desde la raíz de este repositorio. El objetivo es conservar el flujo de trabajo del usuario en Linux y macOS, no replicar su equipo anterior. Por defecto **trabaja con las copias del repo**; no actives nada en el sistema. Consulta el [README](README.md) para las dependencias y los comandos de prueba. No presupongas que el repo está en `~/dev` ni que Dropbox está instalado.

## 1. Detectar el entorno antes de cambiar nada

- Usa `uname -s` (`Linux` o `Darwin`) y `uname -m`. Si es otro sistema, informa y no apliques una configuración por aproximación.
- **Linux:** identifica la distribución en `/etc/os-release` si existe. Comprueba el gestor de paquetes disponible; no presupongas Arch, `pacman` ni `sudo`. Para el portapapeles, distingue X11 de Wayland si vas a validar `xcopy` o los atajos de Neovim.
- **macOS:** consulta `sw_vers`. Comprueba si la terminal corre bajo Rosetta antes de elegir binarios o comprobar un prefijo. Si Homebrew existe y está autorizado, consulta `brew --prefix` en vez de asumir `/opt/homebrew` o `/usr/local`. Revisa el `PATH` dentro de Kitty si se abre desde Finder: puede diferir del shell de inicio de sesión.
- Inventaría solo lo necesario: `command -v nvim kitty zsh git rg fd fzf` y versiones de las herramientas presentes. Revisa `HOME`, `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, `XDG_CACHE_HOME`, `NVIM_APPNAME`, `KITTY_CONFIG_DIRECTORY` y `ZDOTDIR` cuando apliquen. Inspecciona los destinos y sus enlaces sin seguirlos para escribir; no vuelques todo el entorno ni leas `.env` o material SSH.
- Si es un equipo gestionado o no está clara la política, confirma qué se puede transferir, instalar o descargar. Tener acceso a un repo público no autoriza ejecutar su código, instalar plugins ni usar cuentas personales. No instales paquetes, fuentes o gestores, no uses `sudo`, no ejecutes instaladores remotos y no habilites IA sin autorización.

## 2. Adaptar la copia, una herramienta a la vez

| Herramienta | Qué conservar y qué revisar |
| --- | --- |
| **Neovim (`nvim/`)** | Conserva el tema, los atajos y `lazy-lock.json`. Usa `stdpath()` para configuración, estado y datos, y `PATH` para buscar ejecutables. No importes sesiones ni historiales. En Java, comprueba JDK, lanzador `jdtls` y Lombok solo si hacen falta. No actives Copilot, Copilot Chat u OpenCode por defecto. No confíes automáticamente en `nvim.config.lua` de un proyecto. |
| **Kitty (`kitty/`)** | Conserva `kitty.conf` y `tab_bar.py` juntos; el watcher depende de la integración del shell y de la API de Kitty. Comprueba la fuente Meslo, splits, títulos y portapapeles. En macOS revisa `F1`–`F4`, teclas de función y combinaciones interceptadas por el sistema. Mantén el control remoto desactivado. |
| **Zsh (`zsh/`)** | Deja la lógica común en `.zshrc`; coloca diferencias de plataforma en `linux.zsh` o `darwin.zsh`. Mantén plugins, Powerlevel10k y herramientas opcionales condicionados a su disponibilidad. `xcopy` usa `pbcopy` en macOS y `xclip` en Linux cuando existe; no presupongas que `xclip` funciona en Wayland. Los ajustes personales van fuera del repo en `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/zsh.local.zsh`. |
| **Git (`git/`)** | Valida la regla de exclusión con `git -c core.excludesFile=…` en un repo temporal. No reemplaces el ignore ni el `.gitconfig` existentes. No cambies globalmente la rama inicial ni el modo de `pull`. LazyGit es opcional; no traigas `lazycommit`, identidad, firma o credenciales personales. |

Para Node/pnpm, Go, Java/Maven y Python/uv, usa la [lista de herramientas por proyecto](docs/toolchains.md) antes de proponer versiones o descargas.

Si una dependencia opcional falta, informa qué función queda limitada y sigue con el resto. No copies rutas personales o de trabajo, credenciales, claves, sesiones ni historiales. No introduzcas scripts de sincronización o tareas automáticas de Git.

## 3. Probar antes de activar

1. **Neovim:** valida sintaxis Lua y el lockfile; usa directorios XDG temporales para arrancar la copia. El primer arranque puede descargar plugins, parsers y herramientas o compilar código: no lo ejecutes si esas operaciones no están autorizadas. Comprueba tema, atajo de guardado, completado y, si corresponde, un LSP con un archivo de prueba. Presta atención a que las sesiones se escriban fuera del repo.
2. **Kitty:** apunta `KITTY_CONFIG_DIRECTORY` a la copia. Prueba en una ventana nueva, no reemplaces la configuración activa. Si solo validaste el parser o el watcher con un doble de prueba, no lo presentes como una comprobación gráfica real.
3. **Zsh:** ejecuta `zsh -n` sobre `.zshrc`, `.p10k.zsh` y ambos archivos de plataforma. Para el arranque usa `ZDOTDIR`, `HISTFILE` y caché temporales, como en el README. Comprueba el prompt, completado, aliases y el comportamiento sin dependencias opcionales.

Usa archivos de prueba sin datos de trabajo. Distingue siempre lo comprobado en Linux, lo simulado y lo verificado en una Mac real.

## 4. Activar solo con autorización explícita y con rollback

- Presenta los destinos resueltos antes de actuar. Normalmente son `${XDG_CONFIG_HOME:-$HOME/.config}/nvim` (o el nombre de `NVIM_APPNAME`), `${XDG_CONFIG_HOME:-$HOME/.config}/kitty` (salvo override explícito de Kitty) y `${ZDOTDIR:-$HOME}/.zshrc`. Confirma qué ubicación usa realmente cada aplicación; no reemplaces un directorio entero si es una ubicación compartida. Para Git no enlaces todo un directorio ni sustituyas un archivo de exclusiones existente: sigue el procedimiento del README.
- Por cada herramienta, registra si el destino no existía, era archivo/directorio o era enlace. Si existe, respáldalo con un nombre único sin sobrescribir nada; si es enlace, conserva **el enlace**, sin mover ni tocar su destino, especialmente si apunta a Dropbox. No uses enlaces forzados ni borres directorios para instalar.
- Enlaza el destino al directorio `nvim/` o `kitty/`, o al archivo `zsh/.zshrc`, con una ruta absoluta del repo local. Comprueba desde una sesión nueva. Para revertir, retira solo el enlace nuevo tras comprobar que apunta al repo y restaura el original, o deja el destino ausente si antes no existía.
- Informa qué cambió, qué pruebas se ejecutaron, qué no se pudo validar y dónde quedó cada respaldo. No hagas commit, push, publicación ni transferencia sin autorización. Antes de compartir el repo, revisa los archivos y el historial exactos; `.gitignore` no sustituye esa revisión.
