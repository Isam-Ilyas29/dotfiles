; komorebi.ahk: every komorebi window command, on the Windows key (dwm/beansprout style, h/j/k/l).
; Layout: master window on the left (55%), everything else stacked on the right.
; Win+F1 shows this list on screen.

; full path, so it works even if this script started before komorebi was on PATH
KOMOREBIC_EXE := A_ProgramFiles "\komorebi\bin\komorebic.exe"
if !FileExist(KOMOREBIC_EXE)
    KOMOREBIC_EXE := "komorebic.exe"
Komorebic(cmd) => RunWait('"' KOMOREBIC_EXE '" ' cmd, , "Hide")

; ---------------- Win+L: free it from Windows' lock screen ----------------
; While this script runs as admin (the "hotkeys" scheduled task), Windows' own Win+L lock is switched
; off so Win+L can mean "focus right", and Win+Esc locks the screen instead. When the script exits,
; Win+L locks again as normal. Started without admin (double-clicked), Win+L just keeps locking.
LOCK_KEY := "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System"
SetWinLLock(on) {
    if !A_IsAdmin                                     ; only admins may change this setting
        return
    try RegWrite(on ? 0 : 1, "REG_DWORD", LOCK_KEY, "DisableLockWorkstation")
    catch as e
        MsgBox("Couldn't change the Win+L setting:`n" e.Message, "komorebi.ahk")
}
LockScreen() {
    SetWinLLock(true)
    DllCall("LockWorkStation")
    Sleep(1500)
    SetWinLLock(false)
}
SetWinLLock(false)
OnExit((*) => SetWinLLock(true))
#Escape::LockScreen()

; ---------------- focus, move, stack (h j k l or arrows) ----------------
#h::Komorebic("focus left")
#j::Komorebic("focus down")
#k::Komorebic("focus up")
#l::Komorebic("focus right")
#Left::Komorebic("focus left")
#Down::Komorebic("focus down")
#Up::Komorebic("focus up")
#Right::Komorebic("focus right")
#Tab::Komorebic("cycle-focus next")                  ; replaces Task View
#+Tab::Komorebic("cycle-focus previous")

#+h::Komorebic("move left")
#+j::Komorebic("move down")
#+k::Komorebic("move up")
#+l::Komorebic("move right")
#+Left::Komorebic("move left")
#+Down::Komorebic("move down")
#+Up::Komorebic("move up")
#+Right::Komorebic("move right")

#^h::Komorebic("stack left")                         ; merge with the neighbour into tabs
#^j::Komorebic("stack down")
#^k::Komorebic("stack up")
#^l::Komorebic("stack right")
#u::Komorebic("unstack")
#[::Komorebic("cycle-stack previous")                ; switch tab inside a stack
#]::Komorebic("cycle-stack next")

; ---------------- master and size ----------------
#Enter::Komorebic("promote")                         ; swap focused window into the master slot
#+Enter::Komorebic("promote-focus")                  ; jump focus to the master window
#-::Komorebic("resize-axis horizontal decrease")     ; narrower
#=::Komorebic("resize-axis horizontal increase")     ; wider
#+-::Komorebic("resize-axis vertical decrease")      ; shorter
#+=::Komorebic("resize-axis vertical increase")      ; taller

; ---------------- window state ----------------
#f::Komorebic("toggle-float")                        ; float / back into the tiling (green border)
#+f::Komorebic("toggle-workspace-layer")             ; switch keyboard focus between tiled and floating windows
#m::Komorebic("toggle-monocle")                      ; one window fills the screen (orange border)
#+m::Komorebic("toggle-maximize")                    ; Windows' own maximize on/off (no border)
#+n::Komorebic("minimize")
#+i::Komorebic("toggle-lock")                        ; pin this window's slot so new windows don't move it
#^m::Komorebic("manage")                             ; force komorebi to tile this window
#^u::Komorebic("unmanage")                           ; stop tiling this window
#+c::Komorebic("close")
#t::RunUser(A_ProgramFiles "\Alacritty\alacritty.exe")   ; as your normal user

; ---------------- layouts ----------------
#Space::Komorebic("cycle-layout next")               ; replaces keyboard-layout switching
#+Space::Komorebic("cycle-layout previous")
#!v::Komorebic("change-layout vertical-stack")       ; master left, stack right (default)
#!r::Komorebic("change-layout right-main-vertical-stack")
#!h::Komorebic("change-layout horizontal-stack")
#!b::Komorebic("change-layout bsp")
#!c::Komorebic("change-layout columns")
#!w::Komorebic("change-layout rows")
#!g::Komorebic("change-layout grid")
#!u::Komorebic("change-layout ultrawide-vertical-stack")
#!s::Komorebic("change-layout scrolling")
#x::Komorebic("flip-layout horizontal")              ; mirror left/right
#+x::Komorebic("flip-layout vertical")               ; mirror top/bottom
#+t::Komorebic("retile")                             ; re-tidy everything
#o::Komorebic("toggle-tiling")                       ; tiling on/off for this workspace
#+p::Komorebic("toggle-pause")                       ; tiling on/off everywhere

