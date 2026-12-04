#!/bin/sh
# install.sh TITLE: copy a built title into its folder on the Pi.
#
# Private settings come from ~/.config/game2pi/local.mk (or $GAME2PI_CONFIG),
# NAME=value lines read by both make and sh:
#   PI_HOST         ssh host of the Pi (default game2pi)
#   STEAM_ID        SteamID64 the offline stand-in reports (saves are per ID)
#   STEAM_STANDIN   local build of the offline stand-in libsteam_api.so; not
#                   in this repository. Left out: the Pi keeps the one it has.
set -eu
cd "$(dirname "$0")/.."
cfg=${GAME2PI_CONFIG:-$HOME/.config/game2pi/local.mk}
[ -f "$cfg" ] && . "$cfg"
host=${PI_HOST:-game2pi}

case ${1:-} in
portal-2) bin=source/build/portal2-native-linux prep=source/build/game-linux/prep
          dest="/srv/GAMES/Portal 2.game" exe=portal2-native launcher="Portal 2.game" ;;
portal)   bin=source/build/portal1-linux/portal1-native-linux prep=source/build/portal1-linux/prep
          dest="/srv/GAMES/Portal.game" exe=portal1-native launcher="Portal.game" ;;
*) echo "usage: install.sh portal-2|portal" >&2; exit 2 ;;
esac
title=$1

if ssh "$host" pgrep -x "$exe" >/dev/null; then
    echo "install.sh: $exe is running on $host; quit it first" >&2; exit 1
fi

stage=build/install/$title
rm -rf "$stage" && mkdir -p "$stage"
sed "s/@STEAM_ID@/${STEAM_ID:-}/" "titles/$title/launch.sh" >"$stage/$launcher"
cp "titles/$title/TODO.md" "$stage/"

# rsync writes each file under a temporary name and renames it, so a binary
# is never half-written. -s keeps the spaces in the remote path.
rsync -s -rlt --chmod=Dg+s,ug+rwx,Fug+rw,o+r "$stage/" "$host:$dest/"
rsync -s -lt --chmod=ug+rwx,o+rx "$bin" "$host:$dest/$exe"
rsync -s -rlt --delete --chmod=Dg+s,ug+rwx,Fug+rw,o+r "$prep/" "$host:$dest/prep/"
[ -n "${STEAM_STANDIN:-}" ] && rsync -s -lt --chmod=ugo+rx,ug+w "$STEAM_STANDIN" "$host:$dest/libsteam_api.so"
ssh "$host" "cd '$dest' && sha256sum $exe libsteam_api.so | cut -c1-8,65-"
