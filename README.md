# searxng-mcp-blood

MCP (Model Context Protocol) server that plugs a [SearXNG](https://searxng.org) metasearch
instance into AI agents, rewritten in [Blood](https://github.com/anomalyco/blood).

Privacy-friendly **web, news, image and video search**, plus **clean page content extraction
with structural filtering** (no headers, footers, navbars or sidebars unless the agent asks
for them).

## Features

- Metasearch via any SearXNG instance (local, LAN or public).
- Agent-friendly compact text output.
- Content extraction with structural filtering.
- Cross-platform: Linux and macOS binaries via CI; Windows via manual build (Blood's
  Windows support is experimental).

## Tools

| Tool | What it does |
|------|--------------|
| `searxng_search` | General search on any SearXNG category |
| `searxng_search_news` | News search |
| `searxng_search_images` | Image search (image + thumbnail URLs) |
| `searxng_search_videos` | Video search |
| `searxng_autocomplete` | Query suggestions |
| `searxng_config` | Instance categories + enabled engines |
| `searxng_extract_content` | Fetch a page and extract filtered text |

## Requirements

- A running SearXNG instance with JSON format enabled.

## Configuration

```bash
SEARXNG_URL=https://searxng.applix.fr ./searxng_mcp
```

Optional: `SEARXNG_TIMEOUT_MS` (500–300000, default 30000).

CLI flags: `--url/-u <url>`, `--help`, `--version`.

## Build from source

Requires [Blood](https://github.com/anomalyco/blood) (0.0.23+) and Clang 16+.

```bash
cd app
blood pkg lock
blood build
```

## MCP client configuration

Example configs are in `config/`:

- `config/opencode.json` — OpenCode
- `config/claude-code.json` — Claude Code
- `config/codex.toml` — Codex

The binary path assumes install to `~/.local/share/searxng-mcp-blood/searxng_mcp`.
Set `SEARXNG_URL` to your instance.
