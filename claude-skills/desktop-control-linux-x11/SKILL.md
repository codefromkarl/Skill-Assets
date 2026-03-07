---
name: desktop-control-linux-x11
description: Linux/X11 computer-use workflow for GPT-driven mouse-keyboard control with screenshot feedback, action execution, and GUI troubleshooting. Use when tasks require the `computer` tool, Linux desktop input injection, X11/`DISPLAY` handling, `xdotool` or `pyautogui` execution, or diagnosis of focus, scroll, clipboard, upload, and window-manager issues in desktop automation.
---

# Desktop Control Linux X11

Use this skill for Linux/X11 desktop automation tasks that depend on GPT deciding actions and a local executor performing them.

## Quick Start

1. Confirm the task is legitimate desktop automation and not evasion of anti-abuse or security controls.
2. Check runtime prerequisites using `references/runtime-checklist.md`.
3. Run the standard loop:
   - send task to model with `computer` tool
   - extract `computer_call`
   - execute actions locally
   - capture screenshot
   - return `computer_call_output`
4. If GUI behavior is unstable, switch to the fallback tree in `references/gui-fallbacks.md`.

## Standard Loop

Use this order every time:

1. **Prepare environment**
   - confirm `DISPLAY`
   - confirm screenshot command works
   - confirm input backend is available (`xdotool` preferred on X11)
2. **Create model request**
   - use `Responses API`
   - enable `tools=[{"type": "computer", ...}]`
   - provide a concrete task prompt
3. **Read model output**
   - locate `computer_call`
   - extract `actions`
4. **Enforce approval boundary**
   - pause on messaging, deletion, uploads, payments, secrets, or account changes unless the user explicitly authorized the action
5. **Execute actions**
   - map `click`, `double_click`, `keypress`, `type`, `scroll`, `wait`
6. **Capture screenshot**
   - capture root window
   - send screenshot back as `computer_call_output`
7. **Repeat until completion**

## Action Mapping

Prefer deterministic mappings:

- `click` -> move + click at coordinates
- `double_click` -> move + repeated click
- `keypress` -> key combo
- `type` -> direct text typing
- `scroll` -> scroll event in the currently targeted region
- `wait` -> short sleep

## Operating Rules

- Prefer X11 event injection over ad hoc OCR-style clicking.
- Prefer browser-native automation like `Playwright` when the task is purely web and DOM access is available.
- Prefer keyboard-driven workflows over fragile GUI micro-targeting.
- Prefer dragging visible scrollbars or using `PageUp`/`PageDown` over wheel scrolling when chat panes or self-drawn widgets ignore wheel events.
- Treat uploads, file choosers, clipboard, and self-drawn toolbars as high-friction areas.

## Escalation Path

When the primary path fails, inspect in this order:

1. wrong `DISPLAY`
2. missing input backend
3. missing window manager
4. missing session services (`dbus`, portal)
5. widget-specific limitation (self-drawn app, chat pane, upload button)

Then read:

- `references/runtime-checklist.md`
- `references/gui-fallbacks.md`
