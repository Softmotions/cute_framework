#!/bin/sh
# Mirrors the sample assets into the cache: every samples/*_data directory and the app
# icon for the native build, the page assets in samples/emscripten for the web build.
#
# Every file this reads is registered with "autark dep", so the script reruns only when
# one of them changed -- a build with nothing to do copies nothing and prints nothing.
# The destination directories are registered as well, so deleting one from the cache
# repairs it on the next build.
#
#   sample_data.sh <samples-dir> <assets-dir> <cache-dir> <web 0|1>
set -e

SAMPLES=${1:?usage: sample_data.sh <samples-dir> <assets-dir> <cache-dir> <web 0|1>}
ASSETS=${2:?}
CACHE=${3:?}
WEB=${4:-0}

register() {
	[ -e "$1" ] || return 0
	autark dep "$1"
	[ -d "$1" ] || return 0
	for f in "$1"/*; do
		[ -e "$f" ] && register "$f"
	done
}

# Copies a directory only when it differs from the copy in the cache.
sync() {
	if ! diff -r "$1" "$2" >/dev/null 2>&1; then
		rm -rf "$2"
		cp -a "$1" "$CACHE/"
	fi
}

if [ "$WEB" = 1 ]; then
	register "$SAMPLES/emscripten"
	sync "$SAMPLES/emscripten" "$CACHE/emscripten"
	autark dep "$CACHE/emscripten"
else
	for d in "$SAMPLES"/*_data; do
		[ -d "$d" ] || continue
		n=$(basename "$d")
		register "$d"
		sync "$d" "$CACHE/$n"
		autark dep "$CACHE/$n"
	done
	if ! cmp -s "$ASSETS/CF_Logo_Pixel.png" "$CACHE/app_icon.png"; then
		cp -f "$ASSETS/CF_Logo_Pixel.png" "$CACHE/app_icon.png"
	fi
	autark dep "$CACHE/app_icon.png"
fi

