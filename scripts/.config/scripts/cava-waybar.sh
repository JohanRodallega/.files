#!/bin/bash
# Visualizador de audio para waybar (módulo custom/cava): convierte la salida "raw ascii"
# de cava en barras ▁▂▃▄▅▆▇█. Imprime una línea vacía (módulo oculto) cuando no suena nada.
# Si cava no está instalado sale sin imprimir nada: el módulo queda oculto y no gasta CPU.

command -v cava >/dev/null || exit 0

barras=10
conf="${XDG_RUNTIME_DIR:-/tmp}/cava-waybar.conf"

# Config propia generada aquí (no toca ~/.config/cava, que es la de usar cava en la terminal).
# Se escribe aparte y se renombra: hay una barra por monitor y arrancan a la vez.
cat >"$conf.$$" <<EOF
[general]
bars = $barras
framerate = 30
# Tras 2 s de silencio cava deja de calcular (casi 0 % de CPU) hasta que vuelve el audio
sleep_timer = 2

[input]
method = pipewire
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
bar_delimiter = 59
frame_delimiter = 10
EOF
mv -f "$conf.$$" "$conf"

# Este proceso se convierte en awk (exec) y cava corre como su hijo con --pdeathsig:
# cuando waybar cierra el módulo (aunque sea con SIGKILL), el kernel mata también a cava.
# Así no quedan procesos cava huérfanos al reiniciar waybar.
# awk traduce cada frame "0;3;7;...;" a barras y solo imprime cuando cambia algo.
exec awk -F';' -v n="$barras" '
BEGIN { split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", c, " ") }
{
	s = ""; suma = 0
	for (i = 1; i <= n; i++) { v = $i + 0; suma += v; s = s c[v + 1] }
	if (suma == 0) s = ""          # silencio: línea vacía oculta el módulo
	if (s != prev) { print s; fflush(); prev = s }
}' < <(exec setpriv --pdeathsig KILL cava -p "$conf" 2>/dev/null)
