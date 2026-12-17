; hotkeys.ahk: the one AutoHotkey script that runs at login (as admin, via the "hotkeys" scheduled task).
; Each feature lives in its own file next to this one; delete a line to turn that feature off.
#Requires AutoHotkey v2.0
#SingleInstance Force

#Include %A_ScriptDir%\shellrun.ahk
#Include %A_ScriptDir%\dropdown.ahk
#Include %A_ScriptDir%\komorebi.ahk
