#!/bin/bash
# Does a build get into the game? No person, no window: starts a new game with a scripted controller, off-screen,
# and exits 0 only if the main menu and the town were both reached, the pictures kept changing, and the run ended
# by itself. (Exact frames are tests/hashcheck.sh's; this holds for any compiler and graphics card.)
#   SMOKE_BIN   the built game (default: build/li2, built first)
#   GAME        the game's folder (default: ~/.local/share/li2-native/game)
#   SMOKE_OUT   where the log and pictures go (default: work/smoke)
#   RUN_CHECK   a checker to run on the log too (optional)
set -u
cd "$(dirname "$0")/.."
GAME=${GAME:-$HOME/.local/share/li2-native/game}
OUT=${SMOKE_OUT:-$PWD/work/smoke}
fail() { echo "smoke: FAIL: $*"; exit 1; }
[ -f "$GAME/LEGO Island 2.exe" ] || fail "no game in $GAME"
rm -rf "$OUT" && mkdir -p "$OUT/user" "$OUT/frames" || fail "cannot write $OUT"
if [ -z "${SMOKE_BIN:-}" ]; then
    make JOBS="${JOBS:-8}" GAME="$GAME" build/li2 > "$OUT/make.log" 2>&1 || fail "the build stopped ($OUT/make.log)"
fi
BIN=${SMOKE_BIN:-build/li2}
[ -x "$BIN" ] || fail "no program $BIN"
# New Game at frames 1900 and 2100; the town is up from about 5900
LI2_PAD="1900:A,2100:A" LI2_GPU_OFFSCREEN=1 LI2_DUMP_FRAMES="$OUT/frames" LI2_DUMP_EVERY=250 LI2_DUMP_FROM=1500 \
    timeout "${SMOKE_SECONDS:-900}" "$BIN" --game "$GAME" --user "$OUT/user" --test --frames 7000 \
    --option resolution=original --logfile "$OUT/run.log" > "$OUT/out.txt" 2>&1
rc=$?
[ $rc = 124 ] && fail "still running after ${SMOKE_SECONDS:-900} s: frozen or far too slow ($OUT/run.log)"
[ $rc = 0 ] || fail "the game ended with code $rc ($OUT/run.log)"
grep -q '\[SCREEN\] menu' "$OUT/run.log" || fail "the main menu was never reached ($OUT/run.log)"
grep -q '\[SCREEN\] town' "$OUT/run.log" || fail "the town was never reached ($OUT/run.log)"
grep -q 'FATAL' "$OUT/run.log" && fail "$(grep -m1 FATAL "$OUT/run.log")"
n=$(ls "$OUT"/frames/*.ppm 2>/dev/null | wc -l)
u=$(md5sum "$OUT"/frames/*.ppm 2>/dev/null | cut -d' ' -f1 | sort -u | wc -l)
[ "$n" -ge 20 ] && [ "$u" -ge 12 ] || fail "the picture stood still: $u different pictures of $n ($OUT/frames)"
# a shared checker of run logs (crashes, hangs) as well, where one is named: RUN_CHECK=<program>
RC=${RUN_CHECK:-$(command -v run-check || true)}
if [ -n "$RC" ] && [ -x "$RC" ]; then
    "$RC" "$OUT/run.log" --ended --visits menu,town --dumps "$OUT/frames" --min-dumps 20 --min-moving 12 > "$OUT/run-check.txt" 2>&1 || fail "run-check: $(tail -1 "$OUT/run-check.txt")"
fi
rm -rf "$OUT/frames"
echo "smoke: ok (the menu and the town reached, $u different pictures of $n)"
