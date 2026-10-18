-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.monitor({ output = "HDMI-A-2", mode = "1920x1080", position = "3840x0", scale = 1 })
hl.monitor({ output = "DP-1", mode = "1920x1080", position = "1920x0", scale = 1 })
hl.monitor({ output = "DP-3", mode = "1920x1080", position = "0x0", scale = 1 })

-- Primary (middle) monitor lives on 1-8. The side monitors are parked on 9 and 10
-- (keys 9 and 0). Workspaces 2-8 are not pinned, so they open on whichever monitor is focused.
hl.workspace_rule({ workspace = "1",  monitor = "DP-1",     default = true })
hl.workspace_rule({ workspace = "9",  monitor = "DP-3",     default = true })
hl.workspace_rule({ workspace = "10", monitor = "HDMI-A-2", default = true })
