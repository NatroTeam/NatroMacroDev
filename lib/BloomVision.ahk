BloomBetweenReps(scale, count, corner) {
    global LeftKey, RightKey, FwdKey, BackKey, TCLRKey, AFCLRKey, TCFBKey, AFCFBKey, ZoomOut
    static first_rep := true
    if first_rep {
        nm_CameraRotation("Up", 10)
        first_rep := false
        return
    }
    if !WinActive("Roblox ahk_exe RobloxPlayerBeta.exe") && !WinActive("Roblox ahk_exe ApplicationFrameHost.exe")
        return
    SendEvent "{" ZoomOut " 8}"
    BloomVision(scale, count, corner, [LeftKey, RightKey, FwdKey, BackKey], [TCLRKey, AFCLRKey, TCFBKey, AFCFBKey], 8000, false)
}

BloomVision(scale, count, corner, keys, dirs, duration := 65000, manage_mouse := true) {
    static dll := A_ScriptDir "\lib\BloomVision\BloomVision" (A_PtrSize*8) ".dll"
    static module := DllCall("LoadLibrary", "Str", dll, "Ptr")
    if !module
        throw Error("Cannot load " dll)
    state := Buffer(DllCall(dll "\bloom_size", "Cdecl UPtr"), 0)
    step := DllCall("GetProcAddress", "Ptr", module, "AStr", "bloom", "Ptr")
    hwnd := WinActive("Roblox ahk_exe RobloxPlayerBeta.exe")
    if !hwnd
        hwnd := WinActive("Roblox ahk_exe ApplicationFrameHost.exe")
    if !hwnd
        return
    WinGetClientPos &x, &y, &w, &h, "A"
    info := Buffer(40, 0)
    NumPut("UInt",40,"Int",w,"Int",-h,"UShort",1,"UShort",32,info)
    dc := DllCall("GetDC","Ptr",0,"Ptr")
    mem := DllCall("gdi32\CreateCompatibleDC","Ptr",dc,"Ptr")
    bmp := DllCall("gdi32\CreateDIBSection","Ptr",dc,"Ptr",info,"UInt",0,"Ptr*",&bits:=0,"Ptr",0,"UInt",0,"Ptr")
    old := DllCall("gdi32\SelectObject","Ptr",mem,"Ptr",bmp,"Ptr")
    held := Map(), startTime := A_TickCount
    try {
        if !bits || !old || !step
            return
        n := Max(1,Integer(count)), gap := 1.233, short := 5*scale, long := (1094+25*corner)*0.0045*scale
        legs := [[1,gap*(2*n+1)],[4,short]]
        loop n
            legs.Push([2,gap],[3,short],[2,gap],[4,long])
        legs.Push([1,gap*(2*n+0.5)],[3,short])
        loop n
            legs.Push([2,gap],[4,long],[2,1.5*gap],[3,short])
        if manage_mouse
            Send "{LButton down}"
        for leg in legs {
            remaining := leg[2]
            while remaining > 0 {
                if !WinActive("ahk_id " hwnd) || A_TickCount-startTime >= duration
                    return
                WinGetClientPos &x, &y, &cw, &ch, "ahk_id " hwnd
                if cw != w || ch != h
                    return
                if !DllCall("gdi32\BitBlt","Ptr",mem,"Int",0,"Int",0,"Int",w,"Int",h,"Ptr",dc,"Int",x,"Int",y,"UInt",0xCC0020)
                    return
                DllCall("gdi32\GdiFlush")
                mask := DllCall(step,"Ptr",state,"Ptr",bits,"Int",w,"Int",h,"UInt",A_TickCount,"Cdecl Int")
                ; Tracker.orbit and Tracker.last distinguish a vanished bloom from a timeout.
                if mask < 0 && NumGet(state, 20, "UInt") {
                    NumPut("UInt", 0, state, 20)
                    if ((A_TickCount-NumGet(state, 16, "UInt")) & 0xFFFFFFFF) >= 550 {
                        for diagonal in [5, 6, 10, 9] {
                            if !WinActive("ahk_id " hwnd)
                                return
                            move(diagonal)
                            Walk(2)
                        }
                        move(0)
                        continue
                    }
                }
                move(mask, dirs[leg[1]])
                if mask < 0 {
                    distance := Min(remaining,0.45)
                    Walk(distance)
                    remaining -= distance
                } else
                    Sleep 30
            }
        }

    } finally {
        for k,down in held
            if down
                Send "{" k " up}"
        if manage_mouse
            Send "{LButton up}"
        DllCall("gdi32\SelectObject","Ptr",mem,"Ptr",old)
        DllCall("gdi32\DeleteObject","Ptr",bmp)
        DllCall("gdi32\DeleteDC","Ptr",mem)
        DllCall("ReleaseDC","Ptr",0,"Ptr",dc)
    }

    move(direction, idle_key := "") {
        for i,k in keys {
            down := direction < 0 ? k = idle_key : !!(direction & (1 << (i-1)))
            if down != held.Get(k,false)
                Send "{" k (down ? " down}" : " up}")
            held[k] := down
        }
    }
}
