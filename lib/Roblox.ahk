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

; Finds the y-offset of GUI elements in the current Roblox window
; Image is specific to BSS but can be altered for use in other games
; Optionally takes a known window handle to skip GetRobloxHWND call
; Returns: offset (integer), defaults to 0 on fail (ByRef param fail is then set to 1, else 0)
/**
 * @author prodbyichigo
 * @note kinda embarassed to put my namestake on this but yea.
 * @description looser y offset function that uses the existence of a 
 * rounded rect containing black text to find y offset 
 * @note im better than you sp
 */
GetYOffset(hwnd?, &fail?)
{
    static hR := 0, off := 0
    hwnd := IsSet(hwnd) ? hwnd : GetRobloxHWND(), fail := 1

    if (!hwnd || !WinExist("ahk_id " hwnd) || !GetRobloxClientPos(hwnd))
        return 0

    if hwnd = hR
        return (fail := 0, off)

    pBM := Gdip_BitmapFromScreen(windowX + windowWidth // 2 "|" windowY "|295|100")

    if pBM <= 0
        return 0
    
    ; not sure if this is faster but ill do some testing on pc after i commit.
    ; w := Gdip_GetImageWidth(pBM), h := Gdip_GetImageHeight(pBM)
    Gdip_GetimageDimensions(&w, &h)

     ; unexpectedly lock bits returns 0k (int 0) on success so if we can't lock bits we skip 
     ; https://learn.microsoft.com/en-us/windows/win32/api/gdiplusheaders/nf-gdiplusheaders-bitmap-lockbits

    if (w < 40 || h < 10 || Gdip_LockBits(pBM, 0, 0, w, h, &st, &sc, &bd, 1))
        return (Gdip_DisposeImage(pBM), 0)

    ; i know its messy but its extremely optimised.
    leftEdges := [], rightEdges := [], top := 0, yOff := 0
    loop h + 1
    {
        y := A_Index - 1, l := -1, r := -1, n := 0
        if y < h
            loop w
            {
                c := NumGet(sc + y*st + (A_Index-1)*4, "UInt")
                hi := Max((c>>16)&255, (c>>8)&255, c&255)
                lo := Min((c>>16)&255, (c>>8)&255, c&255)
                if (hi >= 192 && lo*5 >= hi*4)
                    l := l < 0 ? A_Index-1 : l, r := A_Index-1, n++
            }
        leftEdges.Push(l), rightEdges.Push(r)

        if (r-l+1 >= 40 && n*5 >= (r-l+1)*3)
        {
            top := top ? top : A_Index
            continue
        }
        if (top >= 2 && A_Index-1 < h && (rh := A_Index-top) >= 10)
        {
            m := (top + A_Index - 1) // 2, lm := leftEdges[m], rm := rightEdges[m]
            if (rm-lm+1 >= rh*2
                && leftEdges[top+1]-lm >= 2 && rm-rightEdges[top+1] >= 2
                && leftEdges[A_Index-2]-lm >= 2 && rm-rightEdges[A_Index-2] >= 2
                && Abs(leftEdges[m-rh//8]-lm) <= 2 && Abs(rightEdges[m-rh//8]-rm) <= 2
                && Abs(leftEdges[m+rh//8]-lm) <= 2 && Abs(rightEdges[m+rh//8]-rm) <= 2)
                loop rh - 2
                {
                    ry := top + A_Index
                    xl := Max(lm+2, leftEdges[ry]+2), xr := Min(rm-2, rightEdges[ry]-2)
                    dc := 0
                    loop Max(0, xr - xl + 1)
                    {
                        c := NumGet(sc + (ry-1)*st + (xl+A_Index-1)*4, "UInt")
                        if Max((c>>16)&255, (c>>8)&255, c&255) <= 128
                            dc++
                    }
                    if dc >= 3
                    {
                        yOff := ry - 15, off := yOff, hR := hwnd, fail := 0
                        break 2
                    }
                }
        }
        top := 0
    }

    Gdip_UnlockBits(pBM, &bd), Gdip_DisposeImage(pBM)

    return yOff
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
