# Notes

History of the source-recomp titles on game2pi, newest last. Moved from
archie2x/gamepi docs/notes.md on 2026-12-04.

## Portal 2 native ARM64 (source-recomp) in a Debian VM (2026-12-02)

Cross-built Linux ARM64 `sources/portal-2/build/portal2-native-linux` (984 MB;
NEEDED: SDL2, freetype, fontconfig, libGL, openal). Test VM: UTM "Linux"
(QEMU backend, Debian 13.8 arm64, stock 4 KB-page kernel 6.12, "GPU
Supported" display = virtio-gpu-gl). Network: Shared mode got no internet on
this Mac (net.inet.ip.forwarding 0); Emulated VLAN works, SSH via port
forward localhost:2222 (`ssh debvm`). `~/src` is a VirtFS (9p) share mounted
at the same path, $HOME/src (fstab); the VM user was changed to uid
501 to match the Mac, otherwise the share is read-only to it. GL: virgl gives
OpenGL 2.1 / ES 3.0; llvmpipe gives 4.5. Game depots copied into the VM
(~/portal2/depot_621, depot_661). VM disk backup: a copy made before setup.

Linux test builds: a copy of the tree at build/portal-2-linux-tests,
`P2_TARGET_OS=linux make CC=/opt/homebrew/opt/llvm/bin/clang build/abi-smoke
build/tier0-smoke`, run in the VM. Fixes in source-recomp (uncommitted):
- tests: `linux` variable renamed (predefined macro on Linux); Apple-only
  includes/checks fenced (CGL GL check excluded on Linux, Metal layer, macOS
  press-and-hold/activate hints, case-insensitive lookups); pty.h vs util.h;
  DejaVu font fallback; loopback "lo"; strcmp compared by sign; socket
  timeout 200 ms (Linux rounds to ticks; 250 ms read back as 252 ms at HZ 250).
- tests/checks_sdl_input.c: real SDL2 >= 2.24 sends SDL_POLLSENTINEL (0x7f00)
  to event watchers; the test watcher now ignores it. This was also the
  pre-existing macOS failure (unmodified upstream fails the same way with
  Homebrew SDL2 2.32.10).
- runtime/termios.c (real bug on Linux): speed table now uses B constants
  (plain bauds on Darwin, codes on Linux).
Results: Linux abi-smoke passes; tier0-smoke passes (513 codec cases, 14
constructors); macOS abi-smoke now passes too. VM needs fonts-liberation
(fontconfig check expects more than 10 fonts).

Game: `--check-game-data` passes (the --user-dir parent must exist). Offscreen
launch (SDL_VIDEODRIVER=offscreen) loads engine, materialsystem, shaderapidx9
etc. and stops at Steam: `libsteam_api.so` not found. Next: a native arm64
`libsteam_api.so` (Steamworks SDK 1.63 added linuxarm64) and Valve's native
arm64 Linux Steam client (unofficial; 4 KB-aligned, so needs a 4 KB kernel).
The x86 Steam under box64 on the Pi cannot serve a native arm64 process.
portal2-native predates the termios fix: rebuild before the next run.
Steam API library: Valve's signed Linux arm64 `libsteam_api.so` was already
fetched from Steamworks.NET (commit ea51b02, 2026-10-29) into
build/portal-2/steam/. With P2_STEAM_API pointing at it the game loads
it and SteamAPI_Init looks for ~/.steam/sdkarm64/steamclient.so: only the
native arm64 Steam client (running, logged in) is missing. (RS Re-ARMed does
not use it: it has its own offline stand-in.)
Steam: Chose the offline stand-in (2026-12-02). Built source-recomp's
iOS stand-in (runtime/ios/steam_stub.c + steam_stub_generated.c, unmodified)
as a Linux libsteam_api.so in build/portal-2/steam-offline/ (local
include/TargetConditionals.h defines TARGET_OS_IPHONE 1; 757 exports). Local
only: source-recomp's rules keep fake Steam out of its macOS/Linux builds.
With P2_STEAM_API pointing at it, the offscreen run logs on (CClientSteamContext
logged on = 1), loads the game DLL and Miles, and reaches the main menu; a
P2_FRAME_DUMP frame shows PLAY SINGLE PLAYER etc. The dump itself shows the
colour channels split into offset panels (likely the dump's size vs the
offscreen EGL surface, not the game); check on a real display (Cage).
VM display: SDL's KMS/DRM driver runs but cannot page-flip on virtio-gpu
("Could not queue pageflip: -22"), so the game runs inside labwc (installed
0.8.3) with SDL_VIDEODRIVER=wayland: build/portal-2/run-portal2-vm.sh
(from the VM console; `soft` = llvmpipe). Saw the menu at 245 fps with
mouse working; in levels the VM is a slideshow (virgl GL 2.1), which says
nothing about the Pi's AMD GPU. UTM needs input capture (Ctrl+Option) for
mouselook. Headless check: build/portal-2/probe-portal2-vm.sh (labwc on
the wlroots headless backend + P2_FRAME_DUMP); frames via Wayland are correct,
so the earlier split-channel dump was an offscreen-driver artefact.
Open bug: the menu's Bink video background is green (chroma planes read as
zero); the same with -gl_enablesamplerobjects and in software GL. Levels
render in correct colours (sp_a2_intro checked). Retest on the Pi's AMD GL.

