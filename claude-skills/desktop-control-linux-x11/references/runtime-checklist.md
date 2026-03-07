# Runtime Checklist

Use this file before claiming Linux/X11 computer-use is ready.

## Environment

- `echo $DISPLAY`
- `echo $XDG_SESSION_TYPE`
- `xdpyinfo -display <DISPLAY>` succeeds
- screenshot command works:
  - `DISPLAY=<DISPLAY> import -window root /tmp/check.png`

## Input Backends

Preferred on X11:

- `xdotool`
- `pyautogui` as backup

Check:

```bash
command -v xdotool
python3 -c "import pyautogui"
```

## Session Services

Check these when GUI controls fail silently:

```bash
command -v dbus-launch
command -v xdg-desktop-portal
command -v xdg-desktop-portal-gtk
command -v xdg-desktop-portal-gnome
```

## Window Management

If uploads, dialogs, or focus activation behave strangely, check whether a WM exists.

Good signals:

- `wmctrl -m` returns WM info
- root window exposes `_NET_SUPPORTING_WM_CHECK`

## Practical Stability Order

Most stable to least stable:

1. isolated VM / remote host
2. separate user session / RDP
3. `Xephyr` or `Xvfb` with a WM
4. same desktop foreground automation
