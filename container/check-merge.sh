#!/bin/bash
set -u
git config --global --add safe.directory '*'
cd /work/src && git fetch -q /repo linux-arm64 && git checkout -q -f FETCH_HEAD && git clean -q -fdx -e config/local.json || exit 1
for cc in gcc clang; do
  rm -rf build/obj build/abi-smoke
  make -j6 CC=$cc build/abi-smoke > /out/merge-build-$cc.log 2>&1 || { echo "$cc: build FAILED: $(grep -m3 -E 'error' /out/merge-build-$cc.log)"; continue; }
  chmod -R a+rwX . && setpriv --reuid=65534 --regid=65534 --clear-groups env HOME=/tmp SDL_AUDIODRIVER=dummy ALSOFT_DRIVERS=null P2_STEAM_API_DYLIB=/nonexistent/libsteam_api.so SDL_VIDEODRIVER=offscreen ./build/abi-smoke > /out/merge-smoke-$cc.log 2>&1
  echo "$cc: abi-smoke exit $? ($(grep -c '^ok ' /out/merge-smoke-$cc.log) ok; $(tail -1 /out/merge-smoke-$cc.log | cut -c1-110))"
done
