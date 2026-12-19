class BloomVision {
	static run(hwnd, duration := 30000) {
		global LeftKey, RightKey, FwdKey, BackKey
		static dll := A_ScriptDir "\lib\BloomVision\BloomVision" (A_PtrSize*8) ".dll"
		static module := DllCall("LoadLibrary", "Str", dll, "Ptr")
		if !module
			throw Error("Cannot load " dll)
		step := DllCall("GetProcAddress", "Ptr", module, "AStr", "bloom", "Ptr")
		tracker := Buffer(DllCall(dll "\bloom_size", "Cdecl UPtr"), 0)
		target := "ahk_id " hwnd
		if !step || !WinActive(target)
			return
		GetRobloxClientPos()
		keys := [LeftKey, RightKey, FwdKey, BackKey]
		info := Buffer(40, 0)
		NumPut("UInt",40,"Int",w,"Int",-h,"UShort",1,"UShort",32,info)
		dc := DllCall("GetDC","Ptr",0,"Ptr")
		mem := DllCall("gdi32\CreateCompatibleDC","Ptr",dc,"Ptr")
		bmp := DllCall("gdi32\CreateDIBSection","Ptr",dc,"Ptr",info,"UInt",0,"Ptr*",&bits:=0,"Ptr",0,"UInt",0,"Ptr")
		old := DllCall("gdi32\SelectObject","Ptr",mem,"Ptr",bmp,"Ptr")
		held := 0
		try {
			if !bits || !old
				return
			started := A_TickCount
			Send "{LButton down}"
			while WinActive(target) {
				WinGetClientPos &x, &y, &cw, &ch, target
				if cw != w || ch != h
					return
				if !DllCall("gdi32\BitBlt","Ptr",mem,"Int",0,"Int",0,"Int",w,"Int",h,"Ptr",dc,"Int",x,"Int",y,"UInt",0xCC0020)
					return
				DllCall("gdi32\GdiFlush")
				now := A_TickCount
				mask := DllCall(step,"Ptr",tracker,"Ptr",bits,"Int",w,"Int",h,"UInt",now,"Cdecl Int")
				this.move(keys, &held, Max(0, mask))
				; Rust Tracker.last and Tracker.orbit distinguish disappearance from a timeout.
				orbit := NumGet(tracker, 20, "UInt")
				if mask < 0 && orbit {
					if ((now-NumGet(tracker, 16, "UInt")) & 0xFFFFFFFF) >= 550
						this.diamond(target, keys, &held)
					NumPut("UInt", 0, tracker, 20)
				}
				if now-started >= duration && (!orbit || mask < 0 || now-started >= duration+26000)
					break
				Sleep 30
			}
		} finally {
			this.move(keys, &held, 0)
			Send "{LButton up}"
			DllCall("gdi32\SelectObject","Ptr",mem,"Ptr",old)
			DllCall("gdi32\DeleteObject","Ptr",bmp)
			DllCall("gdi32\DeleteDC","Ptr",mem)
			DllCall("ReleaseDC","Ptr",0,"Ptr",dc)
		}
	}

	static diamond(target, keys, &held) {
		for mask in [5, 6, 10, 9] {
			if !WinActive(target)
				break
			this.move(keys, &held, mask)
			Walk(2)
		}
		this.move(keys, &held, 0)
	}

	static move(keys, &held, mask) {
		if held = mask
			return
		for i, key in keys {
			bit := 1 << (i-1)
			if (held ^ mask) & bit
				Send "{" key (mask & bit ? " down}" : " up}")
		}
		held := mask
	}
}
