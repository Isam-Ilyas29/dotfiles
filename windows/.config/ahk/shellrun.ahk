; shellrun.ahk: start a program as your normal (non-admin) user, even though hotkeys.ahk runs as admin.
; Asks the desktop (Explorer) to launch it. This is the ShellRun example from AutoHotkey's Run docs.
;   ShellRun(file, args := "", dir := "", verb := "", show := 1)
ShellRun(prms*) {
    shellWindows := ComObject("Shell.Application").Windows
    desktop := shellWindows.FindWindowSW(0, 0, 8, 0, 1)                    ; SWC_DESKTOP, SWFO_NEEDDISPATCH
    tlb := ComObjQuery(desktop,
        "{4C96BE40-915C-11CF-99D3-00AA004AE837}",                          ; SID_STopLevelBrowser
        "{000214E2-0000-0000-C000-000000000046}")                          ; IID_IShellBrowser
    ComCall(15, tlb, "ptr*", sv := ComValue(13, 0))                         ; IShellBrowser.QueryActiveShellView
    NumPut("int64", 0x20400, "int64", 0x46000000000000C0, IID_IDispatch := Buffer(16))
    ComCall(15, sv, "uint", 0, "ptr", IID_IDispatch, "ptr*", sfvd := ComValue(9, 0))   ; IShellView.GetItemObject
    sfvd.Application.ShellExecute(prms*)                                    ; IShellDispatch2.ShellExecute
}

; Admin when started by the scheduled task, normal user when double-clicked.
RunUser(file, args := "") {
    if A_IsAdmin
        ShellRun(file, args)
    else
        Run('"' file '" ' args)
}
