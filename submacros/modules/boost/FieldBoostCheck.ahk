/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_fieldBoostCheck(fieldName, variant:=0){

	GetRobloxClientPos(hwnd:=GetRobloxHWND())
	pBMScreen:=Gdip_BitmapFromScreen(windowX "|" windowY + GetYOffset(hwnd) + 36 "|" windowWidth "|" 38)
	loop Floor(windowWidth/38) ; flooring because you won't have half of an icon
	{
		ico:=(A_Index-1)*38
		if (Gdip_ImageSearch(pBMScreen, bitmaps["boost"][StrReplace(fieldName, " ") variant],,ico,,ico+38,,(variant=1 || variant=0) ? 35 : 50) = 1) ; testing tighter variation
		{ ; check with original 30 not 35
			p := Gdip_GetPixel(pBMScreen, ico, 37)
			if ((p & 0xFF0000 >= 0xa60000) && (p & 0xFF0000 <= 0xcf0000)) ; a6b2b8-blackBG|cfdbe1-whiteBG
			&& ((p & 0x00FF00 >= 0x00b200) && (p & 0x00FF00 <= 0x00db00))
			&& ((p & 0x0000FF >= 0x0000b8) && (p & 0x0000FF <= 0x0000e1))
				continue ; winds: keep searching, winds and booster may both have boosted the field
			else if ((p & 0xFF0000 >= 0xb80000) && (p & 0xFF0000 <= 0xe10000)) ; b8a43a-blackBG|e1cd63-whiteBG
				&& ((p & 0x00FF00 >= 0x00a400) && (p & 0x00FF00 <= 0x00cd00))
				&& ((p & 0x0000FF >= 0x00003a) && (p & 0x0000FF <= 0x000063))
				{
					stacks := 1
					if !variant {
						if !DigitDetection.dll
							DigitDetection.init(A_ScriptDir "\..\lib\digit_detection32.dll")
						stacks := DigitDetection.ReadMultiplier(pBMScreen, ico, 12, 38, 26)
					}
					Gdip_DisposeImage(pBMScreen)
					return stacks && stacks <= 5 ? stacks : 1
				}
		}
	}
	Gdip_DisposeImage(pBMScreen)
	return 0

}