; ---------------- workspaces (Win+number) and monitors ----------------
#1::Komorebic("focus-workspace 0")
#2::Komorebic("focus-workspace 1")
#3::Komorebic("focus-workspace 2")
#4::Komorebic("focus-workspace 3")
#5::Komorebic("focus-workspace 4")
#6::Komorebic("focus-workspace 5")
#7::Komorebic("focus-workspace 6")
#8::Komorebic("focus-workspace 7")
#9::Komorebic("focus-workspace 8")
#+1::Komorebic("move-to-workspace 0")                ; take the window there and follow it
#+2::Komorebic("move-to-workspace 1")
#+3::Komorebic("move-to-workspace 2")
#+4::Komorebic("move-to-workspace 3")
#+5::Komorebic("move-to-workspace 4")
#+6::Komorebic("move-to-workspace 5")
#+7::Komorebic("move-to-workspace 6")
#+8::Komorebic("move-to-workspace 7")
#+9::Komorebic("move-to-workspace 8")
#^1::Komorebic("send-to-workspace 0")                ; send the window there, stay here
#^2::Komorebic("send-to-workspace 1")
#^3::Komorebic("send-to-workspace 2")
#^4::Komorebic("send-to-workspace 3")
#^5::Komorebic("send-to-workspace 4")
#^6::Komorebic("send-to-workspace 5")
#^7::Komorebic("send-to-workspace 6")
#^8::Komorebic("send-to-workspace 7")
#^9::Komorebic("send-to-workspace 8")
#SC029::Komorebic("focus-last-workspace")                ; back to the previous workspace
#+SC029::Komorebic("move-to-last-workspace")
#^Left::Komorebic("cycle-workspace previous")        ; replaces Windows' virtual-desktop switching
#^Right::Komorebic("cycle-workspace next")
#PgUp::Komorebic("cycle-monitor previous")
#PgDn::Komorebic("cycle-monitor next")
#+PgUp::Komorebic("cycle-move-to-monitor previous")
#+PgDn::Komorebic("cycle-move-to-monitor next")

; ---------------- mouse: works on windows without a title bar (Alacritty) ----------------
; Win+drag moves a window; drop it on another tiled window to swap them.
; Win+Shift+drag resizes from the nearest edge or corner.
#LButton:: {
    MouseGetPos(, , &hwnd)
    hwnd := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    WinActivate(hwnd)
    PostMessage(0xA1, 2, 0, , hwnd)                  ; act as if the title bar was grabbed
}
#+LButton:: {
    CoordMode("Mouse", "Screen")
    MouseGetPos(&mx, &my, &hwnd)
    hwnd := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    WinGetPos(&x, &y, &w, &h, hwnd)
    col := (mx < x + w / 3) ? 0 : (mx > x + 2 * w / 3) ? 2 : 1
    row := (my < y + h / 3) ? 0 : (my > y + 2 * h / 3) ? 2 : 1
    edge := [[13, 12, 14], [10, 17, 11], [16, 15, 17]][row + 1][col + 1]   ; Windows hit-test codes
    WinActivate(hwnd)
    PostMessage(0xA1, edge, 0, , hwnd)               ; act as if that edge was grabbed
}

