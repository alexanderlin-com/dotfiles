-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Monitors are matched by name ("desc:"), not by port, so moving a cable to a
-- different port does not change the layout. Find names with `hyprctl monitors`.
-- Left to right: HP, Samsung ultrawide (primary), ViewSonic. All tops are aligned
-- at y = 0, so the bar lines up across the screens and the ultrawide extends below.
-- The ViewSonic starts at 1920 + 3440 = 5360.
local hp        = "desc:Hewlett Packard HP P231"
local samsung   = "desc:Samsung Electric Company LS34H55xG"
local viewsonic = "desc:ViewSonic Corporation VA2259"

hl.monitor({ output = hp,        mode = "1920x1080",     position = "0x0",    scale = 1 })
hl.monitor({ output = samsung,   mode = "3440x1440@120", position = "1920x0", scale = 1 })
hl.monitor({ output = viewsonic, mode = "1920x1080",     position = "5360x0", scale = 1 })

-- Anything else that gets plugged in is placed automatically.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Primary (middle) monitor lives on 1-8. The side monitors are parked on 9 and 10
-- (keys 9 and 0). Workspaces 2-8 are not pinned, so they open on whichever monitor is focused.
hl.workspace_rule({ workspace = "1",  monitor = samsung,   default = true })
hl.workspace_rule({ workspace = "9",  monitor = hp,        default = true })
hl.workspace_rule({ workspace = "10", monitor = viewsonic, default = true })
