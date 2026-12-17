; dropdown.ahk: Yakuake/Guake-style dropdown Alacritty on F12.
; F12 when hidden: slides down from the top of the screen the mouse is on.
; F12 when focused: hides it. F12 when visible but not focused: focuses it.
; It keeps running while hidden, so your shell and anything in it survive.

; ---------------- settings ----------------
DD_KEY          := "F12"                 ; hotkey (AutoHotkey syntax, e.g. "^``" for Ctrl+`)
DD_DIR          := "~"                   ; WSL folder to start in, e.g. "~/fpga-aoc"
DD_TMUX         := "drop"                ; tmux session for the dropdown; "" = plain bash, no tmux
DD_HEIGHT       := 0.45                  ; fraction of the screen height
DD_WIDTH        := 0.90                  ; fraction of the screen width, centred (1.0 = edge to edge)
DD_OPACITY      := 0.95                  ; 1.0 = solid; only this terminal, your normal Alacritty windows stay solid
DD_OPACITY_MODE := "alacritty"           ; "alacritty" = background only; "window" = whole window incl. text (always works)
DD_ANIM_MS      := 0                     ; slide-down time in ms, 0 = instant (try 60 for a quick slide)
DD_PRELAUNCH    := true                  ; start it hidden at login so the first F12 is instant
DD_HIDE_ON_BLUR := false                 ; hide when you click away (Yakuake's "focus lost" option)
DD_EXE          := A_ProgramFiles "\Alacritty\alacritty.exe"
DD_TITLE        := "ALACRITTY_DROPDOWN"  ; komorebi ignores windows with this title
; ------------------------------------------

SetWinDelay(-1)                          ; AutoHotkey otherwise pauses 100 ms after every window command
Hotkey(DD_KEY, (*) => DropdownToggle())
if DD_HIDE_ON_BLUR
    SetTimer(DropdownWatch, 250)
if DD_PRELAUNCH && !DropdownFind()
    DropdownLaunch()

DropdownFind() {
    DetectHiddenWindows(true)
    return WinExist(DD_TITLE " ahk_exe alacritty.exe")
}

DropdownLaunch() {
    DetectHiddenWindows(true)
    ; windowed even if alacritty.toml says Maximized/Fullscreen for normal windows
    args := "--title " DD_TITLE " -o window.dynamic_title=false -o window.decorations='None' -o window.startup_mode='Windowed'"
    if DD_OPACITY_MODE = "alacritty"
        args .= " -o window.opacity=" Format("{:.2f}", DD_OPACITY)
    ; always its own command, so it never joins the "main" session that normal windows open
    args .= ' -e wsl.exe --cd "' DD_DIR '"'
    if DD_TMUX != ""
        args .= " -- $HOME/.local/bin/ta " DD_TMUX
    RunUser(DD_EXE, args)                    ; as your normal user, even when the hotkeys run as admin
    ; match the title: Alacritty also owns an untitled hidden helper window
    hwnd := WinWait(DD_TITLE " ahk_exe alacritty.exe", , 10)
    if !hwnd
        return 0
    WinSetExStyle("+0x80", hwnd)         ; tool window: no taskbar button, not in Alt+Tab
    WinHide(hwnd)
    return hwnd
}

DropdownToggle() {
    hwnd := DropdownFind()
    if !hwnd
        hwnd := DropdownLaunch()
    if !hwnd
        return
    if DllCall("IsWindowVisible", "Ptr", hwnd) && WinActive(hwnd)
        WinHide(hwnd)
    else
        DropdownShow(hwnd)
}

DropdownShow(hwnd) {
    ; work area of the monitor under the mouse (excludes the taskbar)
    CoordMode("Mouse", "Screen")
    MouseGetPos(&mx, &my)
    mon := MonitorGetPrimary()
    Loop MonitorGetCount() {
        MonitorGet(A_Index, &l, &t, &r, &b)
        if (mx >= l && mx < r && my >= t && my < b) {
            mon := A_Index
            break
        }
    }
    MonitorGetWorkArea(mon, &l, &t, &r, &b)
    w := Round((r - l) * DD_WIDTH)
    l := l + ((r - l) - w) // 2          ; centre it
    h := Round((b - t) * DD_HEIGHT)
    if WinGetMinMax(hwnd) != 0           ; a maximized window ignores WinMove, so un-maximize first
        WinRestore(hwnd)
    WinSetAlwaysOnTop(1, hwnd)
    if DD_OPACITY_MODE = "window"        ; applied on every show, so a Reload is enough to change it
        WinSetTransparent(Round(DD_OPACITY * 255), hwnd)
    if DD_ANIM_MS > 0 && !DllCall("IsWindowVisible", "Ptr", hwnd) {
        WinMove(l, t - h, w, h, hwnd)
        WinShow(hwnd)
        WinActivate(hwnd)
        steps := 8
        Loop steps {
            WinMove(l, t - h + Round(h * A_Index / steps), , , hwnd)
            Sleep(DD_ANIM_MS // steps)
        }
    } else {
        WinMove(l, t, w, h, hwnd)
        WinShow(hwnd)
    }
    WinActivate(hwnd)
    ; Alacritty resizes itself the first time it is shown; keep putting it back for 0.3 s (first show only)
    static seen := Map()
    if !seen.Has(hwnd) {
        seen[hwnd] := true
        Loop 15 {
            Sleep(20)
            if !WinExist(hwnd)               ; the terminal closed (e.g. its shell command failed)
                return
            WinGetPos(&x, &y, &cw, &ch, hwnd)
            if (x != l || y != t || cw != w || ch != h)
                WinMove(l, t, w, h, hwnd)
        }
    }
}

DropdownWatch() {
    hwnd := DropdownFind()
    if hwnd && DllCall("IsWindowVisible", "Ptr", hwnd) && !WinActive(hwnd)
        WinHide(hwnd)
}