; ---------------- control ----------------
#+r:: {                                              ; reload komorebi config and these hotkeys
    Komorebic("reload-configuration")
    Reload()
}
; ---------------- cheat sheet: Win+F1 shows / hides it, Esc hides it ----------------
CHEAT := 0
#F1::ShowCheatSheet()
ShowCheatSheet() {
    global CHEAT
    if CHEAT {
        CHEAT.Destroy()
        CHEAT := 0
        return
    }
    g := Gui("+AlwaysOnTop -Caption +Border +ToolWindow", "komorebi cheat sheet")
    g.BackColor := "0A0A0A"
    g.MarginX := 24, g.MarginY := 20
    FONT := "Consolas"
    col := [24, 500]                                  ; x of the two columns
    y := [20, 20]                                     ; next free line in each column
    Head(c, text, colour := "40C4FF") {
        g.SetFont("s11 bold c" colour, FONT)
        g.Add("Text", "x" col[c] " y" y[c] " w440 BackgroundTrans", text)
        y[c] += 26
    }
    Row(c, key, what, keyColour := "FFAB40") {
        g.SetFont("s10 norm c" keyColour, FONT)
        g.Add("Text", "x" col[c] " y" y[c] " w172 BackgroundTrans", key)
        g.SetFont("s10 norm cF8F8F0", FONT)
        g.Add("Text", "x" (col[c] + 176) " y" y[c] " w280 BackgroundTrans", what)
        y[c] += 20
    }
    Gap(c) => y[c] += 12

    ; ----- left column: everyday -----
    Head(1, "GET AROUND")
    Row(1, "Win h j k l", "focus ← ↓ ↑ →  (arrows too)")
    Row(1, "Win Tab", "next window  (+Shift: previous)")
    Row(1, "Win 1-9", "go to workspace")
    Row(1, "Win ``", "back to last workspace")
    Gap(1)
    Head(1, "REARRANGE")
    Row(1, "Win Shift h j k l", "move window ← ↓ ↑ →")
    Row(1, "Win Enter", "make it the big window")
    Row(1, "Win - / =", "narrower / wider")
    Row(1, "Win drag", "move; drop on a window to swap")
    Row(1, "Win Shift drag", "resize from the nearest edge")
    Row(1, "Win Shift 1-9", "take window to workspace")
    Row(1, "Win Ctrl 1-9", "send it there, stay here")
    Gap(1)
    Head(1, "OPEN / FOCUS")
    Row(1, "F12", "dropdown terminal")
    Row(1, "Win T", "new terminal")
    Row(1, "Alt Space", "launch apps, search the web")
    Row(1, "Win M", "just this window (again: undo)")
    Row(1, "Win Shift C", "close window")
    Gap(1)
    Head(1, "LAYOUT")
    Row(1, "Win Space", "try the next layout")
    Row(1, "Win Alt V", "back to default (big on left)")
    Row(1, "Win X", "mirror left ↔ right")
    Row(1, "Win Shift T", "retile: tidy everything")

    ; ----- right column: when something looks wrong -----
    Head(2, "FIX IT", "FF5252")
    Row(2, "empty gap in a column", "Win J onto it, then Win Ctrl U", "FF8A80")
    Row(2, "window won't tile", "Win Ctrl M", "FF8A80")
    Row(2, "full screen, no border", "Win Shift M  (or F11 in the app)", "FF8A80")
    Row(2, "layout / sizes wrong", "Win Shift T", "FF8A80")
    Row(2, "other windows vanished", "Win M  (monocle off)", "FF8A80")
    Row(2, "keys dead, Win L locks", "Start-ScheduledTask hotkeys", "FF8A80")
    Row(2, "edited a config", "Win Shift R  (reload)", "FF8A80")
    Row(2, "dropdown old settings", "exit in it, then Win Shift R", "FF8A80")
    Gap(2)
    Head(2, "BORDER COLOUR = STATE")
    Row(2, "blue", "the focused window", "40C4FF")
    Row(2, "orange", "monocle: Win M to undo", "FFAB40")
    Row(2, "green", "floating: Win F to tile it", "B2FF59")
    Row(2, "magenta", "stack of tabs: Win U to undo", "E040FB")
    Row(2, "no border", "maximized / not tiled: see above", "6C6C6C")
    Gap(2)
    Head(2, "OCCASIONAL")
    Row(2, "Win Ctrl h j k l", "stack into tabs")
    Row(2, "Win [ / ]", "switch tab in a stack")
    Row(2, "Win Shift - / =", "shorter / taller")
    Row(2, "Win Shift Enter", "focus the big window")
    Row(2, "Win F", "float / tile")
    Row(2, "Win Shift F", "focus floating ↔ tiled")
    Row(2, "Win Shift N / I", "minimize / pin its slot")
    Row(2, "Win O / Shift P", "tiling off: here / everywhere")
    Row(2, "Win PgUp / PgDn", "other monitor  (+Shift: move)")
    Row(2, "Win Alt + letter", "layout: v r h b c w g u s")
    Row(2, "Win Esc", "lock screen")

    bottom := Max(y[1], y[2]) + 8
    g.SetFont("s9 norm c6C6C6C", FONT)
    g.Add("Text", "x" col[1] " y" bottom " w900 BackgroundTrans",
        "Win F1 or Esc to close   ·   every key: dotfiles/README.md")
    g.OnEvent("Escape", (*) => ShowCheatSheet())
    CHEAT := g
    g.Show("AutoSize Center")
}
