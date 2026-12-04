# Portal: portal1-native, the game's own Linux code statically recompiled to
# native ARM64 (archie2x-upstream/source-recomp, branch linux-arm64, --game
# portal1; upstream kanapitsas/source-recomp), not emulated. Run by
# game2pi-launcher from inside this folder.
#
#   portal1-native     the recompiled game (Linux ARM64 build)
#   prep/              the game's prepared Linux modules it runs (from the build)
#   libsteam_api.so    offline Steam stand-in (built locally from portal-2's
#                      runtime/ios/steam_stub*.c; not part of the repository)
#   original/          Portal's game data and Linux binaries (Steam app 400,
#                      depots 401 and 404 merged as Steam installs them)
#
# original/ came from a repack with its Goldberg Steam emulator, bundled
# steam-runtime and first-run files removed; Valve's bin/libsteam_api.so is
# missing from it (the build used Portal 2's copy for its C++ runtime only).
#
# Saves, settings and config go to $SAVES (--user-dir). Quit from the game's
# own menu (Quit); no Star-to-quit wrapper. Extra arguments go to the game.
# Controller: the engine's own SDL pad support (sticks, buttons, joy_inverty
# in $SAVES/portal/cfg/autoexec.cfg). Not -gamepadui: Valve's controller menus
# need Steam Input actions, which the offline stand-in does not supply, and
# in that mode the engine skips its own pad setup unless -forcejoy.
# Account the offline stand-in reports (Steam reports its own). make install
# fills in STEAM_ID from ~/.config/game2pi/local.mk, so saves (kept per
# account, SAVE/<id>) are the same with both.
export P2_STEAM_ID="${P2_STEAM_ID:-@STEAM_ID@}"
export P2_STEAM_API_DYLIB="$PWD/libsteam_api.so" SteamAppId=400 SteamGameId=400
export SDL_VIDEODRIVER=wayland
# Controller: SDL's own mapping, as for Portal 2 (game2pi's maps
# Nintendo-layout pads by position, which swaps the game's A/B prompts).
unset SDL_GAMECONTROLLERCONFIG
exec ./portal1-native --images "$PWD/prep" \
    --game-dir "$PWD/original" --linux-root "$PWD/original" \
    --user-dir "$SAVES" -- -game portal -novid -fullscreen "$@"
