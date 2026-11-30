#!/usr/bin/env bash
# Añade a pacman.txt y aur.txt los paquetes instalados a mano que aún no están en las listas.
# No quita nada solo: lo que está en las listas pero ya no está instalado solo se avisa,
# porque puede ser una dependencia que se quiere asegurar (p. ej. jq, que usan los scripts).
# Los paquetes de ignorar.txt no se añaden nunca (instalados pero fuera de esta config).
# Uso: ~/Dotfiles/paquetes/actualizar.sh
set -euo pipefail
export LC_ALL=C

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IGNORAR="$DIR/ignorar.txt"

ignorados() { [[ -f "$IGNORAR" ]] && grep -v -e '^#' -e '^$' "$IGNORAR" | sort -u || true; }

actualizar() {
	local lista="$1" instalados="$2" nuevos sobran
	touch "$lista"
	nuevos="$(comm -23 <(sort -u <<<"$instalados") <(sort -u "$lista") | comm -23 - <(ignorados))"
	sobran="$(comm -13 <(pacman -Qq | sort -u) <(sort -u "$lista"))"

	if [[ -n "$nuevos" ]]; then
		echo "Añadidos a $(basename "$lista"):"
		sed 's/^/  + /' <<<"$nuevos"
		sort -u "$lista" - <<<"$nuevos" -o "$lista"
	else
		echo "$(basename "$lista"): sin paquetes nuevos"
	fi
	if [[ -n "$sobran" ]]; then
		echo "En $(basename "$lista") pero no instalados (bórralos a mano si ya no los quieres):"
		sed 's/^/  - /' <<<"$sobran"
	fi
}

actualizar "$DIR/pacman.txt" "$(pacman -Qqne)"
actualizar "$DIR/aur.txt" "$(pacman -Qqme)"
