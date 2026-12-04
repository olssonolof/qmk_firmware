-- App launcher for the Sofle LAUNCH layer (hold LOWER + RAISE, then tap a key).
-- The keyboard sends Hyper (Cmd+Ctrl+Opt+Shift) + key; keep these keys in sync with
-- the _LAUNCH layer in ../keymap.c.
require("hs.ipc")
hs.autoLaunch(true)

local hyper = { "cmd", "ctrl", "alt", "shift" }

local apps = {
    ["1"] = "com.1password.1password",
    c     = "com.microsoft.VSCode",
    d     = "com.jetbrains.datagrip",
    f     = "org.mozilla.firefox",
    g     = "com.mitchellh.ghostty",
    m     = "com.apple.mail",
    n     = "notion.id",
    s     = "com.tinyspeck.slackmacgap",
    t     = "com.microsoft.teams2",
    v     = "com.cisco.secureclient.gui",
}

for key, bundleID in pairs(apps) do
    hs.hotkey.bind(hyper, key, function()
        hs.application.launchOrFocusByBundleID(bundleID)
    end)
end
