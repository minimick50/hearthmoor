#!/bin/bash
# Builds a smaller Godot for the finished game: the same engine and speed settings, without the parts that Hearthmoor never uses
# (physics, navigation, video, VR, Vulkan and so on). WebSockets and encryption stay, for playing with friends. Editing and testing still use the ordinary Godot.
# Run: tools/engine/build.sh <godot source folder> linux|windows|web     Needs scons, the Python zstandard module, gcc, mingw-w64 (Windows), emscripten (web).
# SDL is what reads controllers on Windows and Linux. A browser does that by itself.
# If the game starts to use something new (RigidBody3D, RegEx, HTTPRequest, mp3...), turn it on here first.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); SRC=$1; WHAT=$2; J=${J:-$(nproc)}
KEEP="modules_enabled_by_default=no module_gdscript_enabled=yes module_freetype_enabled=yes module_text_server_fb_enabled=yes module_svg_enabled=yes module_webp_enabled=yes module_ogg_enabled=yes module_vorbis_enabled=yes module_noise_enabled=yes module_websocket_enabled=yes module_mbedtls_enabled=yes"
OFF="deprecated=no minizip=no vulkan=no d3d12=no accesskit=no graphite=no disable_physics_2d=yes disable_physics_3d=yes disable_navigation_2d=yes disable_navigation_3d=yes disable_xr=yes disable_overrides=yes builtin_certs=no"
cd "$SRC"
# Panels and people take fewer calls to draw, which matters in a browser, where every call has to be passed on. Applied once.
patch -p1 -N -r - < "$HERE/fewer_calls.patch" || true
# Drawing programs are built when something is first drawn with them, side by side where the browser can, and kept. The game doesn't stop to wait for them.
patch -p1 -N -r - < "$HERE/no_waiting.patch" || true
case $WHAT in
	linux) scons platform=linuxbsd target=template_release arch=x86_64 production=yes lto=${LTO:-full} wayland=no sdl=yes $KEEP $OFF -j$J ;;
	# ANGLE stays: it draws the game through Direct3D on computers whose OpenGL driver is too old.
	windows) [ -d bin/build_deps/angle-x86_64-gcc ] || python3 misc/scripts/install_angle.py
		# A null pointer here is harmless on Windows, but older versions of Wine stop at it.
		sed -i 's/8, old_protect, nullptr);/8, old_protect, \&old_protect);/' platform/windows/os_windows.cpp
		x86_64-w64-mingw32-gcc-posix -O2 -c "$HERE/windows_shim.c" -o bin/windows_shim.o
		scons platform=windows target=template_release arch=x86_64 production=yes lto=${LTO:-full} use_mingw=yes angle=yes sdl=yes module_astcenc_enabled=yes linkflags="$PWD/bin/windows_shim.o" $KEEP $OFF -j$J ;;
	web) scons platform=web target=template_release production=yes threads=no sdl=no $KEEP $OFF -j$J ;;
esac
ls -la bin
