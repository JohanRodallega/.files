#!/bin/bash
# Visualizador de audio para waybar (módulo custom/cava): convierte la salida "raw ascii"
# de cava en barras ▁▂▃▄▅▆▇█. Sale en JSON con clase "sonando" o "silencio": en silencio
# deja barras planas (mismo ancho) para que la píldora no se encoja; style.css las atenúa.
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
# Las barras son caracteres fijos (sin comillas ni barras invertidas): no hace falta escapar.
exec awk -F';' -v n="$barras" '
function salida(texto, clase,    linea) {
	linea = "{\"text\":\"" texto "\",\"class\":\"" clase "\"}"
	if (linea != prev) { print linea; fflush(); prev = linea }
}
BEGIN {
	split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", c, " ")
	plano = ""; for (i = 1; i <= n; i++) plano = plano c[1]
	# Con sleep_timer cava no emite nada hasta que hay audio: mostrar ya las barras planas
	salida(plano, "silencio")
}
{
	s = ""; suma = 0
	for (i = 1; i <= n; i++) { v = $i + 0; suma += v; s = s c[v + 1] }
	if (suma == 0) salida(plano, "silencio")
	else salida(s, "sonando")
}' < <(exec setpriv --pdeathsig KILL cava -p "$conf" 2>/dev/null)
