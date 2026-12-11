#!/bin/sh
# Installs the Emscripten SDK system-wide for building Cute Framework for the web.
#
#   sudo ./install-emsdk.sh
#   sudo EMSDK_VERSION=6.0.13 EMSDK_DIR=/opt/emsdk ./install-emsdk.sh
#   sudo ./install-emsdk.sh --uninstall
#
# The SDK goes to ${EMSDK_DIR:-/opt/emsdk} at the pinned ${EMSDK_VERSION} and a
# /etc/profile.d/emsdk.sh hook puts emcc/em++ on the PATH of every new shell.
#
# Void Linux: missing prerequisites (git, python3, cmake, ninja, nodejs, curl,
# unzip) are installed with xbps-install. On other distributions install them
# with the native package manager first.
#
# Then build the web target (one cache per target):
#
#   ./build.sh --toolchain=toolchains/emscripten.autark -H autark-cache/web
#   ./autark-cache/web/waves.html        # serve it (or: emrun)
#
# Uninstall: sudo ./install-emsdk.sh --uninstall

set -eu

EMSDK_VERSION="${EMSDK_VERSION:-6.0.13}"
EMSDK_DIR="${EMSDK_DIR:-/opt/emsdk}"
PROFILE_HOOK="/etc/profile.d/emsdk.sh"
EMSDK_REPO="https://github.com/emscripten-core/emsdk.git"

die() {
	echo "install-emsdk: $*" >&2
	exit 1
}

info() {
	echo "==> $*"
}

require_root() {
	[ "$(id -u)" -eq 0 ] || die "must run as root (use sudo)"
}

uninstall() {
	require_root
	[ -d "$EMSDK_DIR" ] || [ ! -e "$PROFILE_HOOK" ] || rm -f "$PROFILE_HOOK"
	rm -rf "$EMSDK_DIR"
	rm -f "$PROFILE_HOOK"
	info "removed $EMSDK_DIR and $PROFILE_HOOK"
}

prerequisites() {
	missing=""
	for tool in git python3 cmake ninja node curl unzip; do
		command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
	done
	if [ -z "$missing" ]; then
		return 0
	fi
	info "missing prerequisites:$missing"
	if command -v xbps-install >/dev/null 2>&1; then
		info "installing them with xbps-install (Void Linux)"
		# shellcheck disable=SC2086
		xbps-install -Sy $missing
	elif command -v apt-get >/dev/null 2>&1; then
		info "installing them with apt-get"
		apt-get update -qq && apt-get install -y $missing
	else
		die "install$missing with your package manager and rerun"
	fi
}

install_sdk() {
	prerequisites

	if [ -d "$EMSDK_DIR/.git" ]; then
		info "updating the emsdk checkout in $EMSDK_DIR"
		git -C "$EMSDK_DIR" fetch --depth 1 origin && git -C "$EMSDK_DIR" reset --hard origin/HEAD
	else
		info "cloning emsdk into $EMSDK_DIR"
		mkdir -p "$(dirname "$EMSDK_DIR")"
		git clone --depth 1 "$EMSDK_REPO" "$EMSDK_DIR"
	fi

	info "installing Emscripten $EMSDK_VERSION (this downloads a few hundred MB)"
	"$EMSDK_DIR/emsdk" install "$EMSDK_VERSION"
	info "activating Emscripten $EMSDK_VERSION"
	"$EMSDK_DIR/emsdk" activate "$EMSDK_VERSION"

	cat > "$PROFILE_HOOK" <<EOF
# Emscripten SDK, installed by Cute Framework's install-emsdk.sh
if [ -f "$EMSDK_DIR/emsdk_env.sh" ]; then
	. "$EMSDK_DIR/emsdk_env.sh" >/dev/null 2>&1 || true
fi
EOF
	chmod 0644 "$PROFILE_HOOK"

	# Anything written during activation must stay readable by non-root users.
	chmod -R a+rX "$EMSDK_DIR" || true

	info "verifying"
	# shellcheck disable=SC1090
	. "$EMSDK_DIR/emsdk_env.sh" >/dev/null 2>&1 || true
	command -v emcc >/dev/null 2>&1 || die "emcc is not on PATH after activation"
	emcc --version | head -n 1

	cat <<EOF

Emscripten $EMSDK_VERSION is installed in $EMSDK_DIR.

New shells pick it up from $PROFILE_HOOK (or run: . $EMSDK_DIR/emsdk_env.sh).
Build the web target with:

    ./build.sh --toolchain=toolchains/emscripten.autark -H autark-cache/web

EOF
}

case "${1:-}" in
	--uninstall|un)
		uninstall
		;;
	-h|--help)
		sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'
		;;
	"")
		require_root
		install_sdk
		;;
	*)
		die "unknown option: $1 (see --help)"
		;;
esac

