# game2pi-source-recomp

Builds the source-recomp titles (Portal, Portal 2) for game2pi, a Raspberry
Pi 5 (8 GB, Raspberry Pi OS, arm64, 4 KB pages) running Pegasus. The games
are the original Linux builds, statically recompiled to native arm64 by
source-recomp. Nothing is emulated.

## State (2026-12-04)

- Both titles are installed on the Pi and play, with the offline Steam
  stand-in and with the Steam client (x86, under box64).
- The source is `source/`, a submodule pointing to
  archie2x-upstream/source-recomp, branch game2pi. game2pi is upstream main
  with these topic branches merged, each one a future PR: build/linux-arm64,
  build/gcc, fix/gcc-bugs, fix/steam-vtable-slots, feat/steam-stub-id-env,
  fix/pe-plugin-coarse-mtime. Plus the Emacs ignore, which never goes into a
  PR. linux-arm64 (tag tickets-2026-12-04) is frozen because the issues link
  to its commits. Upstream is
  kanapitsas/source-recomp. Issues there: #69 (is a Linux ARM64 PR welcome?)
  and #70-#73 (fixes on our branch). Wait for an answer on #69 before opening PRs.
- `make build` / `make install` have not been run yet. The Pi has the
  merged build (portal2-native from source/build/portal2-native-linux-merge).

## Next

- Rebuild with `make build TITLE=portal-2` and install it with `make install`.
- Controllers with the stand-in (titles/portal-2/TODO.md).
- A bigger guest heap (upstream #72).
- Pi folders still have spaces (`/srv/GAMES/Portal 2.game`). They get renamed
  when game2pi's folder layout is settled (gamepi docs/game-repos.md).

## Build and install

- `make build TITLE=portal-2|portal` cross-builds on the Mac. It uses
  source/config/local.json for game files, sysroot and compiler. Output goes
  to source/build/ (ignored there).
- `make install TITLE=...` copies the binary, prep/, the launcher and TODO.md
  to the Pi with rsync. Private settings come from
  ~/.config/game2pi/local.mk: PI_HOST, STEAM_ID, STEAM_STANDIN (see
  tools/install.sh). Never commit them.
- The launcher is titles/<title>/launch.sh. It's installed as
  `<Title>.game` in the title folder, and game2pi-launcher (gamepi repo) runs it.
- container/ is a Raspberry Pi OS arm64 container (Docker on the Mac) for
  checking that the branch builds natively with gcc and clang. Mount the
  source repo at /repo and an output folder at /out. build.sh needs the game
  depots at /games/621 and /games/661. gcc needs `--jobs 2` in 8 GB.

## Rules

- No patches. Source changes are commits on the fork's branch.
- The offline Steam stand-in (built from source/runtime/ios/steam_stub*.c)
  stays local. It's not in this repo or in source-recomp.
- No private information in the repo: no Steam ID, no local paths to game files.
- Commit messages: plain English, short, no Co-Authored-By lines.
- History goes in NOTES.md, newest last.
