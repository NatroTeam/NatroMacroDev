/***********************************************************
* @description: Functions for automating the Roblox window
* @author SP
***********************************************************/

; Updates global variables windowX, windowY, windowWidth, windowHeight
; Optionally takes a known window handle to skip GetRobloxHWND call
; Returns: 1 = successful; 0 = TargetError
GetRobloxClientPos(hwnd?)
{
    global windowX, windowY, windowWidth, windowHeight
    if !IsSet(hwnd)
        hwnd := GetRobloxHWND()

    try
        WinGetClientPos &windowX, &windowY, &windowWidth, &windowHeight, "ahk_id " hwnd
    catch TargetError
        return windowX := windowY := windowWidth := windowHeight := 0
    else
        return 1
}

; Returns: hWnd = successful; 0 = window not found
GetRobloxHWND()
{
	if (hwnd := WinExist("Roblox ahk_exe RobloxPlayerBeta.exe"))
		return hwnd
	else if (WinExist("Roblox ahk_exe ApplicationFrameHost.exe"))
    {
        try
            hwnd := ControlGetHwnd("ApplicationFrameInputSinkWindow1")
        catch TargetError
		    hwnd := 0
        return hwnd
    }
	else
		return 0
}


/**
 * @author prodbyichigo
 */
GetYOffset(hwnd?, &fail?) {
    global windowX, windowY, windowWidth, windowHeight
    static cached_hwnd := 0, cached_width := 0, cached_height := 0, cached_offset := 0, checked_at := 0
    static width := 295, height := 100, contrast := 42

    fail := 1
    hwnd := hwnd ?? GetRobloxHWND()
    if !hwnd || !WinExist("ahk_id " hwnd) || !GetRobloxClientPos(hwnd)
        return 0

    if hwnd = cached_hwnd && windowWidth = cached_width && windowHeight = cached_height && A_TickCount - checked_at < 1000
        return (fail := 0, cached_offset)

    cached_hwnd := 0
    try WinActivate "ahk_id " hwnd

    Loop 20 {
        if A_Index > 1
            Sleep 50

        if !GetRobloxClientPos(hwnd) || windowWidth < width * 2 || windowHeight < height
            return 0

        pBM := Gdip_BitmapFromScreen((windowX + windowWidth // 2) "|" windowY "|" width "|" height)
        if pBM <= 0
            continue
        if Gdip_LockBits(pBM, 0, 0, width, height, &stride, &scan, &data, 1) {
            Gdip_DisposeImage(pBM)
            continue
        }

        Loop height - 2 {
            y := A_Index, row := scan + y * stride, run := 0
            Loop (width + 3) // 4 + 1 {
                x := (A_Index - 1) * 4, p := row + x * 4
                if x < width && (above := NumGet(p - stride, "UChar")) >= 150
                    && above - NumGet(p, "UChar") >= contrast {
                    run++
                    continue
                }
                if !run
                    continue

                left := x - run * 4, run := 0
                while left > 0 && NumGet(row - stride + (left - 1) * 4, "UChar") - NumGet(row + (left - 1) * 4, "UChar") >= contrast
                    left--

                span := x - 4 - left, edge := row + left * 4
                if !left || span < 4 || NumGet(edge - 4, "UChar") - NumGet(edge, "UChar") < contrast
                    continue

                Loop Min(height - y - 1, span // 2) {
                    depth := A_Index, bottom := edge + (depth - 1) * stride
                    base := NumGet(bottom, "UChar")
                    if NumGet(bottom - 4, "UChar") - base < contrast || NumGet(bottom + stride, "UChar") - base < contrast
                        continue

                    hits := 0
                    Loop 5 {
                        p := bottom + ((A_Index - 1) * span // 4) * 4
                        below := NumGet(p + stride, "UChar")
                        hits += below >= 150 && below - NumGet(p, "UChar") >= contrast
                    }
                    if hits < 4
                        continue

                    offset := y - 1
                    while offset > 0 && (y - offset) * 2 <= depth {
                        hits := rises := 0
                        Loop 5 {
                            p := scan + offset * stride + (left + (A_Index - 1) * span // 4) * 4
                            pixel := NumGet(p, "UInt"), above := NumGet(p - stride, "UInt")
                            red := ((pixel >> 16) & 255) - ((above >> 16) & 255)
                            green := ((pixel >> 8) & 255) - ((above >> 8) & 255)
                            blue := (pixel & 255) - (above & 255)
                            hits += Abs(blue) >= contrast
                            rises += Max(red, green, blue) >= contrast
                        }
                        if hits >= 3 || rises >= 2
                            break
                        offset--
                    }
                    if (y - offset) * 2 > depth
                        continue

                    fail := 0
                    break 3
                }
            }
        }

        Gdip_UnlockBits(pBM, &data)
        Gdip_DisposeImage(pBM)

        if !fail {
            cached_width := windowWidth, cached_height := windowHeight
            cached_offset := offset, cached_hwnd := hwnd, checked_at := A_TickCount
            return offset
        }
    }
    return 0
}
; Returns: 1 = successful; 0 = TargetError
ActivateRoblox()
{
	try
		WinActivate "Roblox"
	catch
		return 0
	else
		return 1
}
