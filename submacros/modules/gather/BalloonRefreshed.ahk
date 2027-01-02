/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_BalloonRefreshed(checkText := false) {
	global bitmaps, OCREngine
	; The template only says "Blessing!". Read the notification to identify the buff.
	w := Min(windowWidth, 460), h := Min(windowHeight, 400)
	if w <= 0 || h <= 0
		return false
	screen := Gdip_BitmapFromScreen((windowX + windowWidth - w) "|" (windowY + windowHeight - h) "|" w "|" h)
	if screen <= 0
		return false

	try {
		if Gdip_ImageSearch(screen, bitmaps["hiveballoon"], &pos, , , , , 40, , 3) = 1 {
			point := StrSplit(pos, ",")
			left := Max(0, point[1] - 220), top := Max(0, point[2] - 8)
			line := Gdip_CloneBitmapArea(screen, left, top, Min(w, point[1] + 65) - left, Min(32, h - top))
			if line > 0 {
				try {
					if InStr(OCREngine.ReadFromGpBitmap(line,, true), "balloon")
						return true
				} finally {
					Gdip_DisposeImage(line)
				}
			}
		}
		if checkText {
			text := OCREngine.ReadFromGpBitmap(screen,, true)
			return !!InStr(StrReplace(text, " "), "balloonblessing")
		}
		return false
	} catch {
		return false
	} finally {
		Gdip_DisposeImage(screen)
	}
}
