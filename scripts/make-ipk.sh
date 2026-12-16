#!/bin/bash
# make-ipk.sh <sm64coopdx build dir> <webos meta dir> <sdk dir> <out dir>
set -euo pipefail
BUILD=$1; META=$2; SDK=$3; OUT=$4
APPID=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["id"])' "$META/appinfo.json")
VER=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$META/appinfo.json")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
APPDIR=$STAGE/data/usr/palm/applications/$APPID
mkdir -p "$APPDIR"

"$SDK/bin/arm-webos-linux-gnueabi-strip" -o "$APPDIR/sm64coopdx" "$BUILD/sm64coopdx"
chmod 755 "$APPDIR/sm64coopdx"
for d in lang mods palettes dynos; do
  [ -d "$BUILD/$d" ] && cp -r "$BUILD/$d" "$APPDIR/"
done
cp "$META/appinfo.json" "$META/icon.png" "$META/largeIcon.png" "$APPDIR/"

# refuse to package anything that looks like a ROM
if find "$APPDIR" -iname '*.z64' -o -iname '*.n64' -o -iname '*.v64' | grep -q .; then
  echo "ERROR: a ROM file ended up in the package" >&2; exit 1
fi

SIZE=$(du -sk "$STAGE/data" | cut -f1)
mkdir -p "$STAGE/control"
cat > "$STAGE/control/control" <<CTRL
Package: $APPID
Version: $VER
Section: games
Priority: optional
Architecture: arm
Installed-Size: $SIZE
Maintainer: sm64coopdx webOS port
Description: sm64coopdx (online co-op) for LG webOS TVs. Bring your own US ROM.
CTRL
echo "2.0" > "$STAGE/debian-binary"
TAROPTS=(--owner=0 --group=0 --numeric-owner --format=gnu --sort=name)
tar "${TAROPTS[@]}" -C "$STAGE/control" -czf "$STAGE/control.tar.gz" .
tar "${TAROPTS[@]}" -C "$STAGE/data" -czf "$STAGE/data.tar.gz" .
mkdir -p "$OUT"
IPK=$OUT/${APPID}_${VER}_arm.ipk
rm -f "$IPK"
(cd "$STAGE" && ar rc "$IPK" debian-binary control.tar.gz data.tar.gz)
echo "$IPK"
ls -la "$IPK"
