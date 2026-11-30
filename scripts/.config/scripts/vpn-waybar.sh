#!/bin/bash
# Módulo custom/vpn de waybar: muestra una llave si NetworkManager tiene una VPN o
# WireGuard activa. Sin VPN no imprime nada y el módulo se oculta.

vpns="$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null |
	awk -F: '$NF == "vpn" || $NF == "wireguard" { sub(/:[^:]*$/, ""); print }')"

[[ -z "$vpns" ]] && exit 0

tooltip="VPN activa: ${vpns//$'\n'/, }"
printf '{"text": "󰌆", "tooltip": "%s", "class": "activa"}\n' "${tooltip//\"/\\\"}"
