-- Actions for the Sofle LAUNCH layer (hold LOWER + RAISE, then tap a key).
-- The keyboard sends Hyper (Cmd+Ctrl+Opt+Shift) + key; keep these keys in sync with
-- the _LAUNCH layer in ../keymap.c.
require("hs.ipc")
hs.autoLaunch(true)

local hyper = { "cmd", "ctrl", "alt", "shift" }

-- App launcher: Hyper + key opens the app, or focuses it if already running.
local apps = {
    ["1"] = "com.1password.1password",
    c     = "com.microsoft.VSCode",
    d     = "com.jetbrains.datagrip",
    f     = "org.mozilla.firefox",
    g     = "com.mitchellh.ghostty",
    m     = "com.microsoft.Outlook",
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

-- Window switcher: Hyper+Tab opens a searchable list of windows, most recently used first.
-- The previous window is preselected, so Hyper+Tab then Enter jumps back to it.
-- Needs Accessibility permission to read window titles.
local switcherFilter
local switcherWindows = {}

local function getSwitcherFilter()
    if not switcherFilter then
        -- Same app rules as the default filter, but also include minimized/hidden windows.
        -- keepActive tracks windows in the background; otherwise every getWindows() call
        -- rescans all apps, which takes ~3 s.
        switcherFilter = hs.window.filter.copy(hs.window.filter.default):setDefaultFilter({}):keepActive()
    end
    return switcherFilter
end

local windowSwitcher = hs.chooser.new(function(choice)
    local win = choice and switcherWindows[choice.windowID]
    switcherWindows = {}
    if not win then return end
    local app = win:application()
    if app and app:isHidden() then app:unhide() end
    if win:isMinimized() then win:unminimize() end
    win:focus()
end)
windowSwitcher:searchSubText(true)
windowSwitcher:placeholderText("Switch to window…")

hs.hotkey.bind(hyper, "tab", function()
    if not hs.accessibilityState() then
        hs.accessibilityState(true)
        hs.alert.show("Allow Hammerspoon in Accessibility, then reload its config")
        return
    end
    local choices = {}
    switcherWindows = {}
    for _, win in ipairs(getSwitcherFilter():getWindows()) do
        local app = win:application()
        if app then
            local bundleID = app:bundleID()
            local title = win:title()
            switcherWindows[win:id()] = win
            choices[#choices + 1] = {
                text = (title ~= "" and title) or app:name(),
                subText = app:name(),
                image = bundleID and hs.image.imageFromAppBundle(bundleID) or nil,
                windowID = win:id(),
            }
        end
    end
    windowSwitcher:choices(choices)
    windowSwitcher:show()
    if #choices > 1 then windowSwitcher:selectedRow(2) end
end)

-- Start tracking windows at load so the first Hyper+Tab is instant too
if hs.accessibilityState() then getSwitcherFilter() end

-- Mic mute: Hyper+A mutes/unmutes every microphone. While muted, a menu bar icon is shown
-- and microphones that get connected (e.g. a headset) are muted too.
local defaultMic = hs.audiodevice.defaultInputDevice()
local micMuted = defaultMic ~= nil and defaultMic:inputMuted() == true
local micMenu = hs.menubar.new(false)

local function applyMicMute()
    for _, device in ipairs(hs.audiodevice.allInputDevices()) do
        device:setInputMuted(micMuted)
    end
    if micMuted then micMenu:returnToMenuBar() else micMenu:removeFromMenuBar() end
end

local function toggleMic()
    micMuted = not micMuted
    applyMicMute()
    hs.alert.closeAll()
    hs.alert.show(micMuted and "🔇 Mic muted" or "🎙️ Mic on", 1)
end

micMenu:setTitle("🔇")
micMenu:setTooltip("Microphones muted (Hyper+A or click to unmute)")
micMenu:setClickCallback(toggleMic)
if micMuted then micMenu:returnToMenuBar() end

hs.hotkey.bind(hyper, "a", toggleMic)

hs.audiodevice.watcher.setCallback(function(event)
    if micMuted and (event == "dev#" or event == "dIn ") then applyMicMute() end
end)
hs.audiodevice.watcher.start()
