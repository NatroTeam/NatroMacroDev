/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_shrine(){
	global GatherFieldBoostedStart, LastGlitter, LastShrine, ShrineCheck, ShrineItem1, ShrineItem2, ShrineAmount1, ShrineAmount2, ShrineIndex1, ShrineIndex2, ShrineRot

	nm_ShrineRotation() ; make sure ShrineRot hasnt changed
	if (ShrineCheck && (nowUnix()-LastShrine)>3600) { ;1 hour
		loop 2 {
			z := A_Index
			nm_Reset()
			nm_setStatus("Traveling", "Wind Shrine" ((A_Index > 1) ? " (Attempt 2)" : ""))

			nm_gotoCollect("WindShrine")

			searchRet := nm_imgSearch("e_button.png",30,"high")
			If (searchRet[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				Sleep (2000+KeyDelay)

				GetRobloxClientPos(hwnd := GetRobloxHWND())
				MouseMove windowX+windowWidth//2, windowY+Floor(0.74*windowHeight) - 5 ;dialog
				sleep 150
				Click
				sleep 300
				Loop {
					sleep 150
					pBMScreen := Gdip_BitmapFromScreen(WindowX+Floor(0.515*windowWidth)-250 "|" windowY+Floor(0.535*windowHeight)-100 "|500|300")
					Donation := %("ShrineItem" ShrineRot)%

					if (Gdip_ImageSearch(pBMScreen, Shrine[Donation], , , , , , 2, , 4) > 0) {
						sleep 200
						MouseMove windowX+Floor(0.515*windowWidth)+157, windowY+Floor(0.535*windowHeight)+40 ; add more of x item
						sleep 150
						While (A_index < ShrineAmount%ShrineRot%) {
							Click
							sleep 35
						}
						sleep 300
						MouseMove windowX+Floor(0.515*windowWidth)-72, windowY+Floor(0.535*windowHeight)+116 ; donate button
						Gdip_DisposeImage(pBMScreen)
						sleep 150
						Click
						sleep 2000
						GetRobloxClientPos(hwnd)
						Loop 500 {
							pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-50 "|" windowY+2*windowHeight//3 "|100|" windowHeight//3)
							if (Gdip_ImageSearch(pBMScreen, bitmaps["dialog"], &pos, , , , , 10, , 3) != 1) {
								Gdip_DisposeImage(pBMScreen)
								break
							}
							Gdip_DisposeImage(pBMScreen)
							MouseMove windowX+windowWidth//2, windowY+2*windowHeight//3+SubStr(pos, InStr(pos, ",")+1)-15
							Click
							sleep 150
						}
						sleep 500
						gatherloot :=
						(
							nm_Walk(7, RightKey, FwdKey) "
							" nm_Walk(10, FwdKey) "
							" nm_Walk(10, FwdKey, RightKey) "
							" nm_Walk(7, BackKey) "
							" nm_Walk(2, RightKey) "
							" nm_Walk(3.75, BackKey) "
							" nm_Walk(3, LeftKey) "
							loop 4 {
							" nm_Walk(5, LeftKey) "
							" nm_Walk(1.5, BackKey) "
							" nm_Walk(5, RightKey) "
							" nm_Walk(1.5, BackKey) "
							}
							loop 2 {
							" nm_Walk(15, LeftKey) "
							" nm_Walk(1, FwdKey) "
							" nm_Walk(15, RightKey) "
							" nm_Walk(1, FwdKey) "
							}
							" nm_Walk(15, LeftKey) "
							loop 4 {
							" nm_Walk(1.5, FwdKey) "
							" nm_Walk(5, RightKey) "
							" nm_Walk(1.5, FwdKey) "
							" nm_Walk(5, LeftKey) "
							}"
						)
						nm_createWalk(gatherloot)
						KeyWait "F14", "D T5 L"
						KeyWait "F14", "T60 L"
						nm_endWalk()
						nm_SetStatus("Collected", "Wind Shrine")

						if (ShrineIndex%ShrineRot% != "Infinite")  {
							ShrineIndex%shrineRot%-- ;subtract from shrineindex for looping only if its a number
							MainGui["ShrineData" ShrineRot].Text := "(" ShrineAmount%ShrineRot% ") [" ((ShrineIndex%ShrineRot% = "Infinite") ? "∞" : ShrineIndex%ShrineRot%) "]"
							IniWrite ShrineIndex%ShrineRot%, "settings\nm_config.ini", "Shrine", "ShrineIndex" ShrineRot
						}
						ShrineRot := Mod(ShrineRot, 2) + 1 ; determine Shrinerot
						nm_ShrineRotation()

						break 2
					} else {
						MouseMove windowX+Floor(0.515*windowWidth)+157, WindowY+Floor(0.535*windowHeight)-45
						sleep 150
						click
						Gdip_DisposeImage(pBMScreen)
						if (A_Index = 60) {
							if (z = 2)
								nm_setStatus("Failed", "Wind shrine")
							break
						}
						sleep 100
					}
				}
			}
		}
		LastShrine := nowUnix()
		IniWrite LastShrine, "settings\nm_config.ini", "Shrine", "LastShrine"
		IniWrite ShrineRot, "settings\nm_config.ini", "Shrine", "ShrineRot"
	}
}
