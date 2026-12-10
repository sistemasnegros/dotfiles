# Primer Mac para desarrollar: herramientas opcionales

**Empieza con Neovim, Kitty, Zsh y las herramientas aprobadas de tu primer proyecto.** No necesitas otro editor ni cambiar de terminal para adaptarte a macOS. Para ventanas y búsqueda, prueba primero los [atajos y herramientas nativas](macos-atajos.md).

## Qué tan usadas son

Como referencia, la [analítica anual de casks de Homebrew](https://formulae.brew.sh/analytics/cask-install/365d/) mostró, en la consulta del 10 de diciembre de 2026, unos **547 mil eventos para Docker Desktop**, **392 mil para Ghostty**, **319 mil para iTerm2**, **129 mil para Rectangle**, **127 mil para Raycast** y **65 mil para AltTab**. Son instalaciones, actualizaciones y reinstalaciones reportadas por Homebrew: **no** personas únicas, ni una encuesta de desarrolladores Mac. Para Docker también hay una señal independiente en la [encuesta general de Stack Overflow 2025](https://survey.stackoverflow.co/2025/technology), que no separa el uso en Mac. El orden de abajo es una recomendación para tu flujo, no un ranking.

## Primero: lo necesario para tu primer proyecto

| Herramienta | Cuándo vale la pena |
| --- | --- |
| [Command Line Tools de Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) | Si necesitas el compilador o herramientas de compilación. Comprueba `xcode-select -p` antes de pedir la instalación. No instales Xcode completo solo por usar Git o construir dependencias de Neovim. |
| [Homebrew](https://docs.brew.sh/Installation) | Si TI lo permite y necesitas gestionar paquetes que no entrega el catálogo corporativo. Si ya está, usa `brew --prefix` para localizarlo; no asumas la arquitectura ni instales otra copia. |
| `rg`, `fd`, `fzf`, `lazygit` | Prioriza recuperar lo que ya usas: búsqueda, selección interactiva y Git desde Neovim. No importes `lazycommit` ni configures otro cliente hasta saber que lo necesitas. |
| [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) | Solo si el proyecto usa contenedores y es el runtime aprobado. Antes de instalar, confirma licencia corporativa y arquitectura de las imágenes. [OrbStack](https://docs.orbstack.dev/faq) es otra opción si la empresa la autoriza; no instales ambos por probar. |

Para Node/pnpm, Go, Java/Maven y Python/uv, sigue la [guía de versiones por proyecto](toolchains.md); evita añadir todos los runtimes el primer día.

## Luego: una mejora a la vez

| Si te pasa esto… | Prueba esto primero | Alternativa opcional |
| --- | --- | --- |
| Quieres cambiar por **ventanas**, no por aplicaciones | `⌘` + acento grave para la app actual, o Mission Control para todas. | [AltTab](https://alt-tab.app/faq) si prefieres un selector con ventanas individuales. Pide Accesibilidad; las miniaturas necesitan permiso de grabación de pantalla. Si TI no lo aprueba, conserva los atajos nativos. |
| Acomodas editor y navegador muchas veces al día | Usa el mosaico nativo de macOS. | [Rectangle](https://github.com/rxhanson/Rectangle/) si necesitas otros tamaños o atajos más fáciles de pulsar. Comprueba compatibilidad y permisos antes de instalar. |
| Abres las mismas apps o archivos constantemente | Spotlight con `⌘ + Espacio`. | [Raycast](https://www.raycast.com/faq) si echas de menos acciones o atajos personalizados. Empieza solo por el lanzador; no habilites historial de portapapeles, extensiones de terceros, sincronización ni IA sin autorización. |
| Kitty no está permitido o no se adapta al equipo | Usa Terminal de macOS como alternativa básica. | Si puedes elegir otra terminal, prueba **una**: [iTerm2](https://iterm2.com/features.html) para integración con tmux y paneles, o [Ghostty](https://ghostty.org/docs/features) para pestañas y divisiones nativas. No des por hecho que los atajos o el watcher de Kitty se transfieren. |

**Orden sugerido:** primera semana con herramientas nativas y tu configuración actual; después prueba una sola mejora para el problema que más se repita. Si no te ahorra pasos, no hace falta mantenerla. En el equipo corporativo, no uses cuentas personales ni concedas permisos sensibles como Accesibilidad o grabación de pantalla sin autorización.
