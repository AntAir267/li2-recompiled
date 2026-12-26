#!/bin/bash
# tools/release/build.sh TARGET STAGE: LEGO Island 2's hook for the AntTools packager (AntTools release/hooks/antistatic.sh)
set -euo pipefail
TK=third_party/antistatic
DM=$TK/third_party/dmusic
PROGRAM=li2
RT_OBJS=("build/obj/rt_*.o" "build/obj/tk/*/*.o" "build/obj/dm/src/*.o" "build/obj/dm/src/*/*.o" "build/obj/dm/vendor/*/*.o")
HEADERS=($TK/runtime/cpu/*.h $TK/runtime/win32/runtime.h runtime/port.h)
BUILDS=(builds/en_v2.py)
INCLUDES=(runtime $TK/runtime/cpu $TK/runtime/win32 $TK/runtime/d3d7 $TK/runtime/music)
GEN_FLAGS="-frounding-math -O2 -w -DCPU_FAST_MEM"
MAKE_ARGS=()
LINK_LIBS=(-lz)
. "$ANT_REL_HOOKS/antistatic.sh"
mkdir -p "$B/licenses"
TSF=$DM/LICENSE.TinySoundFont; [ -f "$TSF" ] || TSF=tools/release/LICENSE.TinySoundFont        # (AntiStatic has it from v0.2.71 on)
{ cat "$DM/LICENSE.md"; printf '\n\n'; cat "$TSF"; } > "$B/licenses/dmusic-LICENSE.txt"   # (GothicKit dmusic, with its TinySoundFont)
sed -n '/^-- LICENSE/,/^SOFTWARE\.$/p' third_party/pl_mpeg/pl_mpeg.h > "$B/licenses/pl_mpeg-LICENSE.txt"
grep -q "Permission is hereby granted" "$B/licenses/pl_mpeg-LICENSE.txt"
