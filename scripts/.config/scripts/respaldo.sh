#!/usr/bin/env bash
# Respaldo de datos personales con rsync a otro disco. Lo lanza a diario respaldo.timer (systemd --user).
#
# Config local (fuera del repo, en ~/.config/respaldo/):
#   destino  -> una línea con la carpeta de destino (p. ej. /mnt/datos/Respaldo)
#   incluir  -> opcional: rutas extra, una por línea, relativas a $HOME
# La carpeta de destino debe tener un archivo .respaldo-destino: si el disco no está montado,
# no existe y el script se detiene, en vez de llenar el disco del sistema.
#
# Estructura en el destino:
#   actual/            copia espejo de lo último
#   borrados/<fecha>/  lo que se borró o cambió en cada pasada (se guarda DIAS_BORRADOS días)
#   sistema/           listas de paquetes y servicios, fstab (para reinstalar)
#
# Uso: respaldo.sh [--simular]
set -euo pipefail

CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/respaldo"
DIAS_BORRADOS=30

# Rutas relativas a $HOME. Las carpetas de usuario se piden a xdg-user-dir (están en español).
RUTAS=(
	Proyectos
	"Obsidian Vault"
	Dotfiles
	.ssh .gnupg .pki
	.config
	.local/share/kwalletd .local/share/keyrings .local/share/fish .local/share/applications
	.bashrc .bash_profile .profile .zshrc .zsh_history .gitconfig
)
for xdg in DOCUMENTS PICTURES MUSIC VIDEOS DESKTOP; do
	d="$(xdg-user-dir "$xdg" 2>/dev/null || true)"
	[[ -n "$d" && "$d" != "$HOME" ]] && RUTAS+=("${d#"$HOME"/}")
done

# Lo que se regenera solo o pesa mucho sin aportar (dependencias, builds, cachés)
EXCLUIR=(
	node_modules .pnpm-store .next .turbo .vercel .venv __pycache__
	.cache Cache "Code Cache" GPUCache CacheStorage ScriptCache GrShaderCache DawnCache ShaderCache
	"*.sock"
)

avisar() {
	echo "$1" >&2
	command -v notify-send >/dev/null && notify-send -a Respaldo -u "${2:-normal}" "Respaldo" "$1" || true
}
fallar() { avisar "$1" critical; exit 1; }

simular=()
[[ "${1:-}" == "--simular" ]] && simular=(--dry-run --itemize-changes)

[[ -f "$CONF_DIR/destino" ]] || fallar "Falta $CONF_DIR/destino con la carpeta de destino"
DEST="$(head -n1 "$CONF_DIR/destino")"
[[ -f "$DEST/.respaldo-destino" ]] || fallar "Destino no disponible: $DEST (¿disco sin montar?)"

# Evita dos respaldos a la vez (p. ej. el timer y uno a mano)
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/respaldo.lock"
flock -n 9 || { echo "Ya hay un respaldo en curso"; exit 0; }

if [[ -f "$CONF_DIR/incluir" ]]; then
	while IFS= read -r r; do
		[[ -n "$r" && "$r" != \#* ]] && RUTAS+=("$r")
	done <"$CONF_DIR/incluir"
fi

# Solo las rutas que existen (rsync falla con las que faltan). "/./" marca dónde empieza
# la ruta relativa que --relative recrea en el destino.
fuentes=()
for r in "${RUTAS[@]}"; do
	[[ -e "$HOME/$r" ]] && fuentes+=("$HOME/./$r")
done

excluir=()
for e in "${EXCLUIR[@]}"; do excluir+=(--exclude "$e"); done

fecha="$(date +%Y%m%d-%H%M)"
mkdir -p "$DEST/actual"

echo "Respaldando ${#fuentes[@]} rutas en $DEST"
estado=0
rsync -aHAX --relative --delete --delete-excluded \
	--backup --backup-dir="$DEST/borrados/$fecha" \
	"${excluir[@]}" "${simular[@]}" \
	"${fuentes[@]}" "$DEST/actual/" || estado=$?

# 24 = archivos que desaparecieron mientras se copiaban (normal con apps abiertas)
if (( estado != 0 && estado != 24 )); then
	fallar "rsync terminó con error $estado (ver: journalctl --user -u respaldo)"
fi
(( ${#simular[@]} )) && { echo "Simulación terminada: no se copió nada"; exit 0; }

# Lo necesario para reinstalar el sistema tal cual
mkdir -p "$DEST/sistema"
pacman -Qqne >"$DEST/sistema/pacman.txt"
pacman -Qqme >"$DEST/sistema/aur.txt"
systemctl list-unit-files --state=enabled --no-legend >"$DEST/sistema/servicios.txt"
systemctl --user list-unit-files --state=enabled --no-legend >"$DEST/sistema/servicios-usuario.txt"
cp /etc/fstab "$DEST/sistema/fstab"

# Versiones viejas de lo borrado/cambiado: se guardan DIAS_BORRADOS días
if [[ -d "$DEST/borrados" ]]; then
	find "$DEST/borrados" -mindepth 1 -maxdepth 1 -type d -mtime +"$DIAS_BORRADOS" -exec rm -rf {} +
fi

date '+%F %T' >"$DEST/ultimo-respaldo"
echo "Respaldo terminado: $(du -sh "$DEST/actual" | cut -f1) en $DEST/actual"
