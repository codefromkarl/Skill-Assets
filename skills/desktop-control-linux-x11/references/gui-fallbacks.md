# GUI Fallbacks

Use this file when clicks technically execute but the app does not respond as expected.

## Symptom: wheel scrolling does nothing

Try in this order:

1. click the content region first
2. drag the visible scrollbar
3. use `PageUp` / `PageDown`
4. only then retry wheel scrolling

## Symptom: upload button does nothing

Check in this order:

1. window is active
2. WM is present
3. portal / dialog services are present
4. app is not a self-drawn toolbar swallowing injected clicks

Fallbacks:

1. retry in a fuller session (`Xephyr` + WM, or separate X11 session)
2. try keyboard shortcut such as `Ctrl+O`
3. try drag-and-drop if supported
4. if still blocked, use an alternate transport such as link sharing, then reassess

## Symptom: clipboard paste fails

Assume paste is unreliable until proven otherwise.

Fallbacks:

1. type ASCII directly
2. use Unicode input for non-ASCII text
3. avoid relying on paste for critical messages

## Symptom: dialog does not appear after click

Possible causes:

- no WM
- focus lost
- widget is self-drawn
- event landed on wrong layer
- app requires a richer session chain

Response:

1. verify with screenshot and window tree
2. retry with slower hover -> press -> release sequence
3. move to a fuller session

## Symptom: same task is slow and brittle

Interpretation:

- this workflow is better suited to API or DOM automation than desktop automation
- desktop automation is still useful for fixed legacy flows, but not ideal for high-frequency interactive work
