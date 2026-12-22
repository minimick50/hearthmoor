#!/bin/bash
# usage: look.sh <project folder> <output folder> "<shots>"    see tests/look.gd. R=1920x1080 for another size.
S=/tmp/claude-0/s/547750575692/scratchpad; cd "$1" || exit 1; mkdir -p "$2"
exec 9>$S/audit/render.lock; flock -w 600 9 || { echo "render queue busy"; exit 1; }
XDG_DATA_HOME=$S/home_look_$(basename "$1") LP_NUM_THREADS=2 timeout ${T:-110} xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution ${R:-1280x720} -- --look "$2" "$3" 2>&1 | grep -v "^Godot Engine\|^$\|still in use\|leaked\|core/io/resource\|core/object\|V-Sync\|gl_manager\|OpenGL API"