Fork and layout (2026-12-02): forked kanapitsas/source-recomp as
archie2x-upstream/portal-2; the checkout moved from sources/source-recomp to
sources/portal-2 (still untracked by gamepi, like the other sources); remotes
origin = fork, upstream = kanapitsas. Branch linux-arm64, not pushed yet:
Linux host target, Linux-portable checks, termios speeds, SDL_POLLSENTINEL
check fix, and cross builds only with P2_TARGET_OS=linux (target_os removed
from config/local.json; sysroot/cc/linker keys apply only to Linux). The
Steam stand-in stays out of the repo (gamepi/build/portal-2/steam-offline).
Build trees: Mac = build/game + build/portal2-native (what make_app.py uses);
Linux = `P2_TARGET_OS=linux python3 tools/build_game.py --release
--build-dir build/game-linux --out build/portal2-native-linux`, prep via
`tools/gameprep.py --out build/game-linux/prep`.
Mac regression: make test passes (218 Python tests, tier0-smoke, 278
runtime checks). make sanitize fails on runtime/d3d9_generated.c:102
(-fsanitize=function, call through incorrect function type); unmodified
upstream fails identically.
Mac visual check: setup.sh --game portal2 made ~/Applications/Portal 2
Natif.app (Metal via prebuilt libd3d9metal; Steamworks.NET 20.1.0 dylib;
0/385 recompiled). The game runs and logs on to the real Steam
(logged on = 1), but I hit "STEAM validation rejected" (the listen
server refusing the auth ticket at map load). Not from linux-arm64: its
steam.c changes are path plumbing only; cause unconfirmed (possibly the game
running from a downloaded depot under steamapps/content). For now the
stand-in is also built for macOS: build/portal-2/steam-offline/steam_offline.c
(wraps the unmodified stub sources) -> libsteam_api.dylib; select per launch
with P2_STEAM_API (checked before the launcher's P2_STEAM_API_DYLIB).
Mac run with the stand-in (16:08-16:23, Metal): played ~15 min, 2,196
shaders compiled, quit normally (main returned 0); no out-of-memory. The
first run (real Steam, before the stand-in) ended with the guest's
"OUT OF MEMORY! attempted allocation size: 9693109" after ~5 min; heap,
memory-map and meminfo changes on the branch are no-ops on macOS, so not
attributed to it; real Steam's client/overlay in the process is a guess.
Still to check on the Mac: P2_RENDERER=opengl, and the menu video colours.

## Portal 2 (native ARM64 recompilation) in the game2pi layout (2026-12-02)

The Pi is now reachable as game2pi.local (host key still stored as
gamepi.local; ~/.ssh/config.d/game2pi.conf: `ssh game2pi`). Kernel
6.18.48-v8-gamepi4k, 4 KB pages; SDL2, freetype, fontconfig, libGL, openal
already installed.
/srv/GAMES/Portal 2.game: portal2-native (Linux build, 984 MB), prep/ (77 MB),
libsteam_api.so (offline stand-in), Portal 2.game + TODO.md (repo
game2pi/srv/GAMES/Portal 2.game). original/depot_621 and depot_661 are hard
links into $HOME/.local/share/Steam/steamapps/common/Portal 2 (14 GB, same
filesystem), files listed from the Mac's depots: depot 661 is the same
manifest the build used (8940703274703023246); all 3,688 files matched by size.
The Steam install also has box64-era saves (portal2/SAVE), maps extras and
configs, not linked. `chgrp -R game2pi-players` on the title folder also
regrouped those Steam files (shared inodes). German voices (depot 626,
692 MB) were missing on the Pi (empty folders) and were copied from the Mac
into depot_621/; English stays the default (-language german to switch).
An earlier rsync -a copy from the Mac carried Mac groups/modes; replaced.
--check-game-data passes on the Pi. Pegasus: in GAMES automatically; metadata
and artwork from my ES-DE "ports" scrape via es-de-to-pegasus.py
(metadata backed up to /tmp/game2pi.metadata.pegasus.txt.before-portal2 on
the Pi). No Star-to-quit wrapper: QUIT in the game's menu. Not yet run on the
TV.
Portal 2 on the TV: A/B were reversed against the game's prompts (Xbox
names; game2pi maps the 8BitDo by position, SDL "a" = bottom = printed B).
Portal 2.game now unsets SDL_GAMECONTROLLERCONFIG, so SDL's own mapping
applies (Nintendo pads by button letter: A right, B bottom, X top, Y left,
matching the prompts); X/Y were swapped too. Shared mapping and other games
unchanged.
Portal 2 given a family tag in game2pi's Pegasus metadata (backup /tmp/game2pi.metadata.pegasus.txt.before-portal2-tag on the Pi).
Portal 2's co-op menu searched for online friends. Added /srv/GAMES/Portal 2
Co-op.game (repo game2pi/srv/GAMES/Portal 2 Co-op.game): runs ../Portal
2.game with +sv_lan 1 +ss_map mp_coop_lobby_3 (split-screen co-op hub, local
session), sharing $SAVES with Portal 2; Portal 2.game now forwards "$@".
Pegasus entry "Portal 2 Co-op" reuses Portal 2's media, a family tag (backup
/tmp/game2pi.metadata.pegasus.txt.before-portal2-coop). Untested on the TV.

