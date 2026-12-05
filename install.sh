#!/usr/bin/env bash
# Instala los paquetes y enlaza los dotfiles con GNU Stow.
# Uso: clonar en ~/Dotfiles y ejecutar ./install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config-backup/$(date +%Y%m%d-%H%M)-install"

# Paquetes de Stow (cada uno es <paquete>/.config/...)
STOW_PACKAGES=(btop fastfetch wlogout swaync swayosd wal rofi scripts kitty waybar desktop-integration hypr systemd)

# Carpetas de ~/.config compartidas con otros programas: no se mueven enteras,
# solo los archivos del repo que choquen (stow enlaza archivo a archivo dentro).
SHARED_DIRS=(xdg-desktop-portal systemd)

# Servicios del sistema que se activan (los que no estén instalados se omiten)
SERVICIOS=(docker bluetooth ufw nbfc_service nvidia-powerd)
# Timers de usuario (respaldo.timer solo si el destino ya está configurado, ver paso 2b)
TIMERS_USUARIO=(arch-update)

# Perfil de ventiladores (sistema/nbfc/): solo se instala en este modelo de portátil,
# porque escribe registros del controlador embebido que cambian entre modelos.
NBFC_MODELO="Nitro AN515-43"
NBFC_CFG="Acer Nitro AN515-43 Gaming"

hecho=()   # resumen final

confirmar() {
	local resp
	read -r -p "$1 [s/N] " resp
	[[ "$resp" =~ ^[sSyY]$ ]]
}

es_compartida() {
	local d
	for d in "${SHARED_DIRS[@]}"; do [[ "$1" == "$d" ]] && return 0; done
	return 1
}

