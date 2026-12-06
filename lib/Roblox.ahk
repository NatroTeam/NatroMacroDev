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
 */
GetYOffset(hwnd?, &fail?)
{
    static hR := 0, off := 0
    hwnd := IsSet(hwnd) ? hwnd : GetRobloxHWND(), fail := 1

    if (!hwnd || !WinExist("ahk_id " hwnd) || !GetRobloxClientPos(hwnd))
        return 0

    if hwnd = hR
        return (fail := 0, off)

    pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2 "|" windowY "|295|100")
    if pBM <= 0
        return 0

    w := Gdip_GetImageWidth(pBM), h := Gdip_GetImageHeight(pBM)

     ; unexpectedly lock bits returns 0k (int 0) on success so if we can't lock bits we skip
     ; https://learn.microsoft.com/en-us/windows/win32/api/gdiplusheaders/nf-gdiplusheaders-bitmap-lockbits

    if (w < 20 || h < 2 || Gdip_LockBits(pBM, 0, 0, w, h, &st, &sc, &bd, 1))
        return (Gdip_DisposeImage(pBM), 0)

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
                if (hi >= 192 && lo*100 >= hi*80)
                    l := l < 0 ? A_Index-1 : l, r := A_Index-1, n++
            }
        leftEdges.Push(l), rightEdges.Push(r)

        if (r-l+1 >= 20 && n*100 >= (r-l+1)*60)
        {
            top := top ? top : A_Index
            continue
        }
        if (top >= 1 && A_Index-1 < h && (rh := A_Index-top) >= 2 && rh <= 10)
        {
            m := (top + A_Index - 1) // 2, lm := leftEdges[m], rm := rightEdges[m]
            shapeWidth := rm-lm+1
            cornerInset := Min(leftEdges[top+1]-lm, rm-rightEdges[top+1])
            cornerInset := Min(cornerInset, leftEdges[A_Index-2]-lm, rm-rightEdges[A_Index-2])
            sampleOffset := Min(Max(0, rh//2-2), Max(1, rh//8))
            sideDrift := Max(Abs(leftEdges[m-sampleOffset]-lm), Abs(rightEdges[m-sampleOffset]-rm))
            sideDrift := Max(sideDrift, Abs(leftEdges[m+sampleOffset]-lm), Abs(rightEdges[m+sampleOffset]-rm))
            if (shapeWidth >= rh*2 && cornerInset >= -150 && sideDrift <= 2)
            {
                xl := Max(lm+2, 3), xr := Min(rm-2, w-4)
                scanWidth := Max(0, xr-xl+1)
                loop Min(100, h-top)
                {
                    ry := top + A_Index
                    dc := 0, whiteCount := 0
                    loop scanWidth
                    {
                        textX := xl + A_Index-1
                        c := NumGet(sc + (ry-1)*st + textX*4, "UInt")
                        hi := Max((c>>16)&255, (c>>8)&255, c&255)
                        lo := Min((c>>16)&255, (c>>8)&255, c&255)
                        if (hi >= 192 && lo*100 >= hi*80)
                            whiteCount++
                        if hi > 128
                            continue
                        leftColor := NumGet(sc + (ry-1)*st + (textX-3)*4, "UInt")
                        leftHi := Max((leftColor>>16)&255, (leftColor>>8)&255, leftColor&255)
                        leftLo := Min((leftColor>>16)&255, (leftColor>>8)&255, leftColor&255)
                        if (leftHi < 192 || leftLo*100 < leftHi*80)
                            continue
                        rightColor := NumGet(sc + (ry-1)*st + (textX+3)*4, "UInt")
                        rightHi := Max((rightColor>>16)&255, (rightColor>>8)&255, rightColor&255)
                        rightLo := Min((rightColor>>16)&255, (rightColor>>8)&255, rightColor&255)
                        if (rightHi >= 192 && rightLo*100 >= rightHi*80)
                            dc++
                    }
                    if (ry > top+rh+4 && whiteCount*100 >= scanWidth*90)
                        break ; bottom white border
                    if dc >= 3
                    {
                        yOff := ry - 15, off := yOff, hR := hwnd, fail := 0
                        break
                    }
                }
                if !fail
                    break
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
