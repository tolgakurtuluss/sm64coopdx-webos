# Changelog

## 0.3.1

- CoopNet steps now go to the game log (`sm64coopdx.log`, on the phone page under Trouble?): the lobbies listed with their game name and version, each join, every error number the server sends back, and the CoopNet library's own connection and peer messages. 0.3.0 wrote none of this, so a failed join left no trace.
- The bundled SDL-webOS is now really used. 0.3.0 asked for it through RUNPATH, but webOS starts apps with LD_LIBRARY_PATH set to the TV's libraries, which comes first, so the TV's own SDL was loaded. The game now uses DT_RPATH, and falls back to the TV's SDL with LD_PRELOAD. The log names the SDL it loaded and the LD_LIBRARY_PATH webOS set.

## 0.3.0

Ideas from [Web Mario 64](https://github.com/pustal/Web-Mario-64) by pustal, written anew for this port.

- **Phone page:** the TV shows an address and a 4-digit PIN. On a phone or computer on the same network you can upload the ROM and mods, download or restore a save backup, download the game's logs and close the game. The setup screen, the main menu and the pause menu show the address and PIN. Only devices on the local network get an answer, and 5 wrong PINs lock it for a minute.
- **ROMs:** `.n64` and `.v64` dumps are converted to `.z64` and checked against the US ROM, with a clear message for a wrong file. USB drives are searched in a `Super Mario 64` folder and in RetroArch's `roms/n64` and `roms/nintendo64` folders too.
- **Remote:** while you play, the arrows move Mario, OK and Green jump, Red punches, Yellow is Z, Blue is R, 2/8/4/6 turn the camera and 0 or Play is Start. Menus work as before. Turn it off in Options > Controls > Play with the TV remote.
- **SDL-webOS:** the app now ships webosbrew's SDL-webOS 2.30 (zlib license). If it can't open the display on a TV, the game starts again on the TV's own SDL and keeps using it. The CI load check covers both.
- **Logs:** the log of the launch before is kept as `sm64coopdx-previous.log`.
- **Homebrew Channel:** each release has a `com.tk.sm64coopdx.manifest.json` for Homebrew Channel repositories.

## 0.2.2

- CoopNet: when a lobby refuses the join ("Failed to join the lobby!"), the popup now says why this can happen and what works instead. CoopNet turns a join away when the lobby's host runs a build its server recognises and the joining build isn't one of them. Lobbies hosted from the TV don't have that limit, so friends on the VR, iOS and Android ports (public) or on PC (with a password) can join them.

## 0.2.1

- Licenses: the port's own files are now under the MIT License, and the app carries the license texts of everything in it (coopnet, libjuice, Lua, miniz, JSON for Modern C++) under `licenses/`. THIRD_PARTY.md lists each part with its version and source.
- GitHub: a "Report how it runs on your TV" form and a bug report form, a pull request checklist, CONTRIBUTING.md and SECURITY.md.
- No changes to the game itself since 0.2.0.

## 0.2.0
- One build for webOS 1.2 to webOS 11: SDL2 functions newer than SDL 2.0.0 are optional, with fallbacks on older TVs (callback audio when the TV's SDL has no audio queue, line-by-line gamepad mappings, window size when drawable size is missing). A CI check compares every build with the libraries of 14 real LG firmware images and puts the result table in the release notes.
- The game reads the TV's webOS release, model and memory at start, logs them, and picks low, mid or high graphics defaults for new installs. Settings from earlier versions are kept.
- Real gamepads come before LG's virtual gamepads (network input and Magic Remote, ids 9998 and 9999), and the choice updates when a gamepad is plugged in. The Back key also works on TVs that report it as AC_BACK.
- Lua: `get_os_name()` returns `"webOS"`, and the new `get_webos_info()` gives a one-line summary of the TV.
- New built-in **webOS TV** mod: controls card for gamepad and remote, optional FPS meter, `/tv` chat command, settings in Mods > webOS TV. Turned on once on first start.

## 0.1.8
- CoopNet: the port now uses the lobby name `sm64coop-android`, which unofficial ports (VR, iOS, Android) share, as suggested by an sm64coopdx contributor in coop-deluxe/sm64coopdx#1513. Public lobbies list and join within that port pool.
- Password-protected (private) CoopNet lobbies use the official name, so friends on PC can join them, following the same approach as ManIsCat2's Android commit e1c28a5.

## 0.1.7
- TV performance defaults, applied once to existing settings: 30 FPS frame limit (no interpolated frames), bilinear texture filtering, 3x draw distance instead of infinite, no MSAA. Everything can still be changed in Options.
- Larger sound buffer on webOS (1024-sample device buffer, about 70 ms queued) to stop sound from stuttering when a frame runs slow.

## 0.1.6
- Menus fit the TV screen: the CoopNet rules panel no longer cuts its Back and Yes buttons in half.
- The game log now records the window and drawable size at start.
- English README with install guide, controls and port notes.

## 0.1.5
- Fixed two fragment shader lines that Mali's GLSL ES compiler rejected (float and int mixed), and a reserved word used as a parameter name. First build that starts the game on a TV.

## 0.1.4
- Memory pools hand out 8-byte-aligned memory on 32-bit ARM (fixes a crash while setting Mario's colours).

## 0.1.3
- Sound banks and sequence tables are converted to the 32-bit layout at build time (fixes a crash after the ROM loads).

## 0.1.2
- Crash diagnostics: `crash.txt` and `sm64coopdx.log` in the save folder, ARM registers on the crash screen.

## 0.1.1
- Packaged with LG's `ares-package`, so the TV accepts the `.ipk`.

## 0.1.0
- First webOS build: cross-compiled for armv7 softfp, OpenGL ES 2.0, TV's own SDL2, ROM from USB.
