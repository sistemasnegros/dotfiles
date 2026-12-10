from os.path import basename
from shlex import shlex

from kitty.fast_data_types import get_boss

PROGRAMAS = {"claude", "npm", "nvim", "opencode", "pi", "pnpm", "ssh"}


def on_cmd_startstop(boss, window, data):
    programa = ""
    if data["is_start"]:
        try:
            tokens = shlex(data["cmdline"], posix=True, punctuation_chars=True)
            tokens.whitespace_split = True
            comando = basename(next(tokens, ""))
            if comando in PROGRAMAS:
                programa = comando
        except ValueError:
            pass

    anterior = getattr(window, "_titulo_programa", "")
    window._titulo_programa = programa

    # Al volver al prompt, refrescar también por si cambió la carpeta.
    if programa != anterior or not data["is_start"]:
        if (tab := window.tabref()) is not None:
            tab.mark_tab_bar_dirty()


def draw_title(data):
    tab = get_boss().tab_for_id(data["tab_id"])
    if tab is not None and tab.name:
        return tab.name  # Respeta el nombre manual que pones con F2.

    ruta = data["tab"].active_wd
    carpeta = basename(ruta.rstrip("/")) or ("/" if ruta else "")
    ventana = tab.active_window if tab is not None else None
    programa = getattr(ventana, "_titulo_programa", "")

    return " · ".join(parte for parte in (programa, carpeta) if parte)
