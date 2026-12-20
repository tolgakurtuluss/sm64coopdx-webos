#!/bin/bash
# Builds sm64coopdx for LG webOS TVs and packages it as an .ipk.
# No ROM is needed to build: the game extracts its assets from the user's own
# ROM on the TV at first start. Never put a ROM or extracted assets in here.
#
# Usage: scripts/build.sh            (work dir: ./work, output: ./dist)
# Needs: git, curl, make, python3, gcc (host tools), hexdump, ar, tar.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$ROOT/work}
DIST=${DIST:-$ROOT/dist}
JOBS=${JOBS:-$(nproc)}

# ---- pinned versions ------------------------------------------------------
SM64COOPDX_REPO=https://github.com/coop-deluxe/sm64coopdx
SM64COOPDX_REF=8cd6e5977d9f920d51ca71f2c61801d019ed79c6   # v1.5.1 (main, 2026-05-31)
COOPNET_REPO=https://github.com/coop-deluxe/coopnet
COOPNET_REF=9d9b3dd4e87dba2fa3ca542ae32b73f43df32b0e
LIBJUICE_REPO=https://github.com/paullouisageneau/libjuice
LIBJUICE_REF=v1.6.2
LUA_REPO=https://github.com/lua/lua
LUA_REF=v5.3.6
SDK_TAG=2026.11-webos
SDK_URL=https://github.com/openlgtv/buildroot-nc4/releases/download/$SDK_TAG/arm-webos-linux-gnueabi_sdk-buildroot-x86_64.tar.gz
# webosbrew's SDL-webOS (the SDL that Moonlight TV ships), bundled in the app
SDL_WEBOS_TAG=release-2.30.12-webos.6
SDL_WEBOS_URL=https://github.com/webosbrew/SDL-webOS/releases/download/$SDL_WEBOS_TAG/SDL2-2.30.12-webos.tar.gz
SDL_WEBOS_SHA256=63dc9ea268bdf64801fce5e0c19585ee6aaf79f0b08486c853c47f922385c698
# ---------------------------------------------------------------------------

mkdir -p "$WORK/src" "$DIST"
fetch() { # repo ref dir
  if [ ! -d "$3/.git" ]; then
    git init -q "$3"
    git -C "$3" remote add origin "$1"
  fi
  git -C "$3" fetch -q --depth 1 origin "$2"
  git -C "$3" checkout -q -f FETCH_HEAD
  git -C "$3" clean -fdq
}

echo "==> webOS SDK ($SDK_TAG)"
SDK=$WORK/arm-webos-linux-gnueabi_sdk-buildroot
if [ ! -x "$SDK/bin/arm-webos-linux-gnueabi-gcc" ]; then
  curl -fL -o "$WORK/sdk.tar.gz" "$SDK_URL"
  tar xzf "$WORK/sdk.tar.gz" -C "$WORK"
  rm -f "$WORK/sdk.tar.gz"
  "$SDK/relocate-sdk.sh"
fi
SYSROOT=$SDK/arm-webos-linux-gnueabi/sysroot
mkdir -p "$WORK/bin"
ln -sf "$SYSROOT/usr/bin/sdl2-config" "$WORK/bin/arm-webos-linux-gnueabi-sdl2-config"

echo "==> SDL-webOS ($SDL_WEBOS_TAG)"
SDL_WEBOS=$WORK/sdl-webos
if [ ! -f "$SDL_WEBOS/lib/libSDL2-2.0.so.0" ]; then
  curl -fL -o "$WORK/sdl-webos.tar.gz" "$SDL_WEBOS_URL"
  echo "$SDL_WEBOS_SHA256  $WORK/sdl-webos.tar.gz" | sha256sum -c -
  rm -rf "$SDL_WEBOS" && mkdir -p "$SDL_WEBOS"
  tar xzf "$WORK/sdl-webos.tar.gz" -C "$SDL_WEBOS"
  rm -f "$WORK/sdl-webos.tar.gz"
fi

echo "==> sources"
fetch "$COOPNET_REPO"  "$COOPNET_REF"  "$WORK/src/coopnet"
fetch "$LIBJUICE_REPO" "$LIBJUICE_REF" "$WORK/src/libjuice"
fetch "$LUA_REPO"      "$LUA_REF"      "$WORK/src/lua"
fetch "$SM64COOPDX_REPO" "$SM64COOPDX_REF" "$WORK/src/sm64coopdx"

echo "==> static libs (lua, libjuice, coopnet) for armv7 softfp"
SDK="$SDK" SRC="$WORK/src" OUT="$WORK/deps" "$ROOT/scripts/build-deps.sh" >/dev/null

echo "==> patch + build sm64coopdx"
cd "$WORK/src/sm64coopdx"
git apply "$ROOT/patches/sm64coopdx-webos.patch"
# the phone page is kept as HTML and built into the game as a C string
python3 "$ROOT/scripts/embed-page.py" src/pc/webos_transfer_page.html src/pc/webos_transfer_page.h
# the Makefile copies mods/ only when the folder is missing, so refresh it
rm -rf build/us_pc/mods
# Host tools (built with the host gcc) must not see the cross compiler env,
# so only PATH is changed here and CROSS selects the target compiler.
PATH="$WORK/bin:$SDK/bin:$PATH" make TARGET_WEBOS=1 WEBOS_DEPS="$WORK/deps/lib" -j"$JOBS"

echo "==> package"
SDL_WEBOS="$SDL_WEBOS" "$ROOT/scripts/make-ipk.sh" "$WORK/src/sm64coopdx/build/us_pc" "$ROOT/webos" "$SDK" "$DIST" "$WORK/src"
