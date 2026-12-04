#!/bin/sh
# build.sh TITLE: cross-build a title for the Pi (Linux arm64) on the Mac.
# Uses source/config/local.json (game files, sysroot, compiler). Output stays in
# source/build/, next to the source's own caches.
set -eu
cd "$(dirname "$0")/../source"
case ${1:-} in
portal-2)
    P2_TARGET_OS=linux python3 tools/build_game.py --release \
        --build-dir build/game-linux --out build/portal2-native-linux ;;
portal)
    # build/portal1-linux/local.json and input/ are set up once by hand; see
    # titles/portal/TODO.md.
    P2_TARGET_OS=linux python3 tools/gameprep.py --game portal1 \
        --config build/portal1-linux/local.json --out build/portal1-linux/prep
    P2_TARGET_OS=linux python3 tools/build_game.py --release --game portal1 \
        --config build/portal1-linux/local.json --build-dir build/portal1-linux \
        --out build/portal1-linux/portal1-native-linux ;;
*) echo "usage: build.sh portal-2|portal" >&2; exit 2 ;;
esac
