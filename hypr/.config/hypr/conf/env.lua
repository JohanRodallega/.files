-- Variables de entorno
-- https://wiki.hypr.land/configuring/core/environment-variables/

-- Cursor (el mismo que usas en KDE)
hl.env("XCURSOR_THEME", "capitaine-cursors-light")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Apps Qt/KDE con el mismo tema, colores y diálogos que en Plasma
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- Apps Electron/Chromium nativas en Wayland
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
