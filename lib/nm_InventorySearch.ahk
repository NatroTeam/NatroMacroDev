/**
 * Searches for an item in the inventory
 * @param item The item to search for
 * @param unread Is true if the function returned false because it did not find the item. Is false if it returned false for other reasons
 * @returns {Integer | Array} The position of the found item relative to the screen
 */
nm_InventorySearch(item, &unread?) {
	static itemDragOffset := 20
	unread := false, offsetY := GetYOffset(, &fail)
	if fail || !InventoryQueries.Has(item)
		return false

	nm_OpenMenu("itemmenu")
	MouseMove(windowX + 50, windowY + offsetY + 300)
	loop 100 {
		Send("{WheelUp}")
		Sleep(25)
	}

	pBMGridCheck := Gdip_BitmapFromScreen(windowX "|" windowY + offsetY + 150 "|306|150")
	gridDisabled := Gdip_ImageSearch(pBMGridCheck, bitmaps["gridDisabled"], &gridCheckPos,,,,, 5) > 0
	gridEnabled := Gdip_ImageSearch(pBMGridCheck, bitmaps["gridEnabled"],,,,, 5) > 0
	Gdip_DisposeImage(pBMGridCheck)
	if gridDisabled && !gridEnabled {
		gridCheckPos := StrSplit(gridCheckPos, ",")
		MouseClick("Left", windowX + gridCheckPos[1], windowY + offsetY + 150 + gridCheckPos[2])
	}
	ClickInventoryButton(bitmaps["closeSearch"])
	if !ClickInventoryButton(bitmaps["searchIcon"])
		return false

	SendText(InventoryQueries[item])
	Sleep(250)
	start := A_TickCount, foundPosition := false
	while A_TickCount - start <= 2000 {
		if FindSearchBorder(offsetY, &posX, &posY) {
			foundPosition := [posX + windowX + itemDragOffset, posY + windowY + offsetY + 260 + itemDragOffset]
			break
		}
	}
	
	ClickInventoryButton(bitmaps["closeSearch"])
	Sleep(100)
	unread := foundPosition = false
	return foundPosition

	ClickInventoryButton(needleBitmap) {
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY + offsetY + 150 "|306|150")
		found := Gdip_ImageSearch(pBMScreen, needleBitmap, &pos,,,,, 10) > 0
		Gdip_DisposeImage(pBMScreen)
		if found {
			pos := StrSplit(pos, ",")
			MouseClick("Left", windowX + pos[1], windowY + offsetY + 150 + pos[2])
		}
		return found
	}

	FindSearchBorder(offsetY, &posX, &posY) {
		static ImageLockModeRead := 1, inventoryBackground := 0xffeaeeed

		bitmapY := windowY + offsetY + 260
		bitmapHeight := Min(windowHeight + offsetY + 260, windowHeight - 410)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" bitmapY "|306|" bitmapHeight)
		if Gdip_LockBits(pBMScreen, 0, 0, 306, bitmapHeight, &stride, &scan0, &data, ImageLockModeRead)
			return false

		found := false
		rowPtr := scan0
		loop bitmapHeight - 50 {
			y := A_Index - 1
			ptr := rowPtr
			loop 256 {
				x := A_Index - 1
				argb := NumGet(ptr, "uint")
				if argb = inventoryBackground
					continue
				hsv := ARGBToHSV(argb)
				if HSVInRange(hsv) {
					widthPtr := heightPtr := ptr
					foundHorizontalBorder := foundVerticalBorder := true
					loop 50 {
						argb := NumGet(widthPtr, "uint")
						hsv := ARGBToHSV(argb)
						if !HSVInRange(hsv) || argb = inventoryBackground {
							foundHorizontalBorder := false
							break
						}
						widthPtr += 4
					}
					loop 50 {
						argb := NumGet(heightPtr, "uint")
						hsv := ARGBToHSV(argb)
						if !HSVInRange(hsv) || argb = inventoryBackground {
							foundVerticalBorder := false
							break
						}
						heightPtr += stride
					}

					if foundHorizontalBorder && foundVerticalBorder {
						posX := x + 20, posY := y + 20
						found := true
						break 2
					}
				}
				ptr += 4
			}
			rowPtr += stride
		}

		Gdip_UnlockBits(pBMScreen, &data)
		Gdip_DisposeImage(pBMScreen)

		return found
	}
	
	HSVInRange(hsv) {
		return (
			(hsv.h >= 49) && (hsv.h <= 51) && 
			(hsv.s >= 48) && (hsv.s <= 100) && 
			(hsv.v >= 98)
		)
	}
}
