# Changelog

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
