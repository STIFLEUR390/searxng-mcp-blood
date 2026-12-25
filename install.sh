#!/usr/bin/env bash
set -euo pipefail

REPO="STIFLEUR390/searxng-mcp-blood"
BIN_NAME="searxng_mcp"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"

# Detect OS
OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
  Linux) OS_TAG="linux" ;;
  Darwin) OS_TAG="macos" ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac
case "$ARCH" in
  x86_64|amd64) ARCH_TAG="x86_64" ;;
  aarch64|arm64) ARCH_TAG="arm64" ;;
  *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;;
esac

# Determine latest release tag
TAG="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')"
if [ -z "$TAG" ]; then
  echo "Could not determine latest release" >&2
  exit 1
fi

ASSET="searxng_mcp-${OS_TAG}-${ARCH_TAG}"
URL="https://github.com/$REPO/releases/download/$TAG/$ASSET"

mkdir -p "$INSTALL_DIR"
echo "Downloading $ASSET ($TAG)..."
curl -fsSL "$URL" -o "$INSTALL_DIR/$BIN_NAME"
chmod +x "$INSTALL_DIR/$BIN_NAME"

echo "Installed $BIN_NAME to $INSTALL_DIR/$BIN_NAME"
echo "Make sure $INSTALL_DIR is in your PATH."
echo "Set SEARXNG_URL to your SearXNG instance, e.g. https://searxng.applix.fr"
