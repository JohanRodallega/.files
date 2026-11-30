-- Escritorios: exactamente 6, fijos por monitor
-- https://wiki.hypr.land/configuring/basics/workspace-rules/
--   HDMI-A-1 (principal, derecha): 1, 2, 3 — arranca en el 1
--   eDP-1    (laptop, izquierda):  4, 5, 6 — arranca en el 4
-- persistent: los 6 existen siempre aunque estén vacíos, así waybar muestra siempre
-- 3 puntos por monitor y Super+rueda / el gesto (que solo recorren los existentes
-- del monitor) pasan también por los vacíos.

local monitores = {
	{ salida = "HDMI-A-1", escritorios = { 1, 2, 3 } },
	{ salida = "eDP-1", escritorios = { 4, 5, 6 } },
}

for _, m in ipairs(monitores) do
	for i, ws in ipairs(m.escritorios) do
		hl.workspace_rule({
			workspace = tostring(ws),
			monitor = m.salida,
			default = (i == 1), -- el primero de cada monitor es el de inicio
			persistent = true,
		})
	end
end
