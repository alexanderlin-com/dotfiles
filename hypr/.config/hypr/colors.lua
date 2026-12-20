-- Colors of the active theme, Noct or Lux. scripts/theme.sh switches it by
-- pointing themes/active.lua at themes/noct.lua or themes/lux.lua. Those come
-- from the noct-theme repo (./install.sh hyprland).
-- Noct is the fallback, so a fresh clone loads before theme.sh has run.
local dir = os.getenv("HOME") .. "/.config/hypr/themes/"
local chunk = loadfile(dir .. "active.lua") or assert(loadfile(dir .. "noct.lua"))
return chunk()
