#!/bin/bash
# make-ipk.sh <sm64coopdx build dir> <webos meta dir> <sdk dir> <out dir> [upstream src dir]
# Stages the app folder and packs it with LG's own packager (ares-package),
# so the .ipk has the layout webOS' installer verifies
# (usr/palm/packages/<id>/packageinfo.json, webOS control fields, ar format).
set -euo pipefail
BUILD=$1; META=$2; SDK=$3; OUT=$4; SRC=${5:-}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ARES_VERSION=${ARES_VERSION:-3.2.6}
ARES_DIR=${ARES_DIR:-${WORK:-$ROOT/work}/ares}

APPID=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["id"])' "$META/appinfo.json")
VER=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$META/appinfo.json")

if [ ! -x "$ARES_DIR/node_modules/.bin/ares-package" ]; then
  mkdir -p "$ARES_DIR"
  (cd "$ARES_DIR" && npm init -y >/dev/null && npm install --no-audit --no-fund "@webos-tools/cli@$ARES_VERSION" >/dev/null)
fi

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
APPDIR=$STAGE/$APPID
mkdir -p "$APPDIR"

"$SDK/bin/arm-webos-linux-gnueabi-strip" -o "$APPDIR/sm64coopdx" "$BUILD/sm64coopdx"
chmod 755 "$APPDIR/sm64coopdx"
for d in lang mods palettes dynos; do
  [ -d "$BUILD/$d" ] && cp -r "$BUILD/$d" "$APPDIR/"
done
cp "$META/appinfo.json" "$META/icon.png" "$META/largeIcon.png" "$APPDIR/"

# webosbrew's SDL-webOS, found through the game's RUNPATH ($ORIGIN/lib); the
# game falls back to the TV's own SDL if this one can't open the display
if [ -n "${SDL_WEBOS:-}" ]; then
  mkdir -p "$APPDIR/lib"
  cp -L "$SDL_WEBOS/lib/libSDL2-2.0.so.0" "$APPDIR/lib/libSDL2-2.0.so.0"
  chmod 755 "$APPDIR/lib/libSDL2-2.0.so.0"
fi

# license texts for everything in the binary (see THIRD_PARTY.md)
L=$APPDIR/licenses
mkdir -p "$L"
cp "$ROOT/LICENSE" "$L/LICENSE-sm64coopdx-webos.txt"
cp "$ROOT/THIRD_PARTY.md" "$L/THIRD_PARTY.md"
if [ -n "$SRC" ]; then
  cp "$SRC/coopnet/LICENSE" "$L/LICENSE-coopnet-AGPL-3.0.txt"
  cp "$SRC/libjuice/LICENSE" "$L/LICENSE-libjuice-MPL-2.0.txt"
  sed -n '/^\* Copyright (C) 1994/,/^\*\*\*\*\*/p' "$SRC/lua/lua.h" | sed '$d' | sed 's/^\* \{0,1\}//' > "$L/LICENSE-lua-MIT.txt"
  cp "$SRC/sm64coopdx/src/pc/utils/miniz/LICENSE" "$L/LICENSE-miniz-MIT.txt"
  # json.hpp only carries an SPDX tag, so write its MIT text with the holder it names
  { grep -m1 'SPDX-FileCopyrightText' "$SRC/sm64coopdx/src/pc/utils/json.hpp" | sed 's|^// SPDX-FileCopyrightText: |Copyright (c) |'
    echo; sed -n '/^Permission is hereby granted/,$p' "$ROOT/LICENSE" | sed '/^-----/,$d'; } > "$L/LICENSE-nlohmann-json-MIT.txt"
  if [ -n "${SDL_WEBOS:-}" ]; then
    cp "$SDL_WEBOS/share/licenses/SDL2/LICENSE.txt" "$L/LICENSE-SDL2-zlib.txt"
  fi
  for f in "$L"/*; do [ -s "$f" ] || { echo "ERROR: empty license file $f" >&2; exit 1; }; done
fi

# refuse to package anything that looks like a ROM
if find "$APPDIR" -iname '*.z64' -o -iname '*.n64' -o -iname '*.v64' | grep -q .; then
  echo "ERROR: a ROM file ended up in the package" >&2; exit 1
fi

mkdir -p "$OUT"
IPK=$OUT/${APPID}_${VER}_arm.ipk
rm -f "$IPK"
"$ARES_DIR/node_modules/.bin/ares-package" --no-minify -o "$OUT" "$APPDIR"
test -f "$IPK"

# sanity checks on what the installer will see
python3 - "$IPK" "$APPID" <<'PY'
import sys, tarfile, io
ipk, appid = sys.argv[1], sys.argv[2]
data = open(ipk, 'rb').read()
assert data.startswith(b'!<arch>\n'), 'not an ar archive'
pos, members = 8, {}
while pos < len(data):
    h = data[pos:pos+60]; name = h[:16].decode().strip().rstrip('/'); size = int(h[48:58])
    members[name] = data[pos+60:pos+60+size]; pos += 60 + size + (size & 1)
assert list(members) == ['debian-binary', 'control.tar.gz', 'data.tar.gz'], members.keys()
names = tarfile.open(fileobj=io.BytesIO(members['data.tar.gz'])).getnames()
for need in (f'usr/palm/packages/{appid}/packageinfo.json', f'usr/palm/applications/{appid}/appinfo.json', f'usr/palm/applications/{appid}/sm64coopdx',
             f'usr/palm/applications/{appid}/licenses/LICENSE-sm64coopdx-webos.txt', f'usr/palm/applications/{appid}/licenses/THIRD_PARTY.md',
             f'usr/palm/applications/{appid}/lib/libSDL2-2.0.so.0'):
    assert need in names, need
assert not any(n.lower().endswith(('.z64', '.n64', '.v64')) for n in names), 'ROM in package'
ctrl = tarfile.open(fileobj=io.BytesIO(members['control.tar.gz'])).extractfile('control').read().decode()
assert 'webOS-Package-Format-Version' in ctrl, ctrl
print('ipk ok:', len(names), 'entries')
PY
ls -la "$IPK"
