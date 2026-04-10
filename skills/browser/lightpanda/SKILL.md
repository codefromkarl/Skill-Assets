---
name: lightpanda
description: >
  Lightpanda headless browser for content fetching, data extraction,
  and web monitoring. Use when curl/WebFetch fails on JS-rendered pages,
  when scraping dynamic content, or when interacting with websites.
  Supports fetch (html/markdown/semantic_tree), MCP tools (20 tools),
  and CDP server mode. 9x faster than Chrome, 16x less memory.
allowed-tools: Bash(lightpanda:*), Bash($HOME/.claude/skills/lightpanda/scripts/*)
---

# Lightpanda Headless Browser

<Purpose>

Lightpanda is a fast, lightweight headless browser written in Zig. This skill makes it available as a drop-in replacement for curl/WebFetch when dealing with JS-rendered pages.

Key advantages:
- **9x faster** than Chrome-based headless browsers
- **16x less memory** usage
- **Zero external dependencies** (no Chrome/Chromium required)
- Built-in MCP server mode with 20 interactive tools
- Native `fetch` command for single-URL content extraction

</Purpose>

<Use_When>

- User says "browse", "fetch page", "scrape", "render page", "monitor page", "get page content"
- curl/WebFetch/WebSearch returns empty content or missing JS-rendered sections
- Need to extract data from JavaScript-heavy SPAs or dynamically loaded content
- Need to monitor web pages for changes over time
- Need to interact with a page (click, fill forms, navigate) without full browser automation
- Working with pages that require JavaScript execution to display meaningful content

</Use_When>

<Do_Not_Use_When>

- Static pages where curl works fine (prefer curl for simplicity)
- Screenshots or PDF generation needed (use agent-browser instead)
- Complex multi-step browser automation requiring visual feedback (use agent-browser)
- User explicitly requests agent-browser or Chrome-based tools

</Do_Not_Use_When>

<Prerequisites>

Before using any lightpanda command, ensure the binary is available:

```bash
# Check if binary exists, build from source if missing
~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh status

# Force a build
~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh build

# Get binary path for use in commands
LP_BIN=$(~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh resolve)
```

If `lightpanda` is already in PATH (system install), no build is needed. The ensure script checks `~/Develop/tools/browser/zig-out/bin/lightpanda` first, then PATH, then builds from source.

Set a shell alias for convenience within the session:

```bash
alias lightpanda="$(~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh resolve)"
```

</Prerequisites>

<Operations>

## Op 1: fetch — Single URL Content Extraction

The `fetch` command loads a URL, waits for JS execution, and dumps the result. This is the most common operation.

```bash
# Get page as HTML (full rendered DOM)
lightpanda fetch --dump html --wait-until networkidle <URL>

# Get page as Markdown (AI-friendly, recommended default)
lightpanda fetch --dump markdown --wait-until networkidle <URL>

# Get semantic tree (structured content for AI reasoning)
lightpanda fetch --dump semantic_tree_text --wait-until networkidle <URL>
```

### Wait Strategies

| Option | Behavior |
|--------|----------|
| `--wait-until load` | Wait for the `load` event |
| `--wait-until domcontentloaded` | Wait for `DOMContentLoaded` event |
| `--wait-until networkidle` | Wait until no network activity (recommended for SPAs) |
| `--wait-until done` | Wait until all resources are loaded (default) |
| `--wait-ms 10000` | Fixed wait time in ms (overrides other wait options) |
| `--wait-selector "#content"` | Wait for a CSS selector to appear |
| `--wait-script "document.ready"` | Wait for a JS expression to return truthy |

### Content Filtering

```bash
# Strip scripts and styles for cleaner output
lightpanda fetch --dump markdown --strip-mode full --wait-until networkidle <URL>

# Strip only JavaScript
lightpanda fetch --dump markdown --strip-mode js --wait-until networkidle <URL>

# Strip only CSS
lightpanda fetch --dump markdown --strip-mode css --wait-until networkidle <URL>
```

Strip modes: `js` (scripts), `ui` (img/video/svg/css), `css` (stylesheets), `full` (all of the above). Can combine: `--strip-mode js,css`.

### Other Options

```bash
# Include iframe content
lightpanda fetch --dump html --with-frames --wait-until networkidle <URL>

# Add <base> tag for relative URL resolution
lightpanda fetch --dump html --with-base --wait-until networkidle <URL>

# Custom user agent
lightpanda fetch --dump markdown --user-agent "MyBot/1.0" <URL>

# Respect robots.txt
lightpanda fetch --dump markdown --obey-robots <URL>

# Use HTTP proxy
lightpanda fetch --dump markdown --http-proxy "http://proxy:8080" <URL>
```

### Recommended Default

For most AI agent use cases:

```bash
lightpanda fetch --dump markdown --wait-until networkidle --strip-mode full <URL>
```

## Op 2: mcp — Interactive MCP Server (20 Tools)

Starts an MCP stdio server that provides 20 interactive tools for page manipulation:

```bash
lightpanda mcp
```

This starts a JSON-RPC server on stdio. Tools available:

| Tool | Parameters | Description |
|------|-----------|-------------|
| `goto` | `url`, `timeout?`, `waitUntil?` | Navigate to URL |
| `navigate` | `url`, `timeout?`, `waitUntil?` | Alias for goto |
| `markdown` | `url?`, `timeout?`, `waitUntil?` | Get page as markdown |
| `links` | `url?`, `timeout?`, `waitUntil?` | Extract all links |
| `evaluate` | `script`, `url?`, `timeout?`, `waitUntil?` | Run JavaScript |
| `eval` | (same as evaluate) | Alias for evaluate |
| `semantic_tree` | `url?`, `backendNodeId?`, `maxDepth?`, `timeout?`, `waitUntil?` | Get semantic DOM tree |
| `nodeDetails` | `backendNodeId` | Get element details |
| `interactiveElements` | `url?`, `timeout?`, `waitUntil?` | List interactive elements |
| `structuredData` | `url?`, `timeout?`, `waitUntil?` | Extract JSON-LD, OpenGraph, etc. |
| `detectForms` | `url?`, `timeout?`, `waitUntil?` | Detect forms and fields |
| `findElement` | `role?`, `name?` | Find elements by ARIA role/name |
| `click` | `backendNodeId` | Click an element |
| `fill` | `backendNodeId`, `text` | Fill text into input |
| `scroll` | `backendNodeId?`, `x?`, `y?` | Scroll page or element |
| `waitForSelector` | `selector`, `timeout?` | Wait for CSS selector |
| `hover` | `backendNodeId` | Hover over element |
| `press` | `key`, `backendNodeId?` | Press keyboard key |
| `selectOption` | `backendNodeId`, `value` | Select dropdown option |
| `setChecked` | `backendNodeId`, `checked` | Check/uncheck checkbox |

### MCP Workflow Example

```bash
# Start MCP server and send commands via JSON-RPC
echo '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"goto","arguments":{"url":"https://example.com","waitUntil":"networkidle"}}}' | lightpanda mcp

# Get markdown content
echo '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"markdown"}}' | lightpanda mcp

# Find interactive elements
echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"interactiveElements"}}' | lightpanda mcp
```

## Op 3: serve — CDP WebSocket Server

Starts a CDP-compatible WebSocket server for Puppeteer/Playwright:

```bash
# Start with lifecycle script
~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh start
# Default: 127.0.0.1:9222

# Custom host/port
~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh start 0.0.0.0 9333

# Check status
~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh status

# Stop
~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh stop

# Restart
~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh restart
```

Connect from Puppeteer:

```javascript
const browser = await puppeteer.connect({
  browserWSEndpoint: 'ws://127.0.0.1:9222'
});
```

Connect from Playwright:

```javascript
const browser = await chromium.connectOverCDP('ws://127.0.0.1:9222');
```

## Op 4: monitor — Web Page Change Detection

No built-in monitor command exists. Use fetch + diff in a loop:

```bash
# Capture baseline
lightpanda fetch --dump markdown --wait-until networkidle <URL> > /tmp/page-baseline.md

# Later, check for changes
lightpanda fetch --dump markdown --wait-until networkidle <URL> > /tmp/page-current.md
diff /tmp/page-baseline.md /tmp/page-current.md

# Semantic tree comparison (for structural changes)
lightpanda fetch --dump semantic_tree_text --wait-until networkidle <URL> > /tmp/tree-baseline.txt
```

## Op 5: status — Build and Service Check

```bash
# Check binary availability
~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh status

# Check CDP server status
~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh status

# Full diagnostic
LP_BIN=$(~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh resolve) && \
  echo "Binary: $LP_BIN" && \
  "$LP_BIN" version && \
  ~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh status
```

</Operations>

<Decision_Tree>

```
Need page content (no interaction)?
├── Yes → Op 1: fetch
│         └── Format? markdown (default), html, semantic_tree_text
└── No → Need to interact with page?
    ├── Yes → How many interactions?
    │   ├── Few (1-5 clicks/fills) → Op 2: mcp (interactive tools)
    │   └── Many (complex flow) → Op 3: serve + Puppeteer/Playwright
    └── No → Monitoring for changes?
        └── Yes → Op 4: fetch + diff loop
```

Quick guide:
- **Just get the content** → `lightpanda fetch --dump markdown --wait-until networkidle <URL>`
- **Click/fill/search on a page** → `lightpanda mcp` (use `interactiveElements` + `click`/`fill`)
- **Complex multi-page automation** → `lightpanda serve` + Puppeteer script
- **Check if page changed** → `lightpanda fetch --dump markdown` + `diff`

</Decision_Tree>

<MCP_Tools_Reference>

### Navigation & Content

| Tool | Key Params | Use Case |
|------|-----------|----------|
| `goto` | `url` (required) | Navigate to page |
| `markdown` | `url?` (auto-navigate) | Get page as markdown |
| `links` | `url?` (auto-navigate) | Extract all `<a>` hrefs |
| `semantic_tree` | `url?`, `backendNodeId?`, `maxDepth?` | Structured DOM for reasoning |
| `nodeDetails` | `backendNodeId` (required) | Inspect specific element |

### Data Extraction

| Tool | Key Params | Use Case |
|------|-----------|----------|
| `interactiveElements` | `url?` | Find buttons, inputs, links |
| `structuredData` | `url?` | JSON-LD, OpenGraph, meta tags |
| `detectForms` | `url?` | Form structure and fields |
| `findElement` | `role?`, `name?` | Locate by ARIA role/name |

### Interaction

| Tool | Key Params | Use Case |
|------|-----------|----------|
| `click` | `backendNodeId` (required) | Click element |
| `fill` | `backendNodeId`, `text` (required) | Type into input |
| `scroll` | `x?`, `y?`, `backendNodeId?` | Scroll page or element |
| `hover` | `backendNodeId` (required) | Hover over element |
| `press` | `key` (required), `backendNodeId?` | Press keyboard key |
| `selectOption` | `backendNodeId`, `value` (required) | Select dropdown option |
| `setChecked` | `backendNodeId`, `checked` (required) | Toggle checkbox/radio |

### Scripting

| Tool | Key Params | Use Case |
|------|-----------|----------|
| `evaluate` | `script` (required), `url?` | Run arbitrary JavaScript |
| `eval` | (same as evaluate) | Alias for evaluate |
| `waitForSelector` | `selector` (required), `timeout?` | Wait for element |

### Common Parameter Details

**`waitUntil`** options: `load`, `domcontentloaded`, `networkidle`, `done`
**`timeout`** defaults to 10000ms for most tools
**`backendNodeId`** obtained from `interactiveElements`, `findElement`, or `semantic_tree`

</MCP_Tools_Reference>

<Error_Handling>

### Binary Not Found

```
ERROR: lightpanda binary not found
```
→ Run `~/.claude/skills/lightpanda/scripts/lightpanda-ensure.sh build`

### Fetch Timeout

```
ERROR: Error waiting for page load
```
→ Increase timeout: `--wait-ms 15000`
→ Use simpler wait: `--wait-until domcontentloaded` instead of `networkidle`
→ Check if URL is reachable: `curl -I <URL>`

### MCP "Page not loaded"

```
{"error":{"code":-32000,"message":"Page not loaded"}}
```
→ Must call `goto` with a URL before other tools
→ Or pass `url` parameter to auto-navigate

### MCP "Node not found"

```
{"error":{"code":-32602,"message":"Node not found"}}
```
→ `backendNodeId` is invalidated after navigation — re-fetch `interactiveElements`
→ Node IDs are session-scoped, don't persist across MCP restarts

### CDP Connection Refused

```
Error: connect ECONNREFUSED 127.0.0.1:9222
```
→ Start server: `~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh start`
→ Check status: `~/.claude/skills/lightpanda/scripts/lightpanda-serve.sh status`

### Build Failure

```
Build ERROR
```
→ Ensure `zig` is installed and in PATH
→ Check repo at `~/Develop/tools/browser` exists
→ Run `cd ~/Develop/tools/browser && make build` manually to see full errors

</Error_Handling>

<Integration>

### Replacing WebFetch/WebReader

When WebFetch returns empty or JS-missing content, switch to lightpanda:

```bash
# Instead of: WebFetch <URL>
# Use:
lightpanda fetch --dump markdown --wait-until networkidle <URL>
```

### Complementing agent-browser

Use lightpanda for **content extraction** tasks (faster, less overhead). Use agent-browser for **visual tasks** (screenshots, complex multi-step automation, PDFs).

### Within ralph/ultrawork Workflows

Lightpanda commands can be used as a data-gathering step in automated workflows:

```bash
# Get page content for analysis
CONTENT=$(lightpanda fetch --dump markdown --wait-until networkidle "$URL")

# Extract structured data
DATA=$(echo '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"structuredData","arguments":{"url":"'$URL'"}}}' | lightpanda mcp)
```

</Integration>
