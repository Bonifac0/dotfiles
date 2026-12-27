hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon") -- the wallpaper daemon; it brings back the last wallpaper
    hl.exec_cmd("qs") -- the bar, notifications and the polkit prompt
end)

-- a lock screen that stopped while locked is taken over by a new one instead of leaving a red screen
hl.config({ misc = { allow_session_lock_restore = true } })

-- the settings, Keybinds and calendar windows float, centred; so does the terminal of Update now
hl.window_rule({ name = "sleepyshell-settings-float", match = { class = "^org\\.quickshell$", title = "^Sleepysettings$" }, float = true, center = true })
hl.window_rule({ name = "sleepyshell-keybinds-float", match = { class = "^org\\.quickshell$", title = "^Keybinds$" }, float = true, center = true })
hl.window_rule({ name = "sleepyshell-calendar-float", match = { class = "^org\\.quickshell$", title = "^Calendar$" }, float = true, center = true })
hl.window_rule({ name = "sleepyshell-clipboard-float", match = { class = "^org\\.quickshell$", title = "^Clipboard$" }, float = true, center = true })

-- blur behind the islands and every popup of the shell (their surfaces are named sleepyshell...)
if hl.layer_rule then
    hl.layer_rule({ name = "sleepyshell-blur", match = { namespace = "^sleepyshell.*$" }, blur = true, blur_popups = true, ignore_alpha = 0.1 })
end

-- keys of the shell (a key your config already bound was left out)
hl.bind("SUPER + ESCAPE", hl.dsp.event("sleepyshell:toggle:session")) -- the session menu
hl.bind("SUPER + B", hl.dsp.event("sleepyshell:toggle:clock")) -- the top menu (centre island)
hl.bind("SUPER + SHIFT + V", hl.dsp.event("sleepyshell:toggle:clipboard")) -- clipboard history with image previews

-- the keybinds you add in Sleepysettings (Keybinds tab)
hl.bind("SUPER + slash", hl.dsp.event("sleepyshell:keybinds"))
