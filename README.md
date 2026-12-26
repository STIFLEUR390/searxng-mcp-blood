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

## Prerequisites

- A running [SearXNG](https://searxng.org) instance with the JSON format enabled:

```yaml
# settings.yml
search:
  formats:
    - html
    - json
```

- `SEARXNG_URL` pointing at your instance (default `http://localhost:8888`).

## Installation

### One-line installer (Linux / macOS)

```bash
curl -fsSL https://raw.githubusercontent.com/STIFLEUR390/searxng-mcp-blood/main/install.sh | bash
```

The installer detects your OS/arch, downloads the latest release binary into
`~/.local/bin` (override with `INSTALL_DIR=/path`), and makes it executable.

### From a release

Download the binary for your platform from the
[releases page](https://github.com/STIFLEUR390/searxng-mcp-blood/releases) and place it
on your `PATH`.

### From source

Requires [Blood](https://github.com/anomalyco/blood) (0.0.23+) and Clang 16+.

```bash
cd app
blood pkg lock
blood build
```

## Usage

Run as an MCP server over stdio:

```bash
SEARXNG_URL=https://searxng.applix.fr searxng_mcp
```

### Environment variables

- `SEARXNG_URL` — base URL of your SearXNG instance.
- `SEARXNG_TIMEOUT_MS` — per-request timeout in ms (500–300000, default 30000).

### CLI flags

- `--url, -u <url>` — base URL (overrides `SEARXNG_URL`).
- `--help, -h` — show help.
- `--version, -V` — show version.

## Optional: JavaScript rendering

If [blood-browser](https://github.com/context-dot-dev/blood-browser) is on your `PATH`, `searxng_extract_content`
will use it to render JavaScript-heavy pages and return clean Markdown. Otherwise it falls back
to static HTML extraction.

Install blood-browser:

```bash
curl -fsSL https://raw.githubusercontent.com/context-dot-dev/blood-browser/main/install.sh | sh
```


Example configs are in `config/`:

- `config/opencode.json` — OpenCode
- `config/claude-code.json` — Claude Code
- `config/codex.toml` — Codex

The binary path assumes install to `~/.local/share/searxng-mcp-blood/searxng_mcp`.
Set `SEARXNG_URL` to your instance.

## License

MIT
