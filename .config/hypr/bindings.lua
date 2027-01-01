-- Personal Hyprland keybinding overrides.
--
-- Se carga desde ~/.config/hypr/hyprland.lua después de los valores por
-- defecto, de modo que o.rebind reemplaza la combinación sin duplicarla.
--
-- Ancho completo = maximizar dentro del workspace actual, manteniendo visible
-- la barra/escritorio. Pantalla completa = fullscreen real de Hyprland.

o.rebind("SUPER + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.rebind("SUPER + ALT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