### Portal 2 couch co-op: no separate title (2026-12-02)

Dropped the "Portal 2 Co-op" title and its Pegasus entry (backup on the Pi:
/tmp/game2pi.metadata.before-coop-removal). Neither of its variants fixed the
problem: `+sv_lan 1` does not change the menu, which still went to the online
friend search, and `+ss_map mp_coop_lobby_3` skipped the menu, which wasn't
wanted. The fix is in the game's menu: choose co-op, then on the
Online/Splitscreen screen (Resource/UI/StartCoopGame.res) press X for
split-screen (found by trying; why X and not A is unknown). Both controllers were detected
(joystick #0 and #1). The note is in the Portal 2 launch file.

## Portal (app 400) native ARM64 cross-build, 2026-12-03

Source: a LinuxRuleZ repack (YAD self-extracting installer; payload is an xz
tarball, not zstd). Extracted without running the script; Goldberg
(gbe_fork libsteam_api.so, steam_settings, steam_appid.txt), the bundled
steam-runtime and first-run files removed. Remaining depot files (all dated
2025-06-29, current Source 2013 build with shaderapivk.so) are in
~/GAMES/steam/Portal. Valve's own bin/libsteam_api.so is therefore missing.

Portal 2's depot-661 libsteam_api.so is not a drop-in replacement for
Valve's Steam (lacks SteamInternal_SteamAPI_Init and GameServer_Init_V2,
which Portal's engine.so and inputsystem.so import), but source-recomp never
resolves Steam names from the guest library (elfprep HOST_BRIDGED); the guest
copy only supplies bundled libsupc++. Built with it staged in
sources/portal-2/build/portal1-linux/input (symlinks to ~/GAMES/steam/Portal
plus that one file; separate config build/portal1-linux/local.json):
`P2_TARGET_OS=linux python3 tools/build_game.py --release --game portal1
--config build/portal1-linux/local.json --build-dir build/portal1-linux
--out build/portal1-linux/portal1-native-linux`.
Result: 755 s, aarch64 ELF 1011 MB, no "Runtime traps for unimplemented
imports". Expected messages: mssvoice.asi missing (voice chat codec),
1 function not compiled in mssmixer.mix, 1 in engine.so (0x13a27431,
operand 'ds'). The Linux Steam stand-in (build/portal-2/steam-offline) and
Valve's arm64 libsteam_api.so (build/portal-2/steam) both export
SteamInternal_SteamAPI_Init and SteamInternal_GameServer_Init_V2.
Not yet run anywhere.
Installed on game2pi (2026-12-03): /srv/GAMES/Portal.game = portal1-native
(1011 MB), prep/ (69 MB), libsteam_api.so (the offline stand-in, same file
as Portal 2's), original/ (the cleaned depot files from ~/GAMES/steam/Portal,
rsync -rlt so Mac modes were not carried), Portal.game + TODO.md (repo
game2pi/srv/GAMES/Portal.game; SteamAppId 400, -game portal, SDL's own
controller mapping as for Portal 2). --check-game-data passes on the Pi.
Pegasus: basic entry added by hand (no ES-DE scrape of Portal; no artwork);
backup /tmp/game2pi.metadata.pegasus.txt.before-portal. Not yet run.
Portal ran on the TV (log: controller found as joystick #0, hl2/cfg/360controller.cfg
applied). Inverted look for the controller: $SAVES/portal/cfg/autoexec.cfg
with joy_inverty 1 (written 09:37 while the game was running; takes effect
at the next launch). The runtime reads the user dir before original/.
Controller menus: Start was bound to pause (stock hl2/cfg/360controller-linux.cfg,
run when the controller connects, after autoexec). Now -gamepadui in Portal.game
(Valve's controller UI, gamepadui.so is in prep/) and $SAVES/hl2/cfg/360controller-linux.cfg
overrides the stock file: START gameui_activate, Y togglescores commented out
(unknown command in Portal). Both untested; next launch.
Controller dead with -gamepadui (no "Initializing joystick" in the 09:43 log): the engine skips SDL
controller init in gamepad-UI mode unless -forcejoy (source-recomp docs/controller-investigation-2026-11-05.md,
found for Portal 2's inputsystem.so). Added -forcejoy. The controller UI itself reads Steam Input actions
(menu_up, menu_select... in steam_input/action_manifest_hl2.vdf), which the offline stand-in does not supply;
whether it also takes plain SDL pad buttons is untested.
09:47 run (-gamepadui -forcejoy): some Deck-UI menus navigate, sticks dead in game (joystick 0: the
'Game controller' cfg used in that mode never sets joystick 1), Start still pause: the $SAVES
hl2/cfg/360controller-linux.cfg override was NOT read (config.cfg kept stock binds), removed.
Reverted to no -gamepadui/-forcejoy; next: input-remapper (Debian 2.1.1) for menus.

## Native Portal 2 with the real Steam client, as me (2026-12-03)

The x86 Steam under box64 can serve the native arm64 game: only the in-process
side has to be arm64. Valve's client manifest
https://client-update.steamstatic.com/steam_client_linuxarm64 (version
1794536281, the same build as my x86 client) lists
bins_sdk_linuxarm64_linuxarm64.zip.74e4a271..., which holds
linuxarm64/steamclient.so (aarch64, glibc only, 4 KB segment alignment);
SHA-256 matched the manifest. (bins_sdk_linuxarm64 without the second suffix
is the x86 one.) On the Pi, for me only:
~/.local/share/gamepi/steam-arm64/linuxarm64/{steamclient,crashhandler}.so,
~/.steam/sdkarm64 -> that folder, and Valve's arm64 libsteam_api.so
(build/portal-2/steam) at ~/.local/share/gamepi/steam-arm64/libsteam_api.so.
Portal 2.game now uses `${P2_STEAM_API_DYLIB:-$PWD/libsteam_api.so}`: the stand-in
stays the default.
Test with Steam running (x86, logged in) and
P2_STEAM_API_DYLIB=~/.local/share/gamepi/steam-arm64/libsteam_api.so through
game2pi-launcher: "SteamAPI_Init(): Loaded .../sdkarm64 steamclient.so OK",
the Steam ID was cached, and Steam logged "Adding process <portal2-native pid>
for gameID 620". Whether the steamclient.so in sdkarm64 survives Steam's own
updates (it only rewrites sdk32/sdk64 links) and a full play session are not
checked yet.
Variable name: the branch had added P2_STEAM_API (read before upstream's
P2_STEAM_API_DYLIB) only because Linux libraries are not dylibs. Dropped it
for upstreaming (squashed into "Add a Linux ARM64 host target"; branch now
d7f2055..1f83005): Linux uses upstream's P2_STEAM_API_DYLIB and config key
steam_api_dylib too. Portal 2.game and Portal.game set P2_STEAM_API_DYLIB.
History rewritten to 4 commits on upstream/main (same final tree): a6f57e4
SDL_POLLSENTINEL test fix, c14307f termios B constants, cebbc19 Linux ARM64
host target (host.h split, cross-build on request and the #62 guard folded
in), 5643462 runtime checks on Linux. make check on macOS passes at cebbc19
and 5643462 (281 checks, 234 Python tests). Old history kept as branch
linux-arm64-7commits. Not pushed.

## Fork renamed to archie2x-upstream/source-recomp (2026-12-03)

Renamed the fork (was archie2x-upstream/portal-2): it builds Portal,
Portal 2, Half-Life 2 and Mel, as upstream's name (kanapitsas/source-recomp)
says. GitHub redirects the old URL. origin updated in the Mac clone and in the
Pi clone (~/src/portal-2, made from a bundle of linux-arm64 + main for native
builds); game scripts updated.

## source-recomp: Steam fixes, GCC, Pi builds, upstream merge, tickets (2026-12-03/04)

Branch linux-arm64 of archie2x-upstream/source-recomp, pushed at 0dffb67.

### Steam

- 412c094: every Steam method calls the vtable slot of the interface version
  the game asked for. Valve's only Linux arm64 libsteam_api is SDK 1.63+. Its
  flat functions use the 1.63 slot layout, so flat calls hit the wrong methods
  for Portal 2's 1.53a interfaces. The library is now used only for init,
  callbacks and accessors.
- 5f5d673: SDK 1.60+ libraries have no SteamInternal_GameServer_Init, so the
  bridge falls back to _V2. Portal 2 starts its local game server on every map
  load. SteamController008 slots 12/15/20 (digital, analog, motion data) are
  bridged like the SteamInput006 ones. Portal 2 calls them once Steam reports
  a controller. The Steam controller setup UI works with my 8BitDo Pro 2
  in Switch mode (057E:2009).
- 0dffb67: P2_STEAM_ID sets the account the offline stand-in reports. Portal 2
  keeps saves per account (portal2/SAVE/<SteamID64>). Portal.game and
  Portal 2.game set it to my ID (STEAM_ID in local.mk). Portal keeps one save
  folder, so it doesn't matter there.
- Steam Cloud gets only cfg/config.cfg (and item_clientacks.txt), never saves.
  That is upstream's design (kanapitsas/source-recomp#64). The config upload is
  what made the Mac say "Steam Cloud out of date".

### Workshop out of memory

The first Portal 2 launch with Steam downloaded 57 subscribed Workshop chambers
(1.2 GB) and ran out of guest heap at the menu: arena 1507 MB, live 1503 MB.
The guest heap is 0x80000000-0xdf000000 (runtime/heap.c). Later launches are
fine once the files are on disk. P2_TRACE_MMAP=1 prints the heap state on a
failed malloc. Unsubscribed from everything. The game's copy
(~/.local/share/game2pi/Portal 2/portal2/maps/workshop) was deleted. Steam's
own cache (~/.local/share/Steam/userdata/73458597/ugc, 1.2 GB) was left alone.

### GCC and containers

- 596174f fixes bugs GCC found: essl3.c strlen(NULL), unchecked snprintf in
  essl3.c, rt_program_path truncation, checks reading past "" literals.
- c0faafe builds with GCC 14: RT_NOESCAPE, no LLVM flags in build_game.py,
  hex tag constants, and an unsigned cast in the PSRAD/PSRAW template
  (tools/float_lift.py, -Wsign-compare).
- Container image source-recomp-linux:raspios = the pinned raspios-build-box
  (toolchain/sysroot-image.json) + clang-19, llvm-19, SDL2, OpenAL, Fontconfig,
  FreeType, GL and fonts-dejavu-core + fonts-liberation (the font check needs
  more than 10 fonts). Dockerfile and scripts are in
  build/portal-2/linux-container/. Volume source-recomp-work holds the clone
  and object caches.
- abi-smoke in the container must run as a non-root user with a writable
  tree, SDL_AUDIODRIVER=dummy and ALSOFT_DRIVERS=null (see check-merge.sh).
- gcc needs about 1.5 GB per cc1. --jobs 5 got OOM-killed in Docker's 8 GB.
  --jobs 2 works.
- Build times: Pi native clang 8548 s; container clang 2388 s; container gcc
  about 2 h (with the OOM restart); Mac cross-build 650 s; Mac native 641 s;
  Portal 1 cross-build 648 s. The gcc binary is 1172 MB, clang 985 MB.

### Upstream merge

1093941 merges upstream main (#66 upstream mtld3d renderer, #67 host-deps-2,
#68 Mel links). Two conflicts were the Metal view helpers in sdl_video.c and
checks_d3d9.c; they went into the macOS blocks with NULL stubs on Linux.
23e9d6c builds d3d9_lock.c on Linux: vm_remap lock aliasing is macOS only and
its seven checks are skipped elsewhere. 5a8f086 fixes the PE plugin verdict
cache: Linux timestamps are coarse, so a file rewritten within one clock tick
looked unchanged. Mac make check: 244 Python tests, 297 checks. Linux
abi-smoke: 278 checks with gcc and clang.

### Tests

- Pi: Portal 2 played with the Pi-built clang binary and the container gcc
  binary, each with the stand-in and with Steam. Portal 2 played on the Mac
  app with both. The merged build loaded a level in game2pi's session.
- run-p2.sh (copy in build/portal-2/linux-container/) takes the display
  variables from ES-DE. ES-DE runs with SDL_VIDEODRIVER=x11. Forcing wayland
  under cage hangs in SDL_ShowWindow.
- For game2pi's Pegasus session, ssh game2pi@game2pi and take the variables
  from pegasus-fe. labwc works with SDL_VIDEODRIVER=wayland.
- Steam for the tests: steam -silent with ES-DE's display variables,
  STEAMOS=1 STEAM_RUNTIME=1. Logged on per
  ~/.steam/steam/logs/connection_log.txt.

### Installed on game2pi

- /srv/GAMES/Portal 2.game: portal2-native = merged build (sha256 57d736ee),
  prep/ from build/game-linux/prep, stand-in libsteam_api.so (573dc8bc). The
  pre-merge build is portal2-native.previous.
- /srv/GAMES/Portal.game: portal1-native from 3775187 (fe69fb35), new prep,
  same stand-in. Old files kept as *.previous.
- The stand-in must come from the same source-recomp commit as the game
  binary. It is built from runtime/ios/steam_stub*.c in
  build/portal-2/steam-offline (libsteam_api.so for Linux, .dylib for Mac).

### Upstream tickets (kanapitsas/source-recomp)

- #69 Linux ARM64 host (Raspberry Pi 5): PR welcome?
- #70 Bugs found by building with GCC (596174f)
- #71 Steam controller input crashes Portal 2 (5f5d673)
- #72 First launch can OOM downloading subscriptions
- #73 pe_plugin_file_identity fails on Linux (coarse timestamps) (5a8f086)

No PRs until they answer #69. The GCC and controller fixes cherry-pick cleanly
onto their main. The PE fix needs info.st_mtimespec there.

### Open

- Controllers with the stand-in (it reports no Steam Input controller).
- A bigger guest heap (#72).
- docs/linux.md upstream, Linux CI, Linux-friendly Python tests.
- iOS was last built before the rebase (Dec 3 11:32). It was not rebuilt.
- My 5 stand-in saves from Dec 3 are in SAVE/76561197960265729, which the
  game no longer uses.
