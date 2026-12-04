# Portal (native ARM64 recompilation)

- [x] Starts from Pegasus as game2pi and plays (2026-12-03); config lands
      in ~/.local/share/game2pi/Portal/.
- [ ] Confirm sound, that saves load again, and that Quit returns to Pegasus.
- [ ] Upstream calls Portal experimental: a crash ending in "target not
      recompiled" means a missing indirect-call root
      (`tools/discover_game.py --game portal1`). One engine.so function was
      not compiled (0x13a27431, operand 'ds'); it traps if reached.

## Controller

- [ ] Controllers with the stand-in Steam: as for Portal 2, the stand-in
      reports no Steam Input controller, so only the engine's SDL support
      below is available. Shared TODO with Portal 2.

Current state (launch without -gamepadui): the engine's own SDL pad support.
Sticks and buttons work in game; look is inverted by `joy_inverty 1` in
$SAVES/portal/cfg/autoexec.cfg. The stock hl2/cfg/360controller.cfg runs when
the pad connects (it sets `joystick 1`; its JOY1..JOY10 binds are rejected as
invalid key names). Start is bound to `pause`. The classic menus need a mouse.

- [ ] Start should open the menu, and the menus need a pointer. Plan:
      input-remapper (Debian 2.1.1-1+deb13u1; system service) with a Portal
      preset applied by Portal.game for the game's lifetime only:
      Start -> Escape; hold Select: right stick -> mouse pointer, A -> left
      click (alternative: d-pad as pointer, unused in game). Check that the
      virtual keyboard/mouse reach the game under labwc and that the pad's
      own events still reach the game.
- [ ] Note: a cfg placed in $SAVES does not replace hl2/cfg/360controller*.cfg
      (tried with 360controller-linux.cfg: not read; config.cfg kept the stock
      binds). autoexec.cfg in $SAVES/portal/cfg is read. The controller cfg
      runs after autoexec while `joy_xcontroller_cfg_loaded` is 0, so binds
      set in autoexec may be overwritten; untested whether setting that
      cvar to 1 keeps them.
- [ ] Alternative, larger: Valve's controller menus (-gamepadui, the Steam
      Deck UI, gamepadui.so is in prep/) read Steam Input actions, which the
      offline stand-in does not supply. The action names are in the game's
      steam_input/action_manifest_hl2.vdf and action_manifest_portal.vdf
      (menu_up, menu_select, pause_menu, ...). Implementing ISteamInput in the
      stand-in from the SDL pad (action sets, digital and analog actions, a
      connected controller, glyphs) would make those menus work.
      Tried 2026-12-03: with -gamepadui the engine skips its own pad setup
      (no "Initializing joystick"), so the pad was dead; with -forcejoy as
      well, some Deck menus navigated, sticks were dead in game (the
      "Game controller" cfg used in that mode leaves `joystick 0`), Start
      still paused. Reverted.

## Library

- [ ] Pegasus artwork: no ES-DE scrape of Portal yet. Either scrape it in
      game2pi's ES-DE ("games" system over /srv/GAMES) and run
      scripts/es-de-to-pegasus.py, or use Steam's store art for app 400.
      Basic entry added by hand (backup /tmp/game2pi.metadata.pegasus.txt.before-portal).

## Build

- [ ] Rebuild and install (not yet run): `make build install TITLE=portal` (tools/build.sh,
      tools/install.sh).
      Rebuilt and installed 2026-12-03 from linux-arm64 at 3775187 (sha256
      fe69fb35) with the stand-in rebuilt from the same commit (29940ea9);
      the previous binary, prep and stand-in are kept as *.previous.
- [ ] Portal's source/build/portal1-linux/local.json and input/ (symlinks to
      the game files plus Portal 2's depot-661 libsteam_api.so) are set up by
      hand. Make that a script.
- [ ] Valve's own bin/libsteam_api.so for app 400 is missing (repack had
      Goldberg's); fetch it from depot 404 if a pristine copy is wanted.
