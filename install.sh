#!/usr/bin/env bash
set -euo pipefail

REPO="STIFLEUR390/searxng-mcp-blood"
BB_REPO="context-dot-dev/blood-browser"
BIN_NAME="searxng_mcp"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
BB_DIR="${BB_DIR:-$HOME/.local/bin}"

ask() {
  # ask "question" -> 0 if yes
  local q="$1"
  if [ -t 0 ]; then
    read -r -p "$q [y/N] " ans
    case "$ans" in [yY]*) return 0 ;; esac
  fi
  return 1
}

# ---- detect OS/arch ----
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

# ---- latest release tag ----
TAG="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')"
if [ -z "$TAG" ]; then
  echo "Could not determine latest release" >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
ASSET="searxng_mcp-${OS_TAG}-${ARCH_TAG}"
URL="https://github.com/$REPO/releases/download/$TAG/$ASSET"
echo "Downloading $ASSET ($TAG)..."
curl -fsSL "$URL" -o "$INSTALL_DIR/$BIN_NAME"
chmod +x "$INSTALL_DIR/$BIN_NAME"
echo "Installed $BIN_NAME to $INSTALL_DIR/$BIN_NAME"

# ---- optional blood-browser ----
BB_BIN="$BB_DIR/blood-browser"
if ask "Install blood-browser (for JS rendering)?"; then
  curl -fsSL "https://raw.githubusercontent.com/$BB_REPO/main/install.sh" -o /tmp/bb-install.sh
  sh /tmp/bb-install.sh install --prefix "$HOME/.local" 2>&1 | tail -3
  if [ -x "$HOME/.local/bin/blood-browser" ]; then
    BB_BIN="$HOME/.local/bin/blood-browser"
    echo "blood-browser installed: $BB_BIN"
  fi
fi

# ---- MCP client detection & configuration ----
SEARXNG_URL="${SEARXNG_URL:-https://searxng.applix.fr}"
BIN_PATH="$INSTALL_DIR/$BIN_NAME"

configure_opencode() {
  local cfg="$HOME/.config/opencode/opencode.json"
  if [ -f "$cfg" ]; then
    echo "OpenCode detected ($cfg)."
    if ask "Configure searxng-blood MCP in OpenCode?"; then
      # Use python? fallback to jq if available
      if command -v jq >/dev/null 2>&1; then
        local tmp
        tmp="$(mktemp)"
        jq --arg bin "$BIN_PATH" --arg url "$SEARXNG_URL" \
          '.mcp.servers["searxng-blood"] = {"type":"local","command":[$bin],"environment":{"SEARXNG_URL":$url}}' \
          "$cfg" > "$tmp" && mv "$tmp" "$cfg"
        echo "OpenCode configured."
      else
        echo "jq not found; skipping automatic edit. See config/opencode.json example." >&2
      fi
    fi
  fi
}

configure_claude() {
  local cfg="$HOME/.claude/settings.json"
  if [ -f "$cfg" ] || [ -d "$HOME/.claude" ]; then
    echo "Claude Code detected."
    mkdir -p "$HOME/.claude"
    if ask "Configure searxng-blood MCP in Claude Code?"; then
      if command -v jq >/dev/null 2>&1; then
        local tmp
        tmp="$(mktemp)"
        if [ -f "$cfg" ]; then
          jq --arg bin "$BIN_PATH" --arg url "$SEARXNG_URL" \
            '.mcpServers["searxng-blood"] = {"command":$bin,"env":{"SEARXNG_URL":$url}}' \
            "$cfg" > "$tmp" && mv "$tmp" "$cfg"
        else
          jq -n --arg bin "$BIN_PATH" --arg url "$SEARXNG_URL" \
            '{"mcpServers":{"searxng-blood":{"command":$bin,"env":{"SEARXNG_URL":$url}}}}' > "$cfg"
        fi
        echo "Claude Code configured."
      else
        echo "jq not found; see config/claude-code.json example." >&2
      fi
    fi
  fi
}

configure_codex() {
  local cfg="$HOME/.codex/config.toml"
  if [ -f "$cfg" ] || [ -d "$HOME/.codex" ]; then
    echo "Codex detected."
    if ask "Configure searxng-blood MCP in Codex?"; then
      mkdir -p "$HOME/.codex"
      if ! grep -q "searxng-blood" "$cfg" 2>/dev/null; then
        cat >> "$cfg" << TOML

[mcp_servers.searxng-blood]
command = "$BIN_PATH"
env = { SEARXNG_URL = "$SEARXNG_URL" }
TOML
        echo "Codex configured."
      else
        echo "searxng-blood already in Codex config."
      fi
    fi
  fi
}

# Detect clients
if [ -d "$HOME/.config/opencode" ]; then configure_opencode; fi
if [ -d "$HOME/.claude" ] || [ -f "$HOME/.claude.json" ]; then configure_claude; fi
if [ -d "$HOME/.codex" ]; then configure_codex; fi

echo
echo "Done. Make sure $INSTALL_DIR is in your PATH."
echo "Set SEARXNG_URL to your SearXNG instance if needed (current: $SEARXNG_URL)."
