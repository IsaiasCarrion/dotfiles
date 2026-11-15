-- Personal Hyprland keybinding overrides.
--
-- Loaded by ~/.config/hypr/hyprland.lua after Omarchy's defaults, so
-- o.rebind replaces the default chord instead of duplicating it.
--
-- Full width = maximize inside the current workspace, keeping Omarchy's
-- bar/desktop visible. Full screen = Hyprland's real fullscreen.

o.rebind("SUPER + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.rebind("SUPER + ALT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
