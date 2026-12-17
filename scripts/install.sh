#!/bin/sh
set -eu

REPO="pacoVela/vi-mongo-jurassic"
BIN_NAME="vimongo-jurassic"

detect_os() {
	case "$(uname -s)" in
		Linux)  echo "linux" ;;
		Darwin) echo "darwin" ;;
		MINGW*|MSYS*|CYGWIN*) echo "Windows" ;;
		*) echo "unsupported" ;;
	esac
}

detect_arch() {
	case "$(uname -m)" in
		x86_64|amd64) echo "amd64" ;;
		arm64|aarch64) echo "arm64" ;;
		*) echo "unsupported" ;;
	esac
}

err() { printf 'error: %s\n' "$*" >&2; exit 1; }
info() { printf '%s\n' "$*"; }

OS=$(detect_os)
ARCH=$(detect_arch)
[ "$OS" = "unsupported" ] && err "unsupported OS: $(uname -s)"
[ "$ARCH" = "unsupported" ] && err "unsupported arch: $(uname -m)"

if [ "$OS" = "Windows" ]; then
	err "use a release artifact directly on Windows: https://github.com/${REPO}/releases"
fi

VERSION="${VIMONGO_JURASSIC_VERSION:-}"
if [ -z "$VERSION" ]; then
	info "fetching latest release tag…"
	VERSION=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
		| grep '"tag_name"' | head -n1 | cut -d'"' -f4)
	[ -n "$VERSION" ] || err "could not determine latest version"
fi

ASSET="vimongo-jurassic_${OS}_${ARCH}.tar.gz"
URL="https://github.com/${REPO}/releases/download/${VERSION}/${ASSET}"

if [ -n "${VIMONGO_JURASSIC_INSTALL_DIR:-}" ]; then
	INSTALL_DIR="$VIMONGO_JURASSIC_INSTALL_DIR"
elif [ -w "/usr/local/bin" ] 2>/dev/null; then
	INSTALL_DIR="/usr/local/bin"
elif [ -d "$HOME/.local/bin" ]; then
	INSTALL_DIR="$HOME/.local/bin"
else
	INSTALL_DIR="$HOME/.local/bin"
	mkdir -p "$INSTALL_DIR"
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

info "downloading ${ASSET} (${VERSION})…"
curl -fsSL "$URL" -o "${TMP}/${ASSET}" || err "download failed: $URL"

curl -fsSL "${URL%/*}/checksums.txt" -o "$TMP/checksums.txt"
expected=$(awk -v file="$ASSET" '$2 == file { print $1 }' "$TMP/checksums.txt")
[ -n "$expected" ] || err "missing checksum for $ASSET"
if command -v sha256sum >/dev/null 2>&1; then
	actual=$(sha256sum "$TMP/$ASSET")
else
	actual=$(shasum -a 256 "$TMP/$ASSET")
fi
[ "${actual%% *}" = "$expected" ] || err "SHA-256 mismatch for $ASSET"

tar -xzf "$TMP/$ASSET" -C "$TMP" "$BIN_NAME"
BIN_PATH="$TMP/$BIN_NAME"
chmod +x "$BIN_PATH"

info "installing to ${INSTALL_DIR}…"
if [ -w "$INSTALL_DIR" ]; then
	mv "$BIN_PATH" "${INSTALL_DIR}/${BIN_NAME}"
else
	sudo mv "$BIN_PATH" "${INSTALL_DIR}/${BIN_NAME}"
fi

info ""
info "installed: ${INSTALL_DIR}/${BIN_NAME} (${VERSION})"
case ":$PATH:" in
	*":${INSTALL_DIR}:"*) ;;
	*) info "note: ${INSTALL_DIR} is not in your PATH" ;;
esac
