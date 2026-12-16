# sm64coopdx for LG webOS

A native webOS port of [sm64coopdx](https://github.com/coop-deluxe/sm64coopdx)
(online co-op Super Mario 64 PC port), packaged as an `.ipk` for rooted LG TVs
with Homebrew Channel.

**No game data is included.** On first start the game looks for *your own*
Super Mario 64 (US) ROM and builds its assets from it on the TV.

> Status: early. Builds and packages cleanly; on-TV testing is in progress.

## What the port does

- Cross compiled with the [buildroot-nc4](https://github.com/openlgtv/buildroot-nc4)
  webOS SDK (armv7, softfp, glibc 2.12 sysroot). The binary only needs
  glibc 2.7 symbols, so it is not tied to one TV or one webOS version.
- Uses the TV's own `libSDL2` and `libGLESv2` (OpenGL ES 2.0 renderer, the
  same path upstream uses for Raspberry Pi). Newer SDL2 functions (controller
  rumble) are linked weakly, so older webOS releases with an older SDL2 still
  load the game.
- libstdc++/libgcc, Lua 5.3, libjuice and CoopNet are linked statically and
  rebuilt for the TV's softfp ABI (upstream's ARM libraries are hard-float).
- No libcurl dependency: the online update check is disabled on webOS.
- Remote **Back** acts as Escape (pause menu, back in menus). The window is
  always full screen.

## Install

1. Install `com.tk.sm64coopdx_*_arm.ipk` with Homebrew Channel or
   `ares-install`.
2. Copy your own `Super Mario 64 (U) [!].z64` (US, `.z64` byte order) to a USB
   drive, either at the top level or in a folder named `sm64coopdx`.
3. Plug the drive into the TV and start **sm64coopdx**. The game keeps looking
   for the ROM while the "No rom detected" screen is shown, then copies it to
   its save folder, so the drive is only needed once.

Save data, config, mods and the copied ROM go to the first writable folder of:
`$SM64COOPDX_SAVEPATH`, `/media/internal/sm64coopdx`, `$HOME/.sm64coopdx`,
`<app folder>/userdata`.

A Bluetooth or USB gamepad is recommended. The TV remote can drive menus.

## Online play

- **Direct connection** (host IP + port) works without any extra service.
- **CoopNet** (lobby browser) is built in from source for ARM softfp.

## Build

```sh
scripts/build.sh            # downloads the SDK and pinned sources, builds, packages
ls dist/                    # com.tk.sm64coopdx_<version>_arm.ipk
```

Needs a Linux x86_64 host with `git curl make python3 gcc hexdump tar node npm`.
Pinned upstream versions are at the top of `scripts/build.sh`; the source
changes are in `patches/sm64coopdx-webos.patch`.

## Layout

- `patches/` – changes to sm64coopdx (`TARGET_WEBOS=1` make target)
- `scripts/build-deps.sh` – Lua, libjuice, CoopNet for armv7 softfp
- `scripts/make-ipk.sh` – stages the app and packs it with LG's `ares-package` (refuses ROM files)
- `webos/` – `appinfo.json` and icons

## Credits

sm64coopdx by the coop-deluxe team, based on the sm64 decompilation and
sm64ex. Reference for webOS SDL/GLES packaging: Rucadi's
[webos-apps](https://github.com/Rucadi/webos-apps). This project is not
affiliated with or endorsed by Nintendo.
