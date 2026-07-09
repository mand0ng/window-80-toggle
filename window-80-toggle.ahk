#Requires AutoHotkey v2.0
#SingleInstance Force

; Window 80 Toggle
; Created by Pedro with help from Codex.
; Custom Windows hotkeys for fast centered, cascaded, and side-snapped windows.

targetPercent := 0.90
offsetStep := 28
maxOffsetSteps := 5
tolerance := 12

#Down::{
    hwnd := GetUsableActiveWindow()
    if !hwnd
        return

    currentTarget := GetCurrentCenteredSlot(hwnd)
    nextTarget := GetAvailableCenteredBounds(hwnd)
    state := WinGetMinMax("ahk_id " hwnd)

    if state = 1 {
        MoveWindow(hwnd, nextTarget)
        return
    }

    WinGetPos(&x, &y, &w, &h, "ahk_id " hwnd)
    if currentTarget && IsSameBounds(x, y, w, h, currentTarget) {
        WinMinimize("ahk_id " hwnd)
        return
    }

    WinMaximize("ahk_id " hwnd)
}

#Left::{
    hwnd := GetUsableActiveWindow()
    if !hwnd
        return

    MoveWindow(hwnd, GetSideBounds(hwnd, "left"))
}

#Right::{
    hwnd := GetUsableActiveWindow()
    if !hwnd
        return

    MoveWindow(hwnd, GetSideBounds(hwnd, "right"))
}

GetUsableActiveWindow() {
    hwnd := WinExist("A")
    if !hwnd
        return 0

    return IsUsableWindow(hwnd) ? hwnd : 0
}

IsUsableWindow(hwnd) {
    title := WinGetTitle("ahk_id " hwnd)
    className := WinGetClass("ahk_id " hwnd)
    style := WinGetStyle("ahk_id " hwnd)

    ; Skip desktop/taskbar/system surfaces.
    if (title = "" && (className = "WorkerW" || className = "Progman"))
        return false
    if !(style & 0x10000000) ; WS_VISIBLE
        return false
    if WinGetMinMax("ahk_id " hwnd) = -1
        return false

    return true
}

GetCenteredBounds(hwnd) {
    global targetPercent
    area := GetWorkArea(hwnd)
    targetW := Round(area.w * targetPercent)
    targetH := Round(area.h * targetPercent)

    return {
        x: area.left + Round((area.w - targetW) / 2),
        y: area.top + Round((area.h - targetH) / 2),
        w: targetW,
        h: targetH
    }
}

GetAvailableCenteredBounds(hwnd) {
    global offsetStep, maxOffsetSteps
    base := GetCenteredBounds(hwnd)
    area := GetWorkArea(hwnd)

    Loop maxOffsetSteps + 1 {
        step := A_Index - 1
        candidate := ClampBounds({
            x: base.x + (offsetStep * step),
            y: base.y + (offsetStep * step),
            w: base.w,
            h: base.h
        }, area)

        if !IsBoundsOccupied(hwnd, candidate)
            return candidate
    }

    return ClampBounds({
        x: base.x + offsetStep,
        y: base.y + offsetStep,
        w: base.w,
        h: base.h
    }, area)
}

GetCurrentCenteredSlot(hwnd) {
    global offsetStep, maxOffsetSteps
    base := GetCenteredBounds(hwnd)
    area := GetWorkArea(hwnd)
    WinGetPos(&x, &y, &w, &h, "ahk_id " hwnd)

    Loop maxOffsetSteps + 1 {
        step := A_Index - 1
        candidate := ClampBounds({
            x: base.x + (offsetStep * step),
            y: base.y + (offsetStep * step),
            w: base.w,
            h: base.h
        }, area)

        if IsSameBounds(x, y, w, h, candidate)
            return candidate
    }

    return false
}

ClampBounds(bounds, area) {
    x := bounds.x
    y := bounds.y

    if x + bounds.w > area.right
        x := area.right - bounds.w
    if y + bounds.h > area.bottom
        y := area.bottom - bounds.h
    if x < area.left
        x := area.left
    if y < area.top
        y := area.top

    return {
        x: x,
        y: y,
        w: bounds.w,
        h: bounds.h
    }
}

IsBoundsOccupied(hwnd, candidate) {
    for otherHwnd in WinGetList() {
        if otherHwnd = hwnd
            continue
        if !IsUsableWindow(otherHwnd)
            continue
        if GetActiveMonitor(otherHwnd) != GetActiveMonitor(hwnd)
            continue

        WinGetPos(&x, &y, &w, &h, "ahk_id " otherHwnd)
        if IsSameBounds(x, y, w, h, candidate)
            return true
    }

    return false
}

GetSideBounds(hwnd, side) {
    area := GetWorkArea(hwnd)
    halfW := Round(area.w / 2)

    return {
        x: side = "left" ? area.left : area.left + area.w - halfW,
        y: area.top,
        w: halfW,
        h: area.h
    }
}

GetWorkArea(hwnd) {
    MonitorGetWorkArea(GetActiveMonitor(hwnd), &left, &top, &right, &bottom)
    return {
        left: left,
        top: top,
        right: right,
        bottom: bottom,
        w: right - left,
        h: bottom - top
    }
}

MoveWindow(hwnd, bounds) {
    if WinGetMinMax("ahk_id " hwnd)
        WinRestore("ahk_id " hwnd)
    WinMove(bounds.x, bounds.y, bounds.w, bounds.h, "ahk_id " hwnd)
}

IsSameBounds(x, y, w, h, target) {
    global tolerance
    return Abs(x - target.x) <= tolerance
        && Abs(y - target.y) <= tolerance
        && Abs(w - target.w) <= tolerance
        && Abs(h - target.h) <= tolerance
}

GetActiveMonitor(hwnd) {
    WinGetPos(&x, &y, &w, &h, "ahk_id " hwnd)
    centerX := x + (w / 2)
    centerY := y + (h / 2)

    count := MonitorGetCount()
    Loop count {
        MonitorGet(A_Index, &left, &top, &right, &bottom)
        if (centerX >= left && centerX < right && centerY >= top && centerY < bottom)
            return A_Index
    }

    return MonitorGetPrimary()
}
