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
 * @note kinda embarassed to put my namestake on this but yea.
 * @description looser y offset function that uses the existence of a 
 * rounded rect containing black text to find y offset 
 * Finds the y-offset of GUI elements in the current Roblox window
 * Image is specific to BSS but can be altered for use in other games
 * Optionally takes a known window handle to skip GetRobloxHWND call
 * Returns: offset (integer), defaults to 0 on fail (ByRef param fail is then set to 1, else 0)
 */

GetYOffset(hwnd?, &fail?)
{
    static hR := 0, cached_offset := 0
    hwnd := IsSet(hwnd) ? hwnd : GetRobloxHWND(), fail := 1

    if (!hwnd || !WinExist("ahk_id " hwnd) || !GetRobloxClientPos(hwnd))
        return 0

    if hwnd = hR
        return (fail := 0, cached_offset)

    try WinActivate "ahk_id " hwnd

    loop 20
    {
        if A_Index > 1 ; simple retry logic here. sleep 50ms for vignettes to disappear.
            Sleep 50

        if !GetRobloxClientPos(hwnd)
            return 0

        pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2 "|" windowY "|295|100")

        if pBM <= 0
            continue

        ; Gdip_GetImageDimensions(pBitmap, &image_width, &image_height)
        image_width := Gdip_GetImageWidth(pBM), image_height := Gdip_GetImageHeight(pBM)

         ; unexpectedly lock bits returns 0k (int 0) on success so if we can't lock bits we skip
         ; https://learn.microsoft.com/en-us/windows/win32/api/gdiplusheaders/nf-gdiplusheaders-bitmap-lockbits

        if (image_width < 20 || image_height < 2 || Gdip_LockBits(pBM, 0, 0, image_width, image_height, &stride, &scan_ptr, &bitmap_data, 1))
        {
            Gdip_DisposeImage(pBM)
            continue
        }

        left_edges := [], right_edges := [], top := y_off := 0
        loop image_height + 1
        {
            row_y := A_Index - 1, left_edge := -1, right_edge := -1, matching_pixels := 0
            if row_y < image_height
                loop image_width
                {
                    color := NumGet(scan_ptr + row_y*stride + (A_Index-1)*4, "UInt")
                    max_channel := Max((color>>16)&255, (color>>8)&255, color&255)
                    min_channel := Min((color>>16)&255, (color>>8)&255, color&255)
                    if (max_channel >= 165 && min_channel*100 >= max_channel*65)
                        left_edge := left_edge < 0 ? A_Index-1 : left_edge, right_edge := A_Index-1, matching_pixels++
                }
            left_edges.Push(left_edge), right_edges.Push(right_edge)

            if (right_edge-left_edge+1 >= 20 && matching_pixels*100 >= (right_edge-left_edge+1)*60)
            {
                top := top ? top : A_Index
                continue
            }
            if (top >= 1 && A_Index-1 < image_height && (shape_height := A_Index-top) >= 2 && shape_height <= 10)
            {
                middle_row := (top + A_Index - 1) // 2, middle_left := left_edges[middle_row], middle_right := right_edges[middle_row]
                shape_width := middle_right-middle_left+1
                corner_inset := Min(left_edges[top+1]-middle_left, middle_right-right_edges[top+1])
                corner_inset := Min(corner_inset, left_edges[A_Index-2]-middle_left, middle_right-right_edges[A_Index-2])
                sample_offset := Min(Max(0, shape_height//2-2), Max(1, shape_height//8))
                side_drift := Max(Abs(left_edges[middle_row-sample_offset]-middle_left), Abs(right_edges[middle_row-sample_offset]-middle_right))
                side_drift := Max(side_drift, Abs(left_edges[middle_row+sample_offset]-middle_left), Abs(right_edges[middle_row+sample_offset]-middle_right))
                if (shape_width >= shape_height*2 && corner_inset >= -150 && side_drift <= 2)
                {
                    scan_left := Max(middle_left+2, 3), scan_right := Min(middle_right-2, image_width-4)
                    scan_width := Max(0, scan_right-scan_left+1)
                    loop Min(100, image_height-top)
                    {
                        text_row := top + A_Index
                        dark_count := 0, white_count := 0
                        loop scan_width
                        {
                            text_x := scan_left + A_Index-1
                            color := NumGet(scan_ptr + (text_row-1)*stride + text_x*4, "UInt")
                            max_channel := Max((color>>16)&255, (color>>8)&255, color&255)
                            min_channel := Min((color>>16)&255, (color>>8)&255, color&255)
                            if (max_channel >= 165 && min_channel*100 >= max_channel*65)
                                white_count++
                            if max_channel > 128
                                continue
                            left_color := NumGet(scan_ptr + (text_row-1)*stride + (text_x-3)*4, "UInt")
                            left_max_channel := Max((left_color>>16)&255, (left_color>>8)&255, left_color&255)
                            left_min_channel := Min((left_color>>16)&255, (left_color>>8)&255, left_color&255)
                            if (left_max_channel < 165 || left_min_channel*100 < left_max_channel*65)
                                continue
                            right_color := NumGet(scan_ptr + (text_row-1)*stride + (text_x+3)*4, "UInt")
                            right_max_channel := Max((right_color>>16)&255, (right_color>>8)&255, right_color&255)
                            right_min_channel := Min((right_color>>16)&255, (right_color>>8)&255, right_color&255)
                            if (right_max_channel >= 165 && right_min_channel*100 >= right_max_channel*65)
                                dark_count++
                        }
                        if (text_row > top+shape_height+4 && white_count*100 >= scan_width*90)
                            break ; bottom white border
                        if dark_count >= 3
                        {
                            y_off := text_row - 15, cached_offset := y_off, hR := hwnd, fail := 0
                            break
                        }
                    }
                    if !fail
                        break
                }
            }
            top := 0
        }

        Gdip_UnlockBits(pBM, &bitmap_data), Gdip_DisposeImage(pBM)
        
        if !fail
            return y_off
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
