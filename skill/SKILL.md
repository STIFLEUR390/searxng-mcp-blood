---
name: searxng-mcp
description: Use the searxng-mcp Blood binary to search the web via a SearXNG instance and extract page content. Use when the user wants privacy-friendly internet search or page extraction through this tool.
---

# searxng-mcp (Blood)

CLI binary `searxng_mcp`. Communicates over stdio as an MCP server.

## Configuration

Set `SEARXNG_URL` to your SearXNG instance (default `http://localhost:8888`), e.g. `https://searxng.applix.fr`.

Optional: `SEARXNG_TIMEOUT_MS` (500–300000, default 30000).

CLI flags: `--url/-u <url>`, `--help`, `--version`.

## MCP tools

- `searxng_search` — general web search (any category), with language, pageno, time_range, safesearch, engines, limit, include/exclude domains, categories.
- `searxng_search_news`, `searxng_search_images`, `searxng_search_videos` — dedicated searches.
- `searxng_autocomplete` — query suggestions.
- `searxng_config` — instance categories + enabled engines.
- `searxng_extract_content` — fetch a page and extract clean text (structural filtering: drops header/footer/nav/sidebar/comments/ads by default; include_* to keep; max_length, start_char, headings_only).

## Usage

Run as MCP server over stdio:

```bash
SEARXNG_URL=https://searxng.applix.fr ./searxng_mcp
```

Or configure in your MCP client.
