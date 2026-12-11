#!/bin/sh
# Validates an unpacked wgpu-native release for the CF_WEBGPU native (desktop) build.
#
#   wgpu_native.sh <root-dir> <lib-name>
#
# A release ships include/webgpu/{webgpu.h,wgpu.h}, which the optional WebGPU backend
# compiles against, and lib/<lib-name>, which it links. Publishes WGPU_NATIVE_LIB.
set -e

ROOT=${1:?usage: wgpu_native.sh <root-dir> <lib-name>}
LIBNAME=${2:?usage: wgpu_native.sh <root-dir> <lib-name>}

for header in webgpu.h wgpu.h; do
	if [ ! -f "$ROOT/include/webgpu/$header" ]; then
		echo "CF_WEBGPU: $ROOT does not look like a wgpu-native release: include/webgpu/$header is missing." >&2
		echo "Point CF_WGPU_NATIVE_DIR at an unpacked wgpu-native release (include/webgpu/, lib/), or unset it to fetch the pinned one." >&2
		exit 1
	fi
	autark dep "$ROOT/include/webgpu/$header"
done

if [ ! -f "$ROOT/lib/$LIBNAME" ]; then
	echo "CF_WEBGPU: $ROOT/lib/$LIBNAME is missing; the release does not ship this platform's library." >&2
	exit 1
fi
autark dep "$ROOT/lib/$LIBNAME"

autark set "WGPU_NATIVE_LIB=$ROOT/lib/$LIBNAME"

