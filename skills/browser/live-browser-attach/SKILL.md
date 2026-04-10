---
name: live-browser-attach
description: 复用当前已经登录的 Chrome/Chromium/Brave 浏览器会话。用户提到“直接连接我当前打开的浏览器”“不要重新登录”“复用当前登录态”“接管现有 tab”“attach 到现有浏览器”“reuse logged-in browser”“connect to existing Chrome/CDP”时使用。默认优先附着现有浏览器，而不是新开隔离会话。
allowed-tools: Bash(dev-browser:*), Bash(npx dev-browser:*), Bash(agent-browser:*), Bash(npx agent-browser:*), Bash(browser-use:*), Bash(uvx browser-use:*)
---

# Live Browser Attach

目标：让代理优先接入“用户当前正在使用且已经登录”的浏览器，而不是重新打开一个空白自动化浏览器。

## 默认策略

1. 用户明确要求复用当前登录态时，优先连接现有浏览器。
2. 默认优先 `dev-browser --connect`，其次 `agent-browser --auto-connect`，最后才是 `browser-use --connect` / `--cdp-url`。
3. 除非附着失败，不要先走“重新登录”“新建 profile”“导入 storage state”。
4. 如果用户要接管一个已经打开的页面，先列出 tab，再按 tab id 连接，不要直接新开页。

## 前置条件

Chromium 系浏览器需要开启 remote debugging。

- Chrome 144+：打开 `chrome://inspect/#remote-debugging` 并允许调试连接。
- 传统方式：

```bash
google-chrome --remote-debugging-port=9222
chrome.exe --remote-debugging-port=9222
```

## 首选工作流: dev-browser

### 1. 先附着并列出当前 tab

```bash
dev-browser --connect <<'EOF'
const tabs = await browser.listPages();
console.log(JSON.stringify(tabs, null, 2));
EOF
```

### 2. 接管一个已经打开的 tab

把上一步返回的 `id` 填进去：

```bash
dev-browser --connect <<'EOF'
const page = await browser.getPage("TARGET_ID");
console.log(JSON.stringify({
  title: await page.title(),
  url: page.url()
}, null, 2));
EOF
```

### 3. 在同一登录态里新开一个工作页

如果不需要接管现有 tab，而是想复用当前登录态开新页：

```bash
dev-browser --connect <<'EOF'
const page = await browser.getPage("work");
await page.goto("https://example.com/account");
console.log(await page.title());
EOF
```

说明：

- `browser.getPage("TARGET_ID")` 会接管现有 tab。
- `browser.getPage("work")` 会在已附着的浏览器上下文里创建或复用一个命名页，登录态继续沿用。

## 备选工作流: agent-browser

当用户明确要求 `agent-browser` 时，优先走 auto-connect 或 CDP，不要直接起新会话。

```bash
agent-browser --auto-connect tab
agent-browser --auto-connect snapshot -i
```

如果 auto-connect 不稳定，改用显式 CDP：

```bash
agent-browser --cdp 9222 tab
agent-browser --cdp 9222 snapshot -i
```

如果只是想从当前浏览器提取登录态以便后续复用：

```bash
agent-browser --auto-connect state save ./auth.json
```

## 备选工作流: browser-use

当用户明确要求 `browser-use` 时，优先连接现有浏览器，不要默认新开 headless Chromium。

### CLI

```bash
browser-use --connect open https://example.com
browser-use --connect state

browser-use --cdp-url http://127.0.0.1:9222 state
```

如果用户只要求“复用本机真实 Chrome profile”而不要求接管当前活跃窗口，也可以用：

```bash
browser-use --profile "Default" open https://gmail.com
```

注意：`--profile` 复用的是本机 Chrome profile；如果用户要的是“当前正在打开的那一个浏览器会话”，优先 `--connect` / `--cdp-url`。

### Python

```python
from browser_use import Browser

# 首选：附着到现有 CDP 浏览器
browser = Browser(cdp_url="http://127.0.0.1:9222")

# 备选：复用系统 Chrome profile
browser = Browser.from_system_chrome()
```

`Browser.from_system_chrome()` 适合复用登录态，但不一定等于“接管当前已经打开的那个 live session”；如果用户强调当前会话，优先 CDP 附着。

## 失败排查顺序

1. 先试自动连接。
2. 再试显式 `http://127.0.0.1:9222` 或对应 `ws://.../devtools/browser/...`。
3. 检查浏览器是否真的开启了 remote debugging。
4. 如果用户接受“复用登录态但不必接管当前窗口”，再退回 profile / storage state 方案。

## 响应原则

- 优先说“我会接入你当前已登录的浏览器”。
- 优先列出现有 tab，再决定接管哪个。
- 不要把“保存状态文件”当成第一方案。
- 只有在附着现有浏览器失败时，才建议重新登录或改用新 profile。
