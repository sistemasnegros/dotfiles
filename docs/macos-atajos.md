# Atajos de macOS para venir de Linux

`⌘` = Comando · `⌃` = Control · `⌥` = Opción/Alt · `⇧` = Mayús · `Fn` = Función/Globo. En las apps gráficas, copiar, pegar y guardar normalmente usan **Comando**. No sustituyas `Ctrl` por `⌘` en los atajos de Zsh, Kitty o Neovim.

## 1. Cambiar entre apps, ventanas y escritorios

| Quiero… | Pulsa |
| --- | --- |
| Ir a otra **app**, por ejemplo de Kitty al navegador | `⌘ + Tab` |
| Ir a otra **ventana de la misma app**, por ejemplo otra ventana de Kitty | `⌘` + acento grave (`` ` `` en teclado US) |
| Ver todas las ventanas del escritorio | `⌃ + ↑` — Mission Control |
| Ver solo las ventanas de la app actual | `⌃ + ↓` — App Exposé |
| Cambiar de escritorio virtual (Space) | `⌃ + ←` / `⌃ + →`, si hay más de uno |
| Cerrar la pestaña o ventana actual / salir de la app | `⌘ + W` / `⌘ + Q` |
| Minimizar esta ventana / ocultar toda la app | `⌘ + M` / `⌘ + H` |

**Teclado en español:** Apple advierte que la segunda tecla del atajo para ventanas cambia con la distribución. No hace falta intentar escribir un acento grave: si no te funciona, revisa **Ajustes del Sistema → Teclado → Funciones rápidas de teclado**. Para una alternativa inmediata, usa `⌃ + ↓`. Fuentes: [atajos de Apple](https://support.apple.com/es-es/102650), [Mission Control](https://support.apple.com/guide/mac-help/view-open-windows-spaces-mission-control-mh35798/mac) y [Spaces](https://support.apple.com/guide/mac-help/work-in-multiple-spaces-mh14112/mac).

## 2. Maximizar no es lo mismo que pantalla completa

| Quiero… | Pulsa o haz esto |
| --- | --- |
| **Llenar el escritorio** sin irme a otro Space | `Fn + ⌃ + F` (Rellenar) |
| Poner una ventana en la mitad izquierda o derecha | `Fn + ⌃ + ←` / `Fn + ⌃ + →` |
| Distribuir dos ventanas de golpe, empezando por la activa a la izquierda | `Fn + ⌃ + ⇧ + ←` |
| Volver al tamaño anterior al mosaico | `Fn + ⌃ + R` |
| Entrar o salir de **pantalla completa** (Space separado) | `⌃ + ⌘ + F` si la app lo admite |

El mosaico nativo llegó con [macOS Sequoia](https://www.apple.com/newsroom/2024/09/macos-sequoia-is-available-today/). Si no tienes `Fn`/Globo o el atajo no aparece en tu versión, deja el puntero sobre el botón verde o revisa **Ventana → Mover y redimensionar**; si tu versión no ofrece mosaico, puedes redimensionar manualmente. Fuentes: [tabla de mosaico](https://support.apple.com/guide/mac-help/mac-window-tiling-icons-keyboard-shortcuts-mchl9674d0b0/mac) y [ventanas en macOS](https://support.apple.com/guide/mac-help/work-with-app-windows-mchlp2469/mac).

**Ejercicio:** pon Kitty a la izquierda y el navegador a la derecha. Cambia entre ambos con `⌘ + Tab`, vuelve a una segunda ventana de Kitty con `⌘` + la tecla de cambio de ventana y usa *Rellenar* para concentrarte sin salir del escritorio.

## 3. Finder y tareas diarias

| Acción | Atajo |
| --- | --- |
| Abrir una app o buscar un archivo con Spotlight | `⌘ + Espacio` |
| Ir a una ruta en Finder, por ejemplo `~/.config` | `⌘ + ⇧ + G` |
| Previsualizar el archivo seleccionado en Finder | `Espacio` |
| Captura de pantalla / de un área / panel de captura | `⌘ + ⇧ + 3` / `⌘ + ⇧ + 4` / `⌘ + ⇧ + 5` |
| Abrir ajustes de la app activa, cuando esté disponible | `⌘ + ,` |
| Bloquear el equipo | `⌃ + ⌘ + Q` |

Fuente: [lista oficial de Apple](https://support.apple.com/es-es/102650).

## 4. Tu Kitty: pestaña o split no es una ventana de macOS

Estos son atajos de la [copia de `kitty.conf`](../kitty/kitty.conf), no atajos globales. Aplícalos solo cuando estés probando esa copia o ya esté activa:

| Acción en Kitty | Atajo del repo |
| --- | --- |
| Crear un split a la derecha / debajo | `Ctrl + Shift + ,` / `Ctrl + Shift + .` |
| Mover el foco entre splits | `Ctrl + Alt + flechas` |
| Cambiar de pestaña de Kitty | `Ctrl + Shift + ←` / `Ctrl + Shift + →` |
| Alternar entre splits y mostrar un panel a la vez (`stack`) | `Ctrl + Shift + L` |
| Poner título manual a la pestaña | `F2` (prueba `Fn + F2` si tu teclado usa esa tecla para brillo) |

Si uno no funciona, comprueba primero el layout del teclado y si macOS lo intercepta. Cambia solo el atajo que choque, no todo tu mapa de teclas. Si aun así te cuesta manejar ventanas, consulta las [alternativas opcionales](macos-herramientas.md).
