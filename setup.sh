#!/bin/bash
# setup.sh <work folder> : puts the workshop back together on a fresh Linux machine: the editor, Blender as a Python module, the small engines
# that the finished game is built with, and the scripts that test, build and publish it. Safe to run again; it skips what is already there.
set -u
W=${1:?which folder to work in}; HERE=$(cd "$(dirname "$0")" && pwd); T=${TOOLS:-/opt/tools}; mkdir -p "$W/win/home" "$W/engine/tpl" "$W/dl" "$W/pages" "$T/godot"
need=""; for p in xvfb:xvfb-run xdotool:xdotool ffmpeg:ffmpeg zip:zip unzip:unzip wine:wine 7zip:7z; do command -v ${p#*:} > /dev/null || need="$need ${p%:*}"; done
[ -n "$need" ] && (apt-get update -qq; apt-get install -y -qq $need) > "$W/apt.log" 2>&1
python3 -c "import PIL, numpy" 2>/dev/null || pip install -q pillow numpy
G=$T/godot/Godot_v4.8-stable_linux.x86_64
[ -x $G ] || (cd $T/godot && curl -sSL -o g.zip https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip && unzip -qo g.zip && rm g.zip && chmod +x $G)
[ -z "${TRIAL:-}" ] && ln -sf $G /usr/local/bin/godot
[ -x $T/blender/bin/python ] || (python3 -m venv $T/blender && $T/blender/bin/pip install -q bpy==5.3.1 numpy pillow)
for f in "$HERE"/engine/*.xz; do o="$W/engine/tpl/$(basename "${f%.xz}")"; [ -f "$o" ] || xz -dkc "$f" > "$o"; done; chmod +x "$W"/engine/tpl/*
cp -r "$HERE"/scripts/. "$W"/; grep -rl '@WORK@' "$W"/*.* "$W/win/go.sh" 2>/dev/null | xargs -r sed -i "s#@WORK@#$W#g"; chmod +x "$W"/*.sh
[ -f "$W/pages/.nojekyll" ] || touch "$W/pages/.nojekyll"
P=${PROJ:-/home/user/hearthmoor}
if [ ! -d $P/.git ]; then git clone -q --branch next https://github.com/minimick50/hearthmoor $P; fi
cd $P && git config --unset-all remote.origin.fetch; git config --add remote.origin.fetch '+refs/heads/main:refs/remotes/origin/main'; git config --add remote.origin.fetch '+refs/heads/next:refs/remotes/origin/next'; git config user.name Hearthmoor; git config user.email hearthmoor@localhost
git fetch -q origin; git branch -q --track main origin/main 2>/dev/null; cp -n "$W/probe_spots.gd" tests/probe.gd
[ -d service/node_modules ] || (cd service && npm ci --silent > "$W/npm.log" 2>&1)
echo "godot $($G --version 2>/dev/null | tail -1)"; $T/blender/bin/python -c "import bpy; print('blender', bpy.app.version_string)" 2>/dev/null; ls -la "$W/engine/tpl" | awk 'NR>3{print $5,$9}'
