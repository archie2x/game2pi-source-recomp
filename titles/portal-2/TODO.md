# Portal 2 (native ARM64 recompilation)

- [ ] Confirm it starts from Pegasus as game2pi, the controller works in the
      menus and in game, sound plays, and QUIT returns to Pegasus.
- [ ] Check speed and picture on the AMD GPU; the menu's background video
      was green in the Debian VM (chroma planes empty), levels were fine.
- [ ] Saves and config land in ~/.local/share/game2pi/Portal 2/.
- [ ] Rebuild and install (not yet run): `make build install TITLE=portal-2` (tools/build.sh,
      tools/install.sh).
- [ ] original/ is hard-linked from the Pi's Steam install
      (~/.local/share/Steam/steamapps/common/Portal 2)
      (files listed from the Mac's depots 621 and 661; 661 is the same
      manifest the build used, 621 matched file by file by size). If Steam
      updates Portal 2, these links keep the old files.
- [ ] German voices (depot 626) copied from the Mac into depot_621/; pick the
      language (-language german) once someone wants it.
- [ ] Box64-era saves are in the Steam install's portal2/SAVE; copy
      to $SAVES if wanted.
- [ ] The offline Steam stand-in is local only. Real Steam works too
      (2026-12-03): Valve's arm64 steamclient.so from bins_sdk_linuxarm64 in
      ~/.steam/sdkarm64, the x86 client under box64, and
      P2_STEAM_API_DYLIB=~/.local/share/gamepi/steam-arm64/libsteam_api.so.
- [ ] Controllers with the stand-in: with real Steam the pad goes through
      Steam Input (SteamController008, works); the stand-in reports no
      controller, so the game falls back to SDL's own pad support. Work out
      what is missing there (menus, Start, look) and make it as good as the
      Steam Input path.
- [ ] The stand-in must be built from the same source-recomp commit as
      portal2-native (runtime/ios/steam_stub*.c): since the vtable-slot change
      (412c094) an older stand-in no longer matches. Installed 2026-12-03:
      portal2-native from 5f5d673+ (cross-built, sha256 eb4b9e5f), stand-in
      sha256 29940ea9; the previous pair is kept as *.previous.
