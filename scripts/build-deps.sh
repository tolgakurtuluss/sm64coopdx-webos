#!/bin/bash
# Builds lua 5.3, libjuice 1.6.2 and libcoopnet as static softfp ARMv7 libs for webOS.
set -euo pipefail
SDK=${SDK:?set SDK to buildroot-nc4 sdk dir}
SRC=${SRC:?set SRC to dir holding lua, libjuice, coopnet sources}
OUT=${OUT:?set OUT}
source "$SDK/environment-setup" >/dev/null
CF="-O2 -fPIC -fno-strict-aliasing -Wno-psabi"
mkdir -p "$OUT/lib" "$OUT/obj"

# --- Lua 5.3 ---
rm -rf "$OUT/obj/lua" && mkdir -p "$OUT/obj/lua"
for f in "$SRC"/lua/*.c; do
  b=$(basename "$f" .c)
  case "$b" in lua|luac|ltests|onelua) continue;; esac
  $CC $CF -DLUA_COMPAT_5_2 -DLUA_USE_LINUX -c "$f" -o "$OUT/obj/lua/$b.o"
done
$AR rcs "$OUT/lib/liblua53-webos.a" "$OUT"/obj/lua/*.o

# --- libjuice ---
rm -rf "$OUT/obj/juice" && mkdir -p "$OUT/obj/juice"
for f in "$SRC"/libjuice/src/*.c; do
  $CC $CF -DJUICE_STATIC -DJUICE_EXPORTS -DUSE_NETTLE=0 -I"$SRC/libjuice/include" -I"$SRC/libjuice/include/juice" -c "$f" -o "$OUT/obj/juice/$(basename "$f" .c).o"
done
$AR rcs "$OUT/lib/libjuice-webos.a" "$OUT"/obj/juice/*.o

# --- libcoopnet (client library only) ---
rm -rf "$OUT/obj/coopnet" && mkdir -p "$OUT/obj/coopnet"
for f in "$SRC"/coopnet/common/*.cpp; do
  $CXX $CF -std=c++11 -DLOGGING -DJUICE_STATIC -I"$SRC/coopnet/common" -I"$SRC/libjuice/include" -c "$f" -o "$OUT/obj/coopnet/$(basename "$f" .cpp).o"
done
$AR rcs "$OUT/lib/libcoopnet-webos.a" "$OUT"/obj/coopnet/*.o
ls -la "$OUT/lib"
