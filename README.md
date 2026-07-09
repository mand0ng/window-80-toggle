# Window 80 Toggle

A tiny AutoHotkey window manager for faster `Win + Down`, `Win + Left`, and `Win + Right` workflows on Windows.

## What It Does

- `Win + Down`: toggles a maximized window into a centered focus size.
- `Win + Down` on an already centered window: minimizes it.
- `Win + Down` on another window: creates a clean cascade offset.
- `Win + Left`: snaps only the current window to the left half.
- `Win + Right`: snaps only the current window to the right half.
- No Windows Snap Assist app picker.

## Why

Windows Snap is useful, but sometimes it gets in the way. Window 80 Toggle keeps the muscle memory while making the behavior simpler, faster, and more predictable.

## Install

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. Download `window-80-toggle.ahk`.
3. Double-click the script to run it.

To start it automatically with Windows, place a shortcut to the script in:

```text
%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
```

## Customize

Open `window-80-toggle.ahk` and adjust these values:

```ahk
targetPercent := 0.90
offsetStep := 28
maxOffsetSteps := 5
```

- `targetPercent`: centered window size relative to the monitor work area.
- `offsetStep`: how far each cascaded window shifts down and right.
- `maxOffsetSteps`: how many cascade positions to try.

After editing, reload the script from the AutoHotkey tray icon, or restart it.

## Credits

Created by Pedro with help from Codex.

