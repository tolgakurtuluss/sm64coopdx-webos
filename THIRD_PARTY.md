# Licenses and third-party software

## What the MIT license in LICENSE covers

This license covers the files written for this port: scripts/, compat/*.py,
webos/ (app metadata and icons), docs/, .github/, and the new files that
patches/sm64coopdx-webos.patch adds (src/pc/webos_info.c/.h, webos_rom.c/.h,
webos_transfer.c/.h, webos_transfer_page.html/.h, webos_sdl.c/.h,
tools/sound_data_to_32bit.py, mods/webos-tv.lua).

It does not cover:
- the changes the patch makes to existing sm64coopdx files. They stay under
  whatever terms sm64coopdx itself is under.
- compat/webos-firmware-symbols.json.gz, which is derived from webosbrew data
  under the Apache License 2.0 (see compat/LICENSE-APACHE-2.0).
- the third-party code that ends up in the .ipk, listed below.

## Third-party software

The `.ipk` contains code from the projects below. Their license texts are
packed into the app under `licenses/`, next to this file.

### Linked into the game binary

| Project | Version | License | Source |
|---|---|---|---|
| [sm64coopdx](https://github.com/coop-deluxe/sm64coopdx) | v1.5.1 (`8cd6e59`) | No license file is published upstream. It builds on the [sm64 decompilation](https://github.com/n64decomp/sm64) and sm64ex. | Fetched by `scripts/build.sh`, changed by `patches/sm64coopdx-webos.patch` |
| [coopnet](https://github.com/coop-deluxe/coopnet) (client library) | `9d9b3dd` | GNU AGPL v3.0 | Fetched and built unmodified by `scripts/build-deps.sh` |
| [libjuice](https://github.com/paullouisageneau/libjuice) | v1.6.2 | Mozilla Public License 2.0 | Fetched and built unmodified by `scripts/build-deps.sh` |
| [Lua](https://www.lua.org) | 5.3.6 | MIT | Fetched and built unmodified by `scripts/build-deps.sh` |
| [miniz](https://github.com/richgel999/miniz) | bundled in sm64coopdx | MIT | `src/pc/utils/miniz` in sm64coopdx |
| [JSON for Modern C++](https://github.com/nlohmann/json) | 3.12.0, bundled in sm64coopdx | MIT | `src/pc/utils/json.hpp` in sm64coopdx |
| [miniaudio](https://miniaud.io), [stb_vorbis](https://github.com/nothings/stb) | bundled in sm64coopdx | Public domain or MIT-0 | `src/pc/utils` in sm64coopdx |
| GCC runtime (libstdc++, libgcc), linked statically | from buildroot-nc4 | GPL v3 with the GCC Runtime Library Exception | [buildroot-nc4](https://github.com/openlgtv/buildroot-nc4) |

### Shipped next to the game

| Project | Version | License | Source |
|---|---|---|---|
| [SDL-webOS](https://github.com/webosbrew/SDL-webOS) (SDL2 for webOS, `lib/libSDL2-2.0.so.0`) | release-2.30.12-webos.6 | zlib | Prebuilt release, downloaded and checked by SHA-256 in `scripts/build.sh` |

### Used from the TV at run time (not shipped)

OpenGL ES (libGLESv2), glibc and zlib come from the TV's own system, and so does SDL2 when the game falls back to the TV's own copy.

## Source code

Everything needed to rebuild the `.ipk` is in this repository: the pinned
upstream versions in `scripts/build.sh`, the patch in `patches/`, and the build
scripts. Each GitHub release is built from the commit it is tagged on, so
`scripts/build.sh` at that tag rebuilds that package. This is the
corresponding source for the AGPL and MPL parts above.

## Data in this repository

`compat/webos-firmware-symbols.json.gz` is a reduced copy of the firmware
symbol lists in [webosbrew/dev-toolbox-cli](https://github.com/webosbrew/dev-toolbox-cli)
(`common/data`, Apache License 2.0). It was changed: only the libraries this
game can link against, and what they pull in, are kept.
`compat/extract-firmware-symbols.py` makes it. The license text is in
`compat/LICENSE-APACHE-2.0`.

## Game data

No Super Mario 64 data is included. The game builds its assets on the TV from
a ROM that the player provides.
