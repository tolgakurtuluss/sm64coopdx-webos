# Contributing

Thanks for helping. The most useful thing right now is testing on more TVs:
install the latest `.ipk` and [report how it runs](../../issues/new?template=tv-report.yml).

## Ground rules

- Never commit a ROM, extracted assets or anything else from the game.
  `.gitignore` keeps ROM files out of commits, and `scripts/make-ipk.sh`
  refuses to package one.
- Game, mod and CoopNet bugs that also happen on PC belong
  [upstream](https://github.com/coop-deluxe/sm64coopdx/issues).

## How the repo is laid out

All changes to sm64coopdx live in one file, `patches/sm64coopdx-webos.patch`,
applied to the upstream commit pinned in `scripts/build.sh`.

To change the game code:

1. Run `scripts/build.sh` once. It fetches the pinned sources into `work/`.
2. Edit the code in `work/src/sm64coopdx`.
3. If you add files, run `git add -N <file>` there so they show up in the diff.
4. Regenerate the patch from that folder:
   `git diff > ../../../patches/sm64coopdx-webos.patch`
5. If you change Lua-facing C functions, run `python3 ./autogen/convert_functions.py`
   in `work/src/sm64coopdx` first, so the Lua bindings and docs stay in sync.

## Checking a build

`scripts/build.sh` builds the `.ipk` into `dist/`. Then check that every
webOS release can still load it:

```
python3 compat/check-compat.py work/src/sm64coopdx/build/us_pc/sm64coopdx \
  --readelf work/arm-webos-linux-gnueabi_sdk-buildroot/bin/arm-webos-linux-gnueabi-readelf
```

CI runs the same check on every push. A function that a webOS release lacks
has to be made optional (see how `SDL_QueueAudio` is handled in
`src/pc/audio/audio_sdl.c`).

## Releases

Add a section to `CHANGELOG.md` and bump `version` in `webos/appinfo.json`.
A push to `main` with a new version builds and publishes the release.

## License

By contributing you agree that your work is offered under the terms in
`LICENSE` (MIT for the port's own files). Changes to existing sm64coopdx
files follow sm64coopdx's own terms.
