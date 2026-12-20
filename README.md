<p align="center">
  <a href="docs/img/logo.png"><img src="docs/img/logo.png" width="160" alt="sm64coopdx for webOS logo"></a>
</p>

<p align="center">
  <a href="../../actions/workflows/build.yml"><img src="../../actions/workflows/build.yml/badge.svg" alt="CI"></a>
  <a href="../../releases/latest"><img src="https://img.shields.io/github/v/release/tolgakurtuluss/sm64coopdx-webos" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/tolgakurtuluss/sm64coopdx-webos" alt="License"></a>
  <img src="https://img.shields.io/badge/webOS-armv7-a50034" alt="webOS armv7">
  <img src="https://img.shields.io/badge/renderer-OpenGL%20ES%202.0-5586a4" alt="OpenGL ES 2.0">
</p>

<h1 align="center">sm64coopdx for LG webOS</h1>
<p align="center"><b>Online co-op Super Mario 64, running natively on LG webOS TVs.</b></p>

> [!NOTE]
> The game is play-tested on one TV so far (LG 50UN73006LA, webOS 5). Every build is checked against the libraries of 14 real LG firmware images, from webOS 1.2 (2014) to webOS 11 (2026), and loads on all of them (see [Supported Hardware](#supported-hardware)). If you try it on another TV, please [report how it runs](../../issues/new?template=tv-report.yml): a short form asks for your TV model and webOS version.

> [!IMPORTANT]
> **No game data is included.** You need your own Super Mario 64 **US** ROM (`.z64`, `.n64` or `.v64`); the game builds its assets from it on the TV. Installing needs a **rooted TV with Homebrew Channel** or Developer Mode.

<p align="center">
  <a href="docs/screenshots/coopnet-rules-on-tv.jpg"><img src="docs/screenshots/coopnet-rules-on-tv.jpg" width="720" alt="sm64coopdx running on an LG webOS TV"></a><br>
  <sub>First run on an LG 50UN73006LA (webOS 5), v0.1.5</sub>
</p>

## Motivation

[sm64coopdx](https://github.com/coop-deluxe/sm64coopdx) is the online co-op version of the Super Mario 64 PC port, with mods, custom characters and up to 16 players. It runs on PCs, but not on a TV. This project builds it as a native webOS app, so it runs on the TV itself: no PC, streaming box or console in between. Plug in a gamepad and play.

## Features

- **Native app:** C code cross-compiled for the TV's ARM CPU and drawn with the TV's own OpenGL ES 2.0 driver. No emulator, no browser.
- **One build for every webOS TV:** the binary needs only glibc 2.7 and uses the TV's own SDL2. Functions that older TVs lack are optional, with fallbacks (callback audio for SDL 2.0.0-2.0.2, line-by-line gamepad mappings, window-size display info). CI checks each build against 14 firmware images, webOS 1.2 to 11.
- **Settings that suit your TV:** on first start the game reads the webOS release, model and memory, and picks a low, mid or high performance tier for its graphics defaults.
- **webOS TV mod (Lua):** a built-in mod shows a controls card for gamepad and remote, an optional FPS meter, and what the game knows about the TV (`/tv` in chat). Lua mods can tell they run on a TV: `get_os_name()` returns `"webOS"` and `get_webos_info()` describes the set.
- **Phone page:** the TV shows an address and a 4-digit PIN. Open it on a phone or computer on the same network to upload the ROM and mods, download or restore a save backup, and download the game's logs. No SSH, no PC step.
- **Your ROM, in any byte order:** `.z64`, `.n64` and `.v64` dumps are converted and checked against the US ROM. A USB drive works too: the top level, a `Super Mario 64` or `sm64coopdx` folder, or RetroArch's `roms/n64`. The game copies the ROM to its own folder, so the drive is needed once.
- **Play with the remote:** the arrows move Mario, OK and the colour keys are the action buttons, 2/4/6/8 turn the camera. In menus the remote works as before, and **Back** opens the pause menu, which shows the phone page's address and PIN.
- **Gamepads:** USB or Bluetooth gamepads work out of the box. When LG's virtual gamepads (network input, Magic Remote) show up next to a real one, the real gamepad is used as player 1.
- **Up-to-date SDL:** the app ships [webosbrew's SDL-webOS](https://github.com/webosbrew/SDL-webOS) (2.30), the SDL that Moonlight TV uses. If it can't open the display on a TV, the game starts again on the TV's own SDL and keeps using that.
- **Co-op by direct connection:** host or join by IP, with other TVs or with sm64coopdx on PC.
- **Crash reports on the TV:** a crash writes `crash.txt` (registers, stack, backtrace, memory map) next to the game log, so a bug seen on one TV can be fixed.
- **Mods included:** the mods and DynOS packs that ship with sm64coopdx are packaged with the app.

## Supported Hardware

| TV | Status |
|---|---|
| LG 50UN73006LA, webOS 5 (5.6.2) | Working |
| Other LG webOS TVs | Load check passes (table below), awaiting play reports |

Each build is compared with the libraries found in real LG firmware images (symbol lists from [webosbrew/dev-toolbox-cli](https://github.com/webosbrew/dev-toolbox-cli)). "Loads" means every library and function the game needs is on that release; it is not a play test. "Fallbacks used" lists newer SDL2 functions the TV lacks, which the game replaces at run time.

| webOS | TV year | TV's SDL2 | Loads | Fallbacks used |
|---|---|---|---|---|
| 1.2.0 | 2014 | 2.0.0 | yes | GL_GetDrawableSize, GameControllerAddMappingsFromRW, GameControllerHasRumble, GameControllerRumble, GetQueuedAudioSize, QueueAudio |
| 1.4.0 | 2014 | 2.0.0 | yes | GL_GetDrawableSize, GameControllerAddMappingsFromRW, GameControllerHasRumble, GameControllerRumble, GetQueuedAudioSize, QueueAudio |
| 2.2.3 | 2015 | 2.0.2 | yes | GameControllerHasRumble, GameControllerRumble, GetQueuedAudioSize, QueueAudio |
| 3.4.0 | 2016-17 | 2.0.2 | yes | GameControllerHasRumble, GameControllerRumble, GetQueuedAudioSize, QueueAudio |
| 3.9.2 | 2016-17 | 2.0.4 | yes | GameControllerHasRumble, GameControllerRumble |
| 4.4.2 | 2018-19 | 2.0.4 | yes | GameControllerHasRumble, GameControllerRumble |
| 4.10.0 | 2018-19 | 2.0.4 | yes | GameControllerHasRumble, GameControllerRumble |
| 5.3.1 | 2020 | 2.0.10 | yes | GameControllerHasRumble |
| 6.4.0 | 2021 | 2.0.10 | yes | GameControllerHasRumble |
| 7.4.0 | 2022 | 2.0.14 | yes | GameControllerHasRumble |
| 8.3.0 | 2023 | 2.0.14 | yes | GameControllerHasRumble |
| 9.2.0 | 2024 | 2.0.14 | yes | GameControllerHasRumble |
| 10.2.0 | 2025 | 2.0.14 | yes | GameControllerHasRumble |
| 11.2.0 | 2026 | 2.0.14 | yes | GameControllerHasRumble |

webOS 7 and newer (2022+) number their releases after the year in LG's own docs (webOS 22 = 7.x, webOS 23 = 8.x, and so on). webOS 11 TVs run a 64-bit system but keep the 32-bit libraries this build uses.

## Installation

### Requirements

- An LG webOS TV, rooted with [Homebrew Channel](https://github.com/webosbrew/webos-homebrew-channel), or in Developer Mode
- Your own Super Mario 64 **US** ROM (`.z64`, `.n64` or `.v64`, any file name)
- A phone or computer on the same network as the TV, or a USB drive, to hand over the ROM
- A USB or Bluetooth gamepad (recommended; the remote works too)

### Quick Start

1. Download `com.tk.sm64coopdx_<version>_arm.ipk` from the [latest release](../../releases/latest).
2. Install it with Homebrew Channel, [webOS Dev Manager](https://github.com/webosbrew/dev-manager-desktop), or the webOS CLI:
   ```bash
   ares-install --device tv com.tk.sm64coopdx_<version>_arm.ipk
   ```
3. Start **sm64coopdx**. Without a ROM it shows an address such as `http://192.168.1.20:47830` and a PIN.
4. Open that address on a phone or computer on the same network, enter the PIN and upload your ROM. The game starts on the TV as soon as the ROM checks out. The first start takes a while, because the assets are built from the ROM.

Or put the ROM on a USB drive (top level, a `Super Mario 64` or `sm64coopdx` folder, or RetroArch's `roms/n64`) and plug it in while that screen is open.

### Phone page

The same address works while the game runs; the main menu and the pause menu show it with the PIN. It answers only devices on your local network, and after 5 wrong PINs it waits a minute.

| Section | What it does |
|---|---|
| Game | Upload the ROM (any byte order). It is checked before it is saved. |
| Mods | Upload `.lua` and `.zip` mods (Lua mods, DynOS packs) and remove them. The TV adds them from the main menu, as sm64coopdx doesn't take new mods during a game. |
| Saves | Download a backup zip (save files and settings) or restore one. A restored backup is put in place at the next start. |
| Trouble? | Download the log of this launch, the launch before, and the last crash report. Close the game from the phone. |

The PIN is kept in `transfer_pin.txt` in the game's folder; delete it for a new one.

### Controls

| Gamepad | Keyboard | Action |
|---|---|---|
| Left stick | W A S D | Move |
| A | L | Jump (A) |
| B | , | Punch (B) |
| Left trigger | K | Z (crouch, ground pound) |
| Right shoulder / trigger | Right Shift | R |
| Right stick | Arrow keys | Camera (C buttons) |
| Start | Space | Pause |
| Back / Select | Tab | Player list |

On the **TV remote**:

| Remote | Game |
|---|---|
| Arrows | Move |
| OK or Green | Jump (A) |
| Red | Punch (B) |
| Yellow | Z (crouch, ground pound) |
| Blue | R (camera mode) |
| 2 / 8 / 4 / 6 | Camera up / down / left / right (C buttons) |
| 0 or Play | Start |
| Back | Pause menu, and back in menus |

In menus, chat and text boxes the arrows and OK work as usual. **Options > Controls > Play with the TV remote** turns the game mapping off, for example when a keyboard is plugged in. Every key can be changed in **Options > Controls**.

### Playing together

Use **Direct Connection**. One player hosts with **Host > Direct Connection** (default port `7777`); the others join with **Join > Direct Connection** and the host's IP address. Players on the same home network need nothing else. Over the internet, the host forwards port `7777` on their router.

**CoopNet** is supported as well. Like the other unofficial ports (VR, iOS, Android), this port joins CoopNet as `sm64coop-android`, so its public lobbies are shared with those ports and kept apart from the official PC builds. This follows the sm64coopdx team's advice in [issue #1513](https://github.com/coop-deluxe/sm64coopdx/issues/1513). Private lobbies (with a password) use the official name, so friends on PC and other ports can join those.

> [!NOTE]
> Joining someone else's CoopNet lobby can fail with "Failed to join the lobby!". The CoopNet server turns a join away when the lobby's host runs a build it recognises and the joining build isn't one of them, and this port is not on that list. **Hosting works**: start a lobby from the TV and friends can join it. Direct Connection works too.

### Performance

TV chips are much slower than a PC. On first start the port reads the TV's webOS release and memory and sets lighter defaults for its tier. Every tier uses a 30 FPS frame limit and no MSAA; the game itself runs at 30 Hz, so 30 FPS loses no game updates.

| Tier | Which TVs | Texture filtering | Draw distance |
|---|---|---|---|
| Low | webOS 1-4, or under 1.2 GB of memory | Nearest | 1x |
| Mid | webOS 5-6 | Bilinear | 1.5x |
| High | webOS 7 (2022) and newer, 1.8 GB or more | Bilinear | 3x |

Settings you changed before (from 0.1.7) are kept. If your TV keeps up, raise them in **Options > Display**. The game log names the tier it picked.

### Files on the TV

The easiest way to get the logs is the phone page's **Trouble?** section. The app runs in the webOS app jail. Its log (`sm64coopdx.log`, and `sm64coopdx-previous.log` from the launch before), `crash.txt`, saves, config and the copied ROM are in:

```
/media/developer/apps/usr/palm/applications/com.tk.sm64coopdx/.sm64coopdx/
```

On another TV, `find / -name sm64coopdx.log 2>/dev/null` shows the folder.

## Modding on the TV

sm64coopdx is moddable with Lua, like Roblox and Garry's Mod. The [Lua documentation](https://github.com/tolgakurtuluss/sm64coopdx/blob/main/docs/lua/lua.md) covers the API, hooks and examples; the [C documentation](https://github.com/tolgakurtuluss/sm64coopdx/tree/main/docs/c) is for changes to the game itself. Mods in the app's `mods` folder work on the TV as on a PC.

The port adds two things for mods:

| Function | On webOS | Elsewhere |
|---|---|---|
| `get_os_name()` | `"webOS"` | `"Windows"`, `"Linux"`, ... |
| `get_webos_info()` | e.g. `webOS 5.3.1, 1536 MB RAM, SDL 2.0.10, mid tier` | `""` (missing in official builds, so check it is not `nil`) |

```lua
-- name: TV hello
if get_os_name() == "webOS" and get_webos_info ~= nil then
    djui_popup_create("Playing on " .. get_webos_info(), 2)
end
```

The built-in **webOS TV** mod (`mods/webos-tv.lua`, added by [the patch](patches/sm64coopdx-webos.patch)) is turned on once on first start and can be turned off in **Mods**. It uses the documented Lua API only: `HOOK_ON_HUD_RENDER` and `djui_hud_*` for the controls card and FPS meter, `hook_mod_menu_*` for its settings, `mod_storage_*` to remember them, and `hook_chat_command` for `/tv`. When a TV hosts with it on, players on PC download it too; it does nothing outside webOS.

## Building from Source

```bash
git clone https://github.com/tolgakurtuluss/sm64coopdx-webos.git
cd sm64coopdx-webos
scripts/build.sh      # → dist/com.tk.sm64coopdx_<version>_arm.ipk
```

Needs a Linux x86_64 host with `git curl make python3 gcc hexdump tar node npm`. The script downloads the webOS SDK and the pinned sm64coopdx source, applies `patches/sm64coopdx-webos.patch`, builds the static libraries and packs the app with LG's `ares-package`. The packaging step checks the `.ipk` and refuses to ship any ROM file.

| Path | What it holds |
|---|---|
| `patches/` | Changes to sm64coopdx (the `TARGET_WEBOS=1` make target) |
| `scripts/build.sh` | Full build: SDK, sources, libraries, game, package |
| `scripts/build-deps.sh` | Lua, libjuice and CoopNet for armv7 softfp |
| `scripts/make-ipk.sh` | Stages the app and packs it with `ares-package` |
| `scripts/embed-page.py` | Builds the phone page into the game as a C string |
| `scripts/hbc-manifest.py` | Writes the Homebrew Channel manifest for a release |
| `webos/` | `appinfo.json` and icons |
| `compat/` | Firmware symbol lists and the load check CI runs on every build |

## How the port works

Most of sm64coopdx builds for ARM as is. These parts needed changes for webOS. The phone page, the remote mapping, ROM conversion, USB folders and the bundled SDL in 0.3.0 follow ideas from [Web Mario 64](https://github.com/pustal/Web-Mario-64) by pustal, written anew for this port (no code was copied).

- **Toolchain:** the [buildroot-nc4](https://github.com/openlgtv/buildroot-nc4) webOS SDK (armv7, softfp ABI, glibc 2.12 sysroot). Lua 5.3, libjuice and CoopNet are rebuilt from source, because upstream's ARM libraries are hard-float. libstdc++ and libgcc are linked statically.
- **Graphics:** the OpenGL ES 2.0 renderer, the same path upstream uses for Raspberry Pi. The generated shaders are fixed for Mali's strict GLSL ES compiler (no float and int mixing, no reserved words as names).
- **32-bit sound data:** sm64coopdx ships its sound banks pre-built for 64-bit pointers. `tools/sound_data_to_32bit.py` rewrites the banks and sequence tables into the 32-bit layout at build time.
- **Memory alignment:** the game's memory pools hand out 8-byte-aligned memory on 32-bit ARM, where NEON stores of 8-byte types fault otherwise.
- **SDL across webOS releases:** when it falls back to the TV's own SDL2, the game uses the SDL2 that ships on each TV (2.0.0 on webOS 1 up to 2.0.14 on webOS 7-11). Functions added after SDL 2.0.0 are linked weakly and checked at run time: without `SDL_QueueAudio` (before 2.0.4) sound goes through an audio callback with its own ring buffer, without `SDL_GameControllerAddMappingsFromRW` the gamepad database is added line by line, and rumble is skipped when the TV's SDL has none. The remote's Back key (scancode 482, or AC_BACK on older SDLs) acts as Escape, and the window is always full screen.
- **Knowing the TV:** `webos_info.c` reads the webOS release (`/var/run/nyx/os_info.json`, or `/etc/starfish-release` on old sets), the model, `/proc/meminfo` and the SDL version, writes them to the log and picks the performance tier.
- **Load check:** `compat/check-compat.py` reads the binary's needed libraries and symbols (with glibc versions) and compares them with 14 firmware images. CI fails if any release can no longer load the game, and the table goes into the release notes.
- **Menus:** the menu scale on the TV keeps every panel, buttons included, on screen.
- **No libcurl:** the online update check is turned off.
- **Phone page:** `webos_transfer.c` is a small web server on its own thread (port 47830, or the next free one) with a page built in from `webos_transfer_page.html`. Uploads are written to files first; mods are handed to sm64coopdx's own importer on the main thread, from the main menu only. `webos_rom.c` converts `.n64` and `.v64` dumps and checks the MD5 of the US ROM.
- **Remote:** `gfx_sdl.c` maps the remote's keys to the game's default keyboard bindings while no menu, chat or text box is open, and remembers what each pressed key became so its release always matches.
- **Bundled SDL with a way back:** the game's DT_RPATH is `$ORIGIN/lib`, where SDL-webOS 2.30 sits (DT_RPATH, because webOS starts apps with `LD_LIBRARY_PATH` set to the TV's libraries, which would win over RUNPATH). `webos_sdl.c` writes a marker before opening the display and removes it once the window is up. If the display can't be opened, or a start died with the marker still there, the game starts itself again with the TV's own SDL in `LD_PRELOAD` and remembers that in `use-tv-sdl`. Delete that file to try the bundled SDL again.
- **CoopNet in the log:** the CoopNet library is built with its logging on, and the game writes the lobbies it lists, each join and each error number to `sm64coopdx.log`.

## Release Process

1. Bump `version` in `webos/appinfo.json`.
2. Add a `## <version>` section to `CHANGELOG.md`; it becomes the release notes.
3. Push to `main`. CI builds the `.ipk`, creates the tag `v<version>` and publishes the release. A push without a version bump only produces a build artifact.

## Acknowledgements

- [sm64coopdx](https://github.com/coop-deluxe/sm64coopdx) by the coop-deluxe team, built on the [sm64 decompilation](https://github.com/n64decomp/sm64) and sm64ex.
- [buildroot-nc4](https://github.com/openlgtv/buildroot-nc4) and the [webOS Homebrew](https://www.webosbrew.org) community.
- Rucadi's [webos-apps](https://github.com/Rucadi/webos-apps), a reference for SDL and GLES packaging on webOS.

## Disclaimer

This is an independent fan project. It is not affiliated with or endorsed by Nintendo, LG Electronics or the coop-deluxe team. Super Mario 64 is a trademark of Nintendo. No copyrighted game data is distributed: you provide your own ROM.

## Contributing

Testing on more TVs helps most: [report how it runs on yours](../../issues/new?template=tv-report.yml). For code changes, [CONTRIBUTING.md](CONTRIBUTING.md) explains how the patch is kept and how a build is checked. Security problems go through [SECURITY.md](SECURITY.md).

## License

- **The port's own files** (build and packaging scripts, the compatibility checker, the webOS app files and icons, and the new files the patch adds such as `webos_info.c` and the `webos-tv.lua` mod) are under the [MIT License](LICENSE).
- **Changes to existing sm64coopdx files** in `patches/` stay under sm64coopdx's own terms. sm64coopdx does not publish a license file, and nothing here grants more rights to its code.
- **The `.ipk` also contains** coopnet (AGPL-3.0), libjuice (MPL-2.0), Lua, miniz and JSON for Modern C++ (MIT). Their license texts are packed into the app under `licenses/`, and [THIRD_PARTY.md](THIRD_PARTY.md) lists every part with its source. This repository is their corresponding source.
- **`compat/webos-firmware-symbols.json.gz`** is reduced from [webosbrew/dev-toolbox-cli](https://github.com/webosbrew/dev-toolbox-cli) data under the [Apache License 2.0](compat/LICENSE-APACHE-2.0).
