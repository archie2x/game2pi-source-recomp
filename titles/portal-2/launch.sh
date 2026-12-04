# Portal 2: portal2-native, the game's own Linux code statically recompiled to
# native ARM64 (archie2x-upstream/source-recomp, branch linux-arm64; upstream
# kanapitsas/source-recomp), not emulated. Run by game2pi-launcher from inside
# this folder.
#
#   portal2-native     the recompiled game (Linux ARM64 build)
#   prep/              the game's prepared Linux modules it runs (from the build)
#   libsteam_api.so    offline Steam stand-in (built locally from portal-2's
#                      runtime/ios/steam_stub*.c; not part of the repository)
#   original/depot_621 Portal 2's game data (Steam depot 621)
#   original/depot_661 Portal 2's Linux binaries (Steam depot 661)
#
# original/ is hard-linked from the Pi's Steam install (same depot manifests as
# the build), plus the German voices (depot 626: portal2_german,
# portal2_dlc1_german) copied in. Text for every language is in depot 621.
# Language: English by default; add -language german to the command below.
#
# Saves, settings and config go to $SAVES (--user-dir). Quit from the game's
# own menu (QUIT); no Star-to-quit wrapper. Extra arguments go to the game.
# Couch co-op: with both controllers on, choose co-op in the main menu, then
# press X on the Online/Splitscreen screen for split-screen.
# Steam: the offline stand-in by default; set P2_STEAM_API_DYLIB to Valve's arm64
# libsteam_api.so (with a running Steam and ~/.steam/sdkarm64/steamclient.so)
# to use the real client.
# Account the offline stand-in reports (Steam reports its own). make install
# fills in STEAM_ID from ~/.config/game2pi/local.mk, so saves (kept per
# account, SAVE/<id>) are the same with both.
export P2_STEAM_ID="${P2_STEAM_ID:-@STEAM_ID@}"
export P2_STEAM_API_DYLIB="${P2_STEAM_API_DYLIB:-$PWD/libsteam_api.so}" SteamAppId=620 SteamGameId=620
export SDL_VIDEODRIVER=wayland
# Controller: SDL's own mapping, not game2pi's (/etc/game2pi/controllers.txt
# maps Nintendo-layout pads by position, so the game's A/B and X/Y prompts
# were swapped). SDL maps them by the letters on the buttons: A right,
# B bottom, X top, Y left, matching the prompts.
unset SDL_GAMECONTROLLERCONFIG
exec ./portal2-native --images "$PWD/prep" \
    --game-dir "$PWD/original/depot_621" --linux-root "$PWD/original/depot_661" \
    --user-dir "$SAVES" -- -game portal2 -novid -fullscreen "$@"
