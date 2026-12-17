<p align="center">
  <a href="docs/img/logo.png"><img src="docs/img/logo.png" width="160" alt="sm64coopdx for webOS logo"></a>
</p>

<p align="center">
  <a href="../../actions/workflows/build.yml"><img src="../../actions/workflows/build.yml/badge.svg" alt="CI"></a>
  <a href="../../releases/latest"><img src="https://img.shields.io/github/v/release/tolgakurtuluss/sm64coopdx-webos" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/webOS-armv7-a50034" alt="webOS armv7">
  <img src="https://img.shields.io/badge/renderer-OpenGL%20ES%202.0-5586a4" alt="OpenGL ES 2.0">
</p>

<h1 align="center">sm64coopdx for LG webOS</h1>
<p align="center"><b>Online co-op Super Mario 64, running natively on LG webOS TVs.</b></p>

> [!NOTE]
> The game is tested on one TV so far (LG 50UN73006LA, webOS 5). The build targets every 32-bit ARM webOS release, but other models are not confirmed yet. If you try it, please [open an issue](../../issues/new) with your TV model and webOS version.

> [!IMPORTANT]
> **No game data is included.** You need your own Super Mario 64 **US** ROM (`.z64`); the game builds its assets from it on the TV. Installing needs a **rooted TV with Homebrew Channel** or Developer Mode.

<p align="center">
  <a href="docs/screenshots/coopnet-rules-on-tv.jpg"><img src="docs/screenshots/coopnet-rules-on-tv.jpg" width="720" alt="sm64coopdx running on an LG webOS TV"></a><br>
  <sub>First run on an LG 50UN73006LA (webOS 5), v0.1.5</sub>
</p>

## Motivation

[sm64coopdx](https://github.com/coop-deluxe/sm64coopdx) is the online co-op version of the Super Mario 64 PC port, with mods, custom characters and up to 16 players. It runs on PCs, but not on a TV. This project builds it as a native webOS app, so it runs on the TV itself: no PC, streaming box or console in between. Plug in a gamepad and play.

## Features

- **Native app:** C code cross-compiled for the TV's ARM CPU and drawn with the TV's own OpenGL ES 2.0 driver. No emulator, no browser.
- **One build for many TVs:** the binary needs only glibc 2.7 and loads the TV's own SDL2, so it is not tied to one model or webOS version.
- **Your ROM, found automatically:** put the ROM on a USB drive and the game picks it up while the "No rom detected" screen is open. It copies the ROM to its save folder, so the drive is needed once.
- **Gamepad, keyboard and remote:** USB or Bluetooth gamepads work out of the box. The remote drives the menus, and **Back** opens the pause menu.
- **Co-op by direct connection:** host or join by IP, with other TVs or with sm64coopdx on PC.
- **Crash reports on the TV:** a crash writes `crash.txt` (registers, stack, backtrace, memory map) next to the game log, so a bug seen on one TV can be fixed.
- **Mods included:** the mods and DynOS packs that ship with sm64coopdx are packaged with the app.

## Supported Hardware

| TV | Status |
|---|---|
| LG 50UN73006LA, webOS 5 (5.6.2) | Working |
| Other LG webOS TVs with a 32-bit ARM build of webOS | Targeted, awaiting reports |

## Installation

### Requirements

- An LG webOS TV, rooted with [Homebrew Channel](https://github.com/webosbrew/webos-homebrew-channel), or in Developer Mode
- Your own Super Mario 64 **US** ROM in `.z64` byte order
- A USB or Bluetooth gamepad (recommended)

### Quick Start

1. Download `com.tk.sm64coopdx_<version>_arm.ipk` from the [latest release](../../releases/latest).
2. Install it with Homebrew Channel, [webOS Dev Manager](https://github.com/webosbrew/dev-manager-desktop), or the webOS CLI:
   ```bash
   ares-install --device tv com.tk.sm64coopdx_<version>_arm.ipk
   ```
3. Copy your ROM to a USB drive, at the top level or in a folder named `sm64coopdx`, and plug the drive into the TV.
4. Start **sm64coopdx**. The first start takes a while, because the assets are built from the ROM.

On a rooted TV you can also copy the ROM over SSH:

```bash
cat "Super Mario 64 (USA).z64" | ssh root@TV_IP_ADDRESS \
  "mkdir -p /media/internal/sm64coopdx && cat > /media/internal/sm64coopdx/sm64-usa.z64"
```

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

On the **TV remote**, the arrows and OK move through menus and **Back** opens the pause menu. In the game the arrows only turn the camera. Every key can be changed in **Options > Controls**.

### Playing together

Use **Direct Connection**. One player hosts with **Host > Direct Connection** (default port `7777`); the others join with **Join > Direct Connection** and the host's IP address. Players on the same home network need nothing else. Over the internet, the host forwards port `7777` on their router.

**CoopNet** is supported as well. Like the other unofficial ports (VR, iOS, Android), this port joins CoopNet as `sm64coop-android`, so its public lobbies are shared with those ports and kept apart from the official PC builds. This follows the sm64coopdx team's advice in [issue #1513](https://github.com/coop-deluxe/sm64coopdx/issues/1513). Private lobbies (with a password) use the official name, so friends on PC and other ports can join those.

### Performance

TV chips are much slower than a PC. On first start (and once after updating to 0.1.7) the port sets lighter defaults: a 30 FPS frame limit, bilinear texture filtering, 3x draw distance and no MSAA. The game itself runs at 30 Hz, so 30 FPS loses no game updates. If your TV keeps up, you can raise these in **Options > Display**.

### Files on the TV

The app runs in the webOS app jail. Its log, `crash.txt`, saves, config and the copied ROM are in:

```
/media/developer/apps/usr/palm/applications/com.tk.sm64coopdx/.sm64coopdx/
```

On another TV, `find / -name sm64coopdx.log 2>/dev/null` shows the folder.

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
| `webos/` | `appinfo.json` and icons |

## How the port works

Most of sm64coopdx builds for ARM as is. These parts needed changes for webOS:

- **Toolchain:** the [buildroot-nc4](https://github.com/openlgtv/buildroot-nc4) webOS SDK (armv7, softfp ABI, glibc 2.12 sysroot). Lua 5.3, libjuice and CoopNet are rebuilt from source, because upstream's ARM libraries are hard-float. libstdc++ and libgcc are linked statically.
- **Graphics:** the OpenGL ES 2.0 renderer, the same path upstream uses for Raspberry Pi. The generated shaders are fixed for Mali's strict GLSL ES compiler (no float and int mixing, no reserved words as names).
- **32-bit sound data:** sm64coopdx ships its sound banks pre-built for 64-bit pointers. `tools/sound_data_to_32bit.py` rewrites the banks and sequence tables into the 32-bit layout at build time.
- **Memory alignment:** the game's memory pools hand out 8-byte-aligned memory on 32-bit ARM, where NEON stores of 8-byte types fault otherwise.
- **SDL:** newer SDL2 functions (controller rumble) are linked weakly, so TVs with an older SDL2 still start the game. The remote's Back key acts as Escape, and the window is always full screen.
- **Menus:** the menu scale on the TV keeps every panel, buttons included, on screen.
- **No libcurl:** the online update check is turned off.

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

## License

The changes in `patches/` are offered under the same terms as sm64coopdx itself. sm64coopdx and the decompilation it builds on keep their own terms.
