#!/bin/bash
# gcc game build only, 2 jobs (5 ran out of memory in 8 GB). Reuses /work caches.
set -u
cd /work/src && git fetch -q /repo linux-arm64 && git checkout -q -f FETCH_HEAD || exit 1
git config --global --add safe.directory '*'
start=$(date +%s)
CC=gcc python3 tools/build_game.py --release --jobs 2 --build-dir build/game-gcc --layout build/game/prep/layout.json --out build/portal2-native-gcc > /out/game-gcc.log 2>&1
rc=$?; echo "gcc: game exit $rc in $(( $(date +%s) - start )) s; $(tail -1 /out/game-gcc.log | cut -c1-160)"
[ $rc = 0 ] && cp build/portal2-native-gcc /out/
exit $rc