# Mueve al respaldo un destino que estorba a stow (archivo, carpeta real o enlace ajeno).
# Si ya es un enlace que apunta dentro del repo, lo deja.
respaldar() {
	local target="$1" rel
	if [[ -L "$target" ]]; then
		[[ "$(readlink -f "$target")" == "$DOTFILES"/* ]] && return 0
	elif [[ ! -e "$target" ]]; then
		return 0
	fi
	rel="${target#"$HOME"/}"
	mkdir -p "$BACKUP/$(dirname "$rel")"
	mv "$target" "$BACKUP/$rel"
	hecho+=("Respaldado: ~/$rel -> $BACKUP/$rel")
}

# ---- 1. Paquetes del sistema ----
if confirmar "¿Instalar los paquetes de paquetes/pacman.txt y paquetes/aur.txt?"; then
	sudo pacman -S --needed - <"$DOTFILES/paquetes/pacman.txt"
	hecho+=("Instalados paquetes de pacman.txt")

	if command -v paru >/dev/null; then
		paru -S --needed - <"$DOTFILES/paquetes/aur.txt"
		hecho+=("Instalados paquetes de aur.txt con paru")
	elif command -v yay >/dev/null; then
		yay -S --needed - <"$DOTFILES/paquetes/aur.txt"
		hecho+=("Instalados paquetes de aur.txt con yay")
	else
		echo "No hay paru ni yay. Instala a mano estos paquetes de AUR:"
		sed 's/^/  /' "$DOTFILES/paquetes/aur.txt"
		hecho+=("AUR omitido: no hay paru ni yay")
	fi
else
	hecho+=("Instalación de paquetes omitida")
fi

# ---- 1b. Servicios y ajustes del sistema (sudo) ----
if confirmar "¿Activar servicios ($(IFS=,; echo "${SERVICIOS[*]}")), grupo docker y perfil de ventiladores?"; then
	# Ventiladores: el perfil va antes de arrancar nbfc_service
	if command -v nbfc >/dev/null && [[ "$(cat /sys/class/dmi/id/product_name 2>/dev/null)" == "$NBFC_MODELO" ]]; then
		sudo install -Dm644 "$DOTFILES/sistema/nbfc/$NBFC_CFG.json" "/var/lib/nbfc/configs/$NBFC_CFG.json"
		printf '{\n  "SelectedConfigId": "%s",\n  "EmbeddedControllerType": "dev_port"\n}\n' "$NBFC_CFG" |
			sudo install -Dm644 /dev/stdin /etc/nbfc/nbfc.json
		hecho+=("Perfil de ventiladores instalado: $NBFC_CFG")
	else
		hecho+=("Perfil de ventiladores omitido (falta nbfc o el portátil no es $NBFC_MODELO)")
	fi

	# Docker sin sudo (vale desde el próximo inicio de sesión)
	if getent group docker >/dev/null && ! id -nG "$USER" | grep -qw docker; then
		sudo usermod -aG docker "$USER"
		hecho+=("Usuario añadido al grupo docker (cierra sesión para que aplique)")
	fi

	for s in "${SERVICIOS[@]}"; do
		if [[ -n "$(systemctl list-unit-files --no-legend "$s.service" 2>/dev/null)" ]]; then
			sudo systemctl enable --now "$s.service"
			hecho+=("Servicio activado: $s")
		else
			hecho+=("Servicio $s no instalado, omitido")
		fi
	done

	# El servicio de ufw solo carga las reglas; el cortafuegos se enciende con "ufw enable"
	if command -v ufw >/dev/null; then
		sudo ufw --force enable >/dev/null
		hecho+=("Cortafuegos ufw encendido")
	fi
else
	hecho+=("Servicios del sistema omitidos")
fi

if ! command -v stow >/dev/null; then
	echo "Falta GNU Stow: sudo pacman -S --needed stow" >&2
	exit 1
fi

# ---- 2. Enlaces con Stow ----
# ~/.config/systemd/user tiene que ser una carpeta real: si stow la enlazara entera al repo,
# los enlaces que crea "systemctl --user enable" acabarían dentro del repo.
mkdir -p "$HOME/.config/systemd/user"
for pkg in "${STOW_PACKAGES[@]}"; do
	src="$DOTFILES/$pkg/.config"
	[[ -d "$src" ]] || { hecho+=("Paquete $pkg no existe, omitido"); continue; }

	for entry in "$src"/* "$src"/.[!.]*; do
		[[ -e "$entry" || -L "$entry" ]] || continue
		name="$(basename "$entry")"
		target="$HOME/.config/$name"
		if [[ -d "$entry" ]] && es_compartida "$name" && [[ -d "$target" && ! -L "$target" ]]; then
			# Carpeta compartida: solo se apartan los archivos que el repo trae
			while IFS= read -r -d '' f; do
				respaldar "$HOME/.config/${f#"$src"/}"
			done < <(find "$entry" \( -type f -o -type l \) -print0)
		else
			respaldar "$target"
		fi
	done

	stow -d "$DOTFILES" -t "$HOME" "$pkg"
	hecho+=("Enlazado: $pkg")
done

# ---- 2b. Timers de usuario ----
systemctl --user daemon-reload
for t in "${TIMERS_USUARIO[@]}"; do
	if [[ -n "$(systemctl --user list-unit-files --no-legend "$t.timer" 2>/dev/null)" ]]; then
		systemctl --user enable --now "$t.timer"
		hecho+=("Timer de usuario activado: $t")
	fi
done
# El respaldo necesita saber a qué disco va: ~/.config/respaldo/destino (local, fuera del repo)
if [[ -f "$HOME/.config/respaldo/destino" ]]; then
	systemctl --user enable --now respaldo.timer
	hecho+=("Respaldo diario activado hacia $(head -n1 "$HOME/.config/respaldo/destino")")
else
	hecho+=("Respaldo diario sin activar: falta ~/.config/respaldo/destino (ver README, sección Respaldo)")
fi

# ---- 3. Colores iniciales (pywal) ----
# waybar, swaync, rofi, kitty y hyprlock importan archivos de ~/.cache/wal: sin ellos fallan
# o salen sin colores. Solo se genera la paleta (-n): el fondo lo pone awww (awww-daemon al iniciar
# Hyprland; Super+W lo cambia con wallchange.sh, que vuelve a pasar por wal).
if [[ ! -f "$HOME/.cache/wal/colors.json" ]]; then
	walldir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/wallpapers"
	primera=""
	if [[ -d "$walldir" ]]; then
		shopt -s nullglob nocaseglob
		imgs=("$walldir"/*.{png,jpg,jpeg,webp})
		shopt -u nullglob nocaseglob
		(( ${#imgs[@]} )) && primera="${imgs[0]}"
	fi
	if ! command -v wal >/dev/null; then
		hecho+=("Aviso: falta pywal (python-pywal16); sin ~/.cache/wal los colores no cargan")
	elif [[ -n "$primera" ]]; then
		wal -i "$primera" -n -e -q
		hecho+=("Paleta pywal generada con $(basename "$primera")")
	else
		hecho+=("Aviso: no hay wallpapers en $walldir; copia alguno y ejecuta: wal -i <imagen> -n -e -q")
	fi
fi
# Acento legible de la barra (lo importan waybar y swayosd); sin él su CSS no carga
if [[ -f "$HOME/.cache/wal/colors.json" && ! -f "$HOME/.cache/wal/colors-waybar-accent.css" ]]; then
	"$DOTFILES/scripts/.config/scripts/wal-accent.sh" && hecho+=("Color de acento de la barra generado")
fi
# Apps Qt/KDE con los colores de pywal (esquema PywalA/PywalB). kdeglobals es compartido:
# también cambia el esquema de la sesión de Plasma. Si falla, no detiene la instalación.
if [[ -f "$HOME/.cache/wal/colors.json" ]] && command -v plasma-apply-colorscheme >/dev/null; then
	if "$DOTFILES/scripts/.config/scripts/wal-kde.sh"; then
		hecho+=("Esquema de color de KDE generado desde pywal y aplicado")
	else
		hecho+=("Aviso: no se pudo aplicar el esquema de KDE (ejecuta ~/.config/scripts/wal-kde.sh)")
	fi
fi

# ---- 3b. Ruta de los colores en waybar ----
# GTK no admite ~ ni $HOME en @import, y una ruta relativa se resuelve desde la carpeta en la
# que se ejecuta waybar (no desde style.css), así que la ruta tiene que ser absoluta.
# El repo trae la de /home/sebastian: si tu usuario es otro, se ajusta aquí.
# Lo mismo para swayosd y wlogout (también GTK).
for css in "$DOTFILES/waybar/.config/waybar/style.css" "$DOTFILES/swayosd/.config/swayosd/style.css" \
	"$DOTFILES/wlogout/.config/wlogout/style.css"; do
	if [[ "$HOME" != "/home/sebastian" ]] && grep -q '/home/sebastian/.cache/wal/' "$css"; then
		sed -i "s|/home/sebastian/.cache/wal/|$HOME/.cache/wal/|g" "$css"
		hecho+=("Ruta de colores ajustada a $HOME en ${css#"$DOTFILES"/} (cambio local, no lo subas al repo)")
	fi
done

# ---- 4. Resumen ----
echo
echo "== Resumen =="
printf '  %s\n' "${hecho[@]}"
[[ -d "$BACKUP" ]] && echo "Respaldo en: $BACKUP"
exit 0
