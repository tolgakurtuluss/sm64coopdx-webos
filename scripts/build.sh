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
# the Makefile copies mods/ only when the folder is missing, so refresh it
rm -rf build/us_pc/mods
# Host tools (built with the host gcc) must not see the cross compiler env,
# so only PATH is changed here and CROSS selects the target compiler.
PATH="$WORK/bin:$SDK/bin:$PATH" make TARGET_WEBOS=1 WEBOS_DEPS="$WORK/deps/lib" -j"$JOBS"

echo "==> package"
"$ROOT/scripts/make-ipk.sh" "$WORK/src/sm64coopdx/build/us_pc" "$ROOT/webos" "$SDK" "$DIST" "$WORK/src"
