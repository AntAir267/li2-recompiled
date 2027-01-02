#!/bin/bash
# Closing the window ends the program: during the first start-up movie and at the main menu, and (the
# control) the first movie, left alone, goes on to the second. Runs in a KWin of its own, off the screen
# and muted (kwin_wayland, dbus-run-session), for about a minute. The close is a SIGTERM, which SDL turns
# into the window's close request.
set -u
cd "$(dirname "$0")/.."
GAME=${GAME:-work/game}; BIN=${BIN:-build/li2}
[ -d "$GAME" ] || GAME=$HOME/.local/share/li2-native/game
o=work/closewin
if [ "${1:-}" != inside ]; then
    rm -rf $o && mkdir -p $o
    "$BIN" --help >/dev/null 2>&1           # (in the disk cache)
    timeout -k 5 150 dbus-run-session -- "$0" inside >$o/out.txt 2>$o/desktop.log </dev/null
    cat $o/out.txt
    exit
fi
kwin_wayland --virtual --no-lockscreen --no-global-shortcuts --width 1280 --height 800 --socket wl-closewin >$o/kwin.log 2>&1 &
k=$!
for _ in $(seq 1 40); do [ -S "$XDG_RUNTIME_DIR/wl-closewin" ] && break; sleep .25; done
run() {     # name, the log line to wait for, seconds more, options
    local n=$1 line=$2 s=$3 i; shift 3
    mkdir -p $o/$n
    SDL_AUDIODRIVER=dummy SDL_VIDEODRIVER=wayland WAYLAND_DISPLAY=wl-closewin DISPLAY= "$BIN" --game "$GAME" \
        --user $o/$n --window --logfile $o/$n/run.log "$@" >/dev/null 2>&1 &
    local p=$!
    for i in $(seq 1 240); do grep -qs "$line" $o/$n/run.log && break; sleep .25; done
    grep -qs "$line" $o/$n/run.log && echo "$n: reached \"$line\"" || echo "$n: never reached \"$line\""
    sleep "$s"; kill -TERM $p
    for i in $(seq 1 40); do kill -0 $p 2>/dev/null || break; sleep .25; done
    if kill -0 $p 2>/dev/null; then echo "$n: STILL RUNNING 10 s after the close"; kill -KILL $p
    else wait $p; echo "$n: ended, exit code $?"; fi
}
run movie "movie: Run" 3
run menu "\[SCREEN\] menu" 3 --option intro_movies=off
run second "SDLogo.mpg: [0-9]" 2
kill $k
