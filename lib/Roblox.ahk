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
    static hR := 0, off := 0, copiedDebugBitmap := false
    copyDetectedTextBitmap := true ; temporary: copy one annotated capture to the clipboard

    ; this is for tuning later down the line if ever needed.
    whiteMinBrightness := 192, whiteMinChannelPercent := 80, blackMaxBrightness := 128
    whiteBandMinWidth := 20, whiteBandMinFillPercent := 60, blackTextMinPixels := 3
    roundedMinHeight := 10, roundedMinWidthToHeight := 2
    roundedMinCornerInset := -150, roundedMaxSideDrift := 2, roundedSideSampleDivisor := 8
    roundedMinHeight := Max(3, roundedMinHeight), roundedSideSampleDivisor := Max(1, roundedSideSampleDivisor)
    hwnd := IsSet(hwnd) ? hwnd : GetRobloxHWND(), fail := 1

    if (!hwnd || !WinExist("ahk_id " hwnd) || !GetRobloxClientPos(hwnd))
        return 0

    if (hwnd = hR && (!copyDetectedTextBitmap || copiedDebugBitmap))
        return (fail := 0, off)

    captureX := windowX + (windowWidth - 295) // 2
    pBM := Gdip_BitmapFromScreen(captureX "|" windowY "|295|100")

    if pBM <= 0
        return 0
    
    w := Gdip_GetImageWidth(pBM), h := Gdip_GetImageHeight(pBM)

     ; unexpectedly lock bits returns 0k (int 0) on success so if we can't lock bits we skip 
     ; https://learn.microsoft.com/en-us/windows/win32/api/gdiplusheaders/nf-gdiplusheaders-bitmap-lockbits

    if (w < whiteBandMinWidth || h < roundedMinHeight || Gdip_LockBits(pBM, 0, 0, w, h, &st, &sc, &bd, 1))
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
                if (hi >= whiteMinBrightness && lo*100 >= hi*whiteMinChannelPercent)
                    l := l < 0 ? A_Index-1 : l, r := A_Index-1, n++
            }
        leftEdges.Push(l), rightEdges.Push(r)

        if (r-l+1 >= whiteBandMinWidth && n*100 >= (r-l+1)*whiteBandMinFillPercent)
        {
            top := top ? top : A_Index
            continue
        }
        if (top >= 1 && A_Index-1 < h && (rh := A_Index-top) >= roundedMinHeight)
        {
            m := (top + A_Index - 1) // 2, lm := leftEdges[m], rm := rightEdges[m]
            shapeWidth := rm-lm+1
            cornerInset := Min(leftEdges[top+1]-lm, rm-rightEdges[top+1])
            cornerInset := Min(cornerInset, leftEdges[A_Index-2]-lm, rm-rightEdges[A_Index-2])
            sampleOffset := Min(rh//2-1, Max(1, rh//roundedSideSampleDivisor))
            sideDrift := Max(Abs(leftEdges[m-sampleOffset]-lm), Abs(rightEdges[m-sampleOffset]-rm))
            sideDrift := Max(sideDrift, Abs(leftEdges[m+sampleOffset]-lm), Abs(rightEdges[m+sampleOffset]-rm))
            if (shapeWidth >= rh*roundedMinWidthToHeight
                && cornerInset >= roundedMinCornerInset
                && sideDrift <= roundedMaxSideDrift)
            {
                loop rh - 2
                {
                    ry := top + A_Index
                    xl := Max(lm+2, leftEdges[ry]+2), xr := Min(rm-2, rightEdges[ry]-2)
                    dc := 0
                    loop Max(0, xr - xl + 1)
                    {
                        c := NumGet(sc + (ry-1)*st + (xl+A_Index-1)*4, "UInt")
                        if Max((c>>16)&255, (c>>8)&255, c&255) <= blackMaxBrightness
                            dc++
                    }
                    if dc >= blackTextMinPixels
                    {
                        yOff := ry - 15, off := yOff, hR := hwnd, fail := 0
                        if (copyDetectedTextBitmap && !copiedDebugBitmap)
                        {
                            textLeft := w, textTop := h, textRight := -1, textBottom := -1
                            loop rh - 2
                            {
                                textRow := top + A_Index
                                textRowLeft := Max(lm+2, leftEdges[textRow]+2)
                                textRowRight := Min(rm-2, rightEdges[textRow]-2)
                                loop Max(0, textRowRight-textRowLeft+1)
                                {
                                    textX := textRowLeft + A_Index-1
                                    c := NumGet(sc + (textRow-1)*st + textX*4, "UInt")
                                    if Max((c>>16)&255, (c>>8)&255, c&255) <= blackMaxBrightness
                                    {
                                        textLeft := Min(textLeft, textX), textRight := Max(textRight, textX)
                                        textTop := Min(textTop, textRow-1), textBottom := Max(textBottom, textRow-1)
                                    }
                                }
                            }
                        }
                        break 2
                    }
                }
            }
        }
        top := 0
    }

    Gdip_UnlockBits(pBM, &bd)

    if (!fail && copyDetectedTextBitmap && !copiedDebugBitmap && textRight >= textLeft)
    {
        outlineX := Max(0, textLeft-2), outlineY := Max(0, textTop-2)
        outlineW := Min(w-1, textRight+2)-outlineX
        outlineH := Min(h-1, textBottom+2)-outlineY
        pGraphics := Gdip_GraphicsFromImage(pBM)
        pPen := Gdip_CreatePen(0xffff00ff, 2)
        Gdip_DrawRectangle(pGraphics, pPen, outlineX, outlineY, outlineW, outlineH)
        Gdip_DeletePen(pPen), Gdip_DeleteGraphics(pGraphics)
        Gdip_SetBitmapToClipboard(pBM)
        copiedDebugBitmap := true
    }
    Gdip_DisposeImage(pBM)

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
