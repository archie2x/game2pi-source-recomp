#!/bin/bash
# Runs inside source-recomp-linux:raspios. /repo (read-only), /games/621, /games/661, /out (logs).
set -u
log() { echo "== $(date +%H:%M:%S) $*"; }
if [ ! -d /work/src/.git ]; then git clone -q -b linux-arm64 /repo /work/src; fi
cd /work/src && git fetch -q /repo linux-arm64 && git checkout -q -f FETCH_HEAD || exit 1
cat > config/local.json <<J
{"game": "portal2", "game_root": "/games/621", "linux_root": "/games/661", "steam_appid": 620, "depot_id": 661, "manifest": "8940703274703023246"}
J
git config --global --add safe.directory '*'
python3 tools/gameprep.py > /out/gameprep.log 2>&1 || { log "gameprep failed"; exit 1; }
for cc in clang gcc; do
  log "$cc: abi-smoke"
  make -j8 CC=$cc build/abi-smoke > /out/abi-build-$cc.log 2>&1 || { log "$cc: abi-smoke build FAILED"; continue; }
  ALSOFT_DRIVERS=null P2_STEAM_API_DYLIB=/nonexistent/libsteam_api.so SDL_VIDEODRIVER=offscreen ./build/abi-smoke > /out/abi-smoke-$cc.log 2>&1
  log "$cc: abi-smoke exit $? ($(tail -1 /out/abi-smoke-$cc.log | cut -c1-80))"
  log "$cc: game"
  start=$(date +%s)
  CC=$cc python3 tools/build_game.py --release --jobs 5 --build-dir build/game-$cc --layout build/game/prep/layout.json --out build/portal2-native-$cc > /out/game-$cc.log 2>&1
  rc=$?; log "$cc: game exit $rc in $(( $(date +%s) - start )) s; $(tail -1 /out/game-$cc.log | cut -c1-120)"
  [ $rc = 0 ] && cp build/portal2-native-$cc /out/
done
log done
