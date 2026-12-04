# Sofle (odon-mac): setup, build, flash & app launcher

How to set everything up again on a new Mac. This covers the QMK toolchain used to
build and flash the Sofle firmware, and Hammerspoon for the app-launcher layer.

## Quick facts

| | |
|---|---|
| Keyboard | Sofle rev1, split ([SofleKeyboard](https://github.com/josefadamcik/SofleKeyboard)) |
| QMK keyboard target | `sofle/rev1` |
| Keymap | [`keyboards/sofle/keymaps/odon-mac`](keyboards/sofle/keymaps/odon-mac) |
| Controller bootloader | **Atmel DFU**, shown as `ATm32U4DFU` on USB. Set with `BOOTLOADER = atmel-dfu` in the keymap's [`rules.mk`](keyboards/sofle/keymaps/odon-mac/rules.mk) |
| Enter bootloader | Press the reset button on the half **once** |
| Firmware repo | <https://github.com/olssonolof/qmk_firmware> (branch `master`) |

## Software needed

| Software | Used for | Install | Link |
|---|---|---|---|
| Homebrew | Package manager used by the installers below | See link | <https://brew.sh> |
| QMK CLI, compilers (`avr-gcc`, `arm-none-eabi-gcc`) and flashing tools (`dfu-programmer`, `avrdude`, …) | `qmk compile` / `qmk flash` | `curl -fsSL https://install.qmk.fm \| sh` | <https://docs.qmk.fm/newbs_getting_started> |
| Hammerspoon | Turns the keyboard's Hyper+key into "open app" | `brew install --cask hammerspoon` | <https://www.hammerspoon.org/> |
| QMK Toolbox *(optional)* | Graphical flasher, an alternative to `qmk flash` | `brew install --cask qmk-toolbox` | <https://github.com/qmk/qmk_toolbox> |

## 1. Install QMK and clone the firmware

```sh
# Homebrew (skip if already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# QMK CLI + toolchains + flashing tools
# (installs to ~/.local/bin and ~/Library/Application Support/qmk)
curl -fsSL https://install.qmk.fm | sh

# Restart the terminal. If `qmk` is still not found, add it to PATH:
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc

# Clone my fork to ~/qmk_firmware and fetch all submodules
qmk setup olssonolof/qmk_firmware -y
# (Already cloned somewhere else? Use: qmk setup -y -H /path/to/qmk_firmware)

# Set the default keyboard and keymap so plain `qmk compile` / `qmk flash` work
qmk config user.keyboard=sofle/rev1 user.keymap=odon-mac

# Sanity check
qmk doctor
qmk compile
```

`qmk doctor` may warn about uncommitted changes or a missing `upstream` remote. Both are
harmless. To sync with official QMK later, add the remote:
`git remote add upstream https://github.com/qmk/qmk_firmware.git`.

## 2. Flash the keyboard

1. Plug the USB cable into the half you want to flash.
2. Run `qmk flash`. It builds first, then waits for the bootloader.
3. Press the reset button on that half **once**. Flashing takes about 10 s, then the half
   restarts and types again.
4. Move the cable to the other half and repeat.

Example output:

```text
Flashing for bootloader: atmel-dfu
Bootloader not found. Make sure the board is in bootloader mode. See https://docs.qmk.fm/#/newbs_flashing
 Trying again every 0.5s (Ctrl+C to cancel)............
Bootloader Version: 0x00 (0)
Erasing flash...  Success
Programming 0x6680 bytes...
Success
Validating...  Success
0x6680 bytes written into 0x7000 bytes memory (91.52%).
```

Notes:

- If the defaults aren't set, run `qmk flash -kb sofle/rev1 -km odon-mac`.
- The DFU bootloader never times out. After pressing reset, the half stays unresponsive
  until it's flashed or unplugged. Unplug and replug it to recover.
- The built firmware is `sofle_rev1_odon-mac.hex` in the repo root (gitignored). You can
  also flash that file with QMK Toolbox.

## 3. App launcher (hold LOWER + RAISE)

Holding LOWER + RAISE turns on the `_LAUNCH` layer, using QMK's
[Tri Layer](https://docs.qmk.fm/features/tri_layer). Most keys send
**Hyper** (Cmd+Ctrl+Opt+Shift) + key. Hammerspoon catches that and either opens the app
(or switches to it if it's already open) or runs the action.

| Key | Action |
|---|---|
| `1` | 1Password |
| `4` | Screenshot of a selection (Cmd+Shift+4, handled by macOS) |
| `5` | Screenshot toolbar (Cmd+Shift+5, handled by macOS) |
| `Tab` | Window switcher: a searchable list of all windows, most recent first. The previous window is preselected, so `Tab` then `Enter` jumps back to it. Type to filter by title or app name |
| `T` | Microsoft Teams |
| `A` | Mute/unmute all microphones. A 🔇 icon shows in the menu bar while muted (click it to unmute). Mics plugged in while muted are muted too. This is the system mute, which is separate from Teams' own mute button |
| `S` | Slack |
| `D` | DataGrip |
| `F` | Firefox |
| `G` | Ghostty |
| `C` | Visual Studio Code |
| `V` | Cisco Secure Client |
| `N` | Notion |
| `M` | Microsoft Outlook |

The key mapping lives in two files that must stay in sync:

- [`keymap.c`](keyboards/sofle/keymaps/odon-mac/keymap.c): the `[_LAUNCH]` layer (`HYPR(KC_x)` keycodes)
- [`hammerspoon/init.lua`](keyboards/sofle/keymaps/odon-mac/hammerspoon/init.lua): maps each key to an app bundle ID or an action

### Set up Hammerspoon

```sh
brew install --cask hammerspoon
mkdir -p ~/.hammerspoon
ln -sfn ~/qmk_firmware/keyboards/sofle/keymaps/odon-mac/hammerspoon/init.lua ~/.hammerspoon/init.lua
open -a Hammerspoon
```

- The config is a symlink to the file in this repo, so it's versioned with the keymap.
- `init.lua` makes Hammerspoon start at login (`hs.autoLaunch(true)`) and enables the
  `hs` command-line tool (`require("hs.ipc")`).
- The window switcher needs **Accessibility** permission to read window titles:
  System Settings → Privacy & Security → Accessibility → turn on Hammerspoon.
  Then reload the config (`hs -c 'hs.reload()'`). The app keys and mic mute work without it.

Check that the hotkeys are registered (`✧` means Hyper) and that Accessibility is granted:

```sh
hs -c 'for _,h in ipairs(hs.hotkey.getHotkeys()) do print(h.idx) end'
# ✧1 ✧A ✧C ✧D ✧F ✧G ✧M ✧N ✧S ✧T ✧V ✧TAB
hs -c 'print(hs.accessibilityState())'
# true
```

### Example: add Spotify on `P`

1. Find the app's bundle ID:

   ```sh
   osascript -e 'id of app "Spotify"'
   # com.spotify.client
   ```

2. In `keymap.c`, inside `[_LAUNCH]`, find the second row and replace the 5th `XXXXXXX`
   on the right half (the `P` position) with `HYPR(KC_P)`. Also update the ASCII
   diagram above the layer.
3. In `hammerspoon/init.lua`, add an entry to `apps`:

   ```lua
   p     = "com.spotify.client",
   ```

4. Reload Hammerspoon: `hs -c 'hs.reload()'`, or use the menu bar icon → Reload Config.
5. Flash both halves with `qmk flash` (see step 2).

## Troubleshooting

| Symptom | Fix |
|---|---|
| `qmk: command not found` | Run `export PATH="$HOME/.local/bin:$PATH"` or restart the terminal |
| `qmk flash` keeps printing `Bootloader not found` | The half isn't in bootloader mode. Press reset once on the plugged-in half. Check with `ioreg -p IOUSB -w0 \| grep -i dfu`, which should show `ATm32U4DFU` |
| `qmk flash` says `Waiting for USB serial port` | It's using the Pro Micro (Caterina) bootloader. Make sure `BOOTLOADER = atmel-dfu` is in the keymap's `rules.mk` |
| Keyboard half dead after pressing reset | It's in the DFU bootloader. Flash it, or unplug and replug |
| Build fails with `lib/lufa/LUFA/makefile: No such file or directory` | Submodules are missing. Run `qmk git-submodule` |
| Launcher keys do nothing | Hammerspoon isn't running (`open -a Hammerspoon`) or the config has an error. Open the Hammerspoon Console from the menu bar icon |
| A launcher key opens nothing | Check the bundle ID with `osascript -e 'id of app "Name"'` |
| Window switcher shows "Allow Hammerspoon in Accessibility" | Grant Accessibility (see "Set up Hammerspoon"), then reload the config |
| Mic mute doesn't affect a mic | Some devices (e.g. the iPhone Continuity mic) don't support system mute. Check with `hs -c 'for _,d in ipairs(hs.audiodevice.allInputDevices()) do print(d:name(), d:inputMuted()) end'`, where `nil` means unsupported |
| Anything else | Run `qmk doctor` |

## Links

- QMK: [Setting up your environment](https://docs.qmk.fm/newbs_getting_started)
- QMK: [Flashing from the command line](https://docs.qmk.fm/newbs_flashing#flash-your-keyboard-from-the-command-line)
- QMK: [Bootloaders, Atmel DFU](https://docs.qmk.fm/flashing#atmel-dfu)
- QMK: [CLI configuration (`qmk config`)](https://docs.qmk.fm/cli_configuration)
- QMK: [Tri Layer](https://docs.qmk.fm/features/tri_layer)
- QMK: [Modifier keycodes (`HYPR`, `LSG`)](https://docs.qmk.fm/keycodes#modifiers)
- [QMK Toolbox](https://github.com/qmk/qmk_toolbox)
- [Hammerspoon](https://www.hammerspoon.org/), [Getting started](https://www.hammerspoon.org/go/),
  [`hs.hotkey`](https://www.hammerspoon.org/docs/hs.hotkey.html),
  [`hs.application`](https://www.hammerspoon.org/docs/hs.application.html)
- [Homebrew](https://brew.sh), [Hammerspoon cask](https://formulae.brew.sh/cask/hammerspoon)
- [Sofle keyboard](https://github.com/josefadamcik/SofleKeyboard)
- [My firmware fork](https://github.com/olssonolof/qmk_firmware)
