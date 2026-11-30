#!/usr/bin/env python3
# Módulo custom/media de Waybar: muestra "artista - título" del reproductor activo (playerctl)

import json
import subprocess

MAX_LEN = 45


def metadata(field):
    return subprocess.check_output(
        ["playerctl", "metadata", field],
        stderr=subprocess.DEVNULL
    ).decode().strip()


try:
    title = metadata("title")
    artist = metadata("artist")
    text = f"{artist} - {title}" if artist else title
except (subprocess.CalledProcessError, FileNotFoundError):
    # Sin reproductor (o sin playerctl): módulo vacío
    text = ""

# Recorta en la barra; el tooltip lleva el texto completo
shown = text[:MAX_LEN - 3] + "..." if len(text) > MAX_LEN else text

print(json.dumps({
    "text": f"🎵 {shown}" if shown else "",
    "tooltip": text
}))
