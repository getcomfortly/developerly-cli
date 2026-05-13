#!/usr/bin/env sh
# install.sh — install the Developerly CLI.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/getcomfortly/developerly-cli/main/install.sh | sh
#
# Resolves the latest release asset for your OS+arch from
# https://github.com/getcomfortly/developerly-cli/releases/tag/latest,
# extracts the binary, and drops it into a writable PATH dir. Defaults
# to $HOME/.local/bin (no sudo); falls back to /usr/local/bin if that
# directory is writable. Override with INSTALL_DIR=/somewhere.
#
# After install: developerly auth login --token dvly_xxx
# Then (optional, for TUI status chip): developerly hooks install
#
# This file is mirrored from cli/install.sh in the getcomfortly/developerly
# monorepo. Edit it there.

set -eu

REPO="getcomfortly/developerly-cli"
BIN="developerly"

# ---- target dir ------------------------------------------------------------
INSTALL_DIR="${INSTALL_DIR:-}"
if [ -z "$INSTALL_DIR" ]; then
    if mkdir -p "$HOME/.local/bin" 2>/dev/null && [ -w "$HOME/.local/bin" ]; then
        INSTALL_DIR="$HOME/.local/bin"
    elif [ -w /usr/local/bin ]; then
        INSTALL_DIR="/usr/local/bin"
    else
        echo "Could not find a writable install dir. Set INSTALL_DIR=... and re-run." >&2
        exit 1
    fi
fi

# ---- platform --------------------------------------------------------------
os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$os" in
    linux|darwin) ;;
    *) echo "Unsupported OS: $os (linux / darwin only)" >&2; exit 1 ;;
esac
arch=$(uname -m)
case "$arch" in
    x86_64|amd64) arch="amd64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) echo "Unsupported arch: $arch (amd64 / arm64 only)" >&2; exit 1 ;;
esac

# ---- find asset url --------------------------------------------------------
api="https://api.github.com/repos/$REPO/releases/tags/latest"
# Use grep+sed (not jq) so we don't add an install-time dependency. The
# `tag_name`/release shape only ever has one matching tarball per arch.
asset_url=$(curl -fsSL "$api" \
    | grep '"browser_download_url"' \
    | grep "_${os}_${arch}\\.tar\\.gz" \
    | head -n1 \
    | sed -E 's/.*"(https:[^"]+)".*/\1/')

if [ -z "$asset_url" ]; then
    echo "No asset found for ${os}/${arch} at $api" >&2
    echo "Check the release page: https://github.com/$REPO/releases/tag/latest" >&2
    exit 1
fi

# ---- download + install ----------------------------------------------------
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Downloading $asset_url"
curl -fsSL "$asset_url" -o "$tmp/asset.tar.gz"
tar -xzf "$tmp/asset.tar.gz" -C "$tmp"
if [ ! -f "$tmp/$BIN" ]; then
    echo "Archive at $asset_url is missing the $BIN binary" >&2
    exit 1
fi
install -m 0755 "$tmp/$BIN" "$INSTALL_DIR/$BIN"
echo "Installed $INSTALL_DIR/$BIN"

# ---- PATH hint -------------------------------------------------------------
case ":${PATH:-}:" in
    *":$INSTALL_DIR:"*) ;;
    *)
        echo
        echo "NOTE: $INSTALL_DIR is not on your PATH. Add this to your shell rc:"
        echo "    export PATH=\"$INSTALL_DIR:\$PATH\""
        ;;
esac

# ---- post-install hint -----------------------------------------------------
echo
echo "Next steps:"
echo "  $BIN auth login --token dvly_xxx"
echo "  $BIN hooks install   # optional: claude status hooks for the TUI"
