-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.monitor({ output = "HDMI-A-2", mode = "1920x1080", position = "3840x0", scale = 1 })
hl.monitor({ output = "DP-1", mode = "1920x1080", position = "1920x0", scale = 1 })
hl.monitor({ output = "DP-3", mode = "1920x1080", position = "0x0", scale = 1 })

hl.workspace_rule({ workspace = "1", monitor = "DP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-2", default = true })
hl.workspace_rule({ workspace = "3", monitor = "DP-3", default = true })
