#!/bin/sh
# Resolves an installed SDL3 for CF_USE_SYSTEM_SDL.
#
# Cute Framework needs SDL3 3.4.0 or newer (SDL 3.x; SDL 4 is not accepted yet).
# The flags are taken from the sdl3 pkg-config module, so the SDL3 has to ship one
# (every distribution package does; a hand-built SDL3 needs -DCMAKE_INSTALL_PREFIX
# and SDL_INSTALL_PKGCONFIG_FILE, which is the default for its install target).
set -e

PKGCONF=${PKGCONF:-pkg-config}
MODULE=sdl3

if ! command -v "$PKGCONF" >/dev/null 2>&1; then
	echo "CF_USE_SYSTEM_SDL: '$PKGCONF' is not available; install pkgconf/pkg-config or unset CF_USE_SYSTEM_SDL" >&2
	exit 1
fi

if ! version=$("$PKGCONF" --modversion "$MODULE" 2>/dev/null); then
	echo "CF_USE_SYSTEM_SDL: no '$MODULE' pkg-config module found." >&2
	echo "Install SDL3 3.4.0 or newer (with its pkg-config file), point PKG_CONFIG_PATH at it," >&2
	echo "or unset CF_USE_SYSTEM_SDL to fetch and build the pinned release." >&2
	exit 1
fi

major=${version%%.*}
rest=${version#*.}
minor=${rest%%.*}
if [ "$major" != 3 ] || [ "$minor" -lt 4 ]; then
	echo "CF_USE_SYSTEM_SDL: found SDL3 $version, but Cute Framework needs 3.4.0 or newer (SDL 3.x)" >&2
	exit 1
fi

autark set "SDL3_SYSTEM_VERSION=$version"
autark set "SDL3_SYSTEM_CFLAGS=$("$PKGCONF" --cflags "$MODULE")"
autark set "SDL3_SYSTEM_LIBS=$("$PKGCONF" --libs "$MODULE")"

autark env PKGCONF
autark env PKG_CONFIG_PATH
autark env PKG_CONFIG_LIBDIR

