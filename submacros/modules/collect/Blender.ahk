/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_Blender(){
	global OCREngine, BlenderCheck, BlenderRot, LastBlenderRot, BlenderEnd, TimerInterval
	, BlenderIndex1, BlenderIndex2, BlenderIndex3
	, BlenderItem1, BlenderItem2, BlenderItem3
	, BlenderTime1, BlenderTime2, BlenderTime3
	, BlenderAmount1, BlenderAmount2, BlenderAmount3
	, BlenderCount1, BlenderCount2, BlenderCount3

	co_BlenderRotation()
	TimeForBlender := BlenderTime%LastBlenderRot% - TimerInterval ; due to BlenderTime being calcuted with TimerInterval integrated to fix that we simply subtract it before

	if (BlenderCheck && (nowUnix() - TimeForBlender) > TimerInterval) {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			z := A_Index ;Set variable for fail safe
			nm_Reset()
			nm_setStatus("Traveling", "Blender" ((A_Index > 1) ? " (Attempt 2)" : ""))
			nm_gotoCollect("Blender")

			searchRet := nm_imgSearch("e_button.png", 30, "high")
			If (searchRet[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				Sleep 500

				SearchX := windowX+windowWidth//2 - 275, SearchY := windowY+Floor(0.48*windowHeight) - 220, BlenderSS := Gdip_BitmapFromScreen(SearchX "|" SearchY "|550|400")

				if (Gdip_ImageSearch(BlenderSS, bitmaps["CancelCraft"], , , , , , 2, , 7) > 0) {
					MouseMove windowX+windowWidth//2 + 230, windowY+Floor(0.48*windowHeight) + 130 ; click cancel button
					Sleep 150
					Click
				}

				if (!BlenderEnd && Gdip_ImageSearch(BlenderSS, bitmaps["EndCraftR"], , , 300, 275, , 3, , 6) > 0)
				{
					nm_setStatus("Confirmed", "Blender is already in use")
					MouseMove windowX+windowwidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200
					Gdip_disposeimage(BlenderSS) ;Close GUI and dispose of bitmap
					Sleep 150
					Click
					break
				} else if (BlenderEnd && Gdip_ImageSearch(BlenderSS, bitmaps["EndCraftR"], , , 300, 275, , 3, , 6) > 0) {
					IniWrite 0, "settings\nm_config.ini", "Blender", "BlenderEnd"
					BlenderEnd := 0
					MouseMove windowX+windowWidth//2 - 120, windowY+Floor(0.48*windowHeight) + 120 ; close red craft button
					Sleep 150
					Click
				}

				if (Gdip_ImageSearch(BlenderSS, bitmaps["EndCraftG"], , , 300, 275, , 4, , 6) > 0) {
					MouseMove windowX+WindowWidth//2 - 120, windowY+Floor(0.48*windowHeight) + 120 ; close green craft button
					Sleep 150
					Click
				}
				gdip_disposeimage(BlenderSS)
				Sleep 800
				loop
				{
					BlenderSS := Gdip_BitmapFromScreen(SearchX+100 "|" SearchY+70 "|350|56")

					Blender := %("BlenderItem" BlenderRot)%, BlenderText := ""
					try BlenderText := OCREngine.ReadFromGpBitmap(BlenderSS).Text
					gdip_disposeimage(BlenderSS)

					if InStr(RegExReplace(BlenderText, "[^A-Za-z]"), RTrim(Blender, "s"))
					{
						Sleep 200
						BlenderSS := Gdip_BitmapFromScreen(SearchX "|" SearchY "|553|400")
						if (Gdip_ImageSearch(BlenderSS, bitmaps["NoItems"], , , , , , 2) > 0) {
							BlenderItem%BlenderRot% := "None", BlenderAmount%BlenderRot% := 0, BlenderIndex%BlenderRot% := 1, BlenderTime%BlenderRot% := 0

							IniWrite "None", "settings\nm_config.ini", "Blender", "BlenderItem" BlenderRot
							IniWrite 0, "settings\nm_config.ini", "Blender", "BlenderAmount" BlenderRot
							IniWrite 1, "settings\nm_config.ini", "Blender", "BlenderIndex" BlenderRot
							IniWrite 0, "settings\nm_config.ini", "Blender", "BlenderTime" BlenderRot

							MainGui["BlenderAdd" BlenderRot].Text := ((BlenderItem%BlenderRot% = "None" || BlenderItem%BlenderRot% = "") ? "Add" : "Clear")
							MainGui["BlenderData" BlenderRot].Text := "(" BlenderAmount%BlenderRot% ") [" ((BlenderIndex%BlenderRot% = "Infinite") ? "∞" : BlenderIndex%BlenderRot%) "]"

							MainGui["BlenderItem" BlenderRot "Picture"].Value := ""
							gdip_disposeimage(BlenderSS)
							co_BlenderRotation()
							if !(BlenderCheck)
								break 2
							break
						}
						gdip_disposeimage(BlenderSS)
						MouseMove windowX+windowWidth//2, windowY+Floor(0.48*windowHeight) + 130 ;Open item menu
						Sleep 150
						click
						Sleep 150
						MouseMove windowX+windowWidth//2 - 60, windowY+Floor(0.48*windowHeight) + 140 ;Add more of x item
						Sleep 150
						While (A_Index < BlenderAmount%BlenderRot%) {
							Click
							Sleep 30
						}
						Sleep 200
						IniWrite 0, "settings\nm_config.ini", "Blender", "BlenderCount" LastBlenderRot ; reset GUI counter

						nm_setStatus("Collected", "Blender")

						BlenderTime%BlenderRot% := BlenderAmount%BlenderRot% * 300 ;calculate first time variable
						BlenderTimeTemp := BlenderTime%BlenderRot% ;set up a temporary varible to hold time
						TempBlenderRot := BlenderRot ; save a temporary rotation holder

						BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add nowunix for time after temporoary varible has been created
						IniWrite BlenderTime%TempBlenderRot%, "settings\nm_config.ini", "Blender", "BlenderTime" TempBlenderRot ; save timer to config

						loop {
							TempBlenderRot := Mod(TempBlenderRot, 3) + 1
							if (TempBlenderRot = BlenderRot) ;makes sure it doesnt do the already calculated time again
								break

							if ((BlenderIndex%TempBlenderRot% = "Infinite" || BlenderIndex%TempBlenderRot% > 0) && (BlenderItem%TempBlenderRot% != "None" && BlenderItem%TempBlenderRot% != "")) { ;start time calculation process
								BlenderTime%TempBlenderRot% := (BlenderAmount%TempBlenderRot% * 300) + BlenderTimeTemp ;add previous time to this one after to show time until its done
								BlenderTimeTemp := BlenderTime%TempBlenderRot% ;create a new temp for next
								BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add now unix to it for the counter
								IniWrite BlenderTime%TempBlenderRot%, "settings\nm_config.ini", "Blender", "BlenderTime" TempBlenderRot ;save the value to the config for GUI use and Remote control
							}
						}
						TimerInterval := BlenderAmount%BlenderRot% * 300 ;set up time
						IniWrite BlenderRot, "settings\nm_config.ini", "Blender", "LastBlenderRot" ; define this for GUI and to reset counter as used above

						if (BlenderIndex%BlenderRot% != "Infinite") {
							BlenderIndex%BlenderRot%-- ;subtract from blenderindex for looping only if its a number
							MainGui["BlenderData" BlenderRot].Text := "(" BlenderAmount%BlenderRot% ") [" ((BlenderIndex%BlenderRot% = "Infinite") ? "∞" : BlenderIndex%BlenderRot%) "]"
							IniWrite BlenderIndex%BlenderRot%, "settings\nm_config.ini", "Blender", "BlenderIndex" BlenderRot
						}
						BlenderRot := Mod(BlenderRot, 3) + 1
						co_BlenderRotation()
						Sleep 100
						MouseMove windowX+windowWidth//2 + 70, windowY+Floor(0.48*windowHeight) + 130 ;Click Confirm
						Sleep 150
						Click
						Sleep 100
						MouseMove windowX+windowWidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200 ;Close GUI
						Sleep 150
						Click
						break 2
					} else {
						Sleep 50
						MouseMove windowX+windowWidth//2 + 230, windowY+Floor(0.48*windowHeight) + 110 ;not found go next item
						Sleep 150
						Click
						Sleep 100
						if (A_Index = 60) {
							MouseMove windowX+windowWidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200 ;Close GUI
							Sleep 150
							Click
							if (z = 2) {
								nm_setStatus("Failed", "Blender")

								BlenderTime%BlenderRot% := BlenderAmount%BlenderRot% * 300 ;calculate first time variable
								BlenderTimeTemp := BlenderTime%BlenderRot% ;set up a temporary varible to hold time
								TempBlenderRot := BlenderRot ; save a temporary rotation holder

								BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add nowunix for time after temporoary varible has been created
								IniWrite BlenderTime%TempBlenderRot%, "settings\nm_config.ini", "Blender", "BlenderTime" TempBlenderRot ; save timer to config

								loop {
									TempBlenderRot := Mod(TempBlenderRot, 3) + 1
									if (TempBlenderRot = BlenderRot) ;makes sure it doesnt do the already calculated time again
										break

									if ((BlenderIndex%TempBlenderRot% = "Infinite" || BlenderIndex%TempBlenderRot% > 0) && (BlenderItem%TempBlenderRot% != "None" && BlenderItem%TempBlenderRot% != "")) { ;start time calculation process
										BlenderTime%TempBlenderRot% := (BlenderAmount%TempBlenderRot% * 300) + BlenderTimeTemp ;add previous time to this one after to show time until its done
										BlenderTimeTemp := BlenderTime%TempBlenderRot% ;create a new temp for next
										BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add now unix to it for the counter
										IniWrite BlenderTime%TempBlenderRot%, "settings\nm_config.ini", "Blender", "BlenderTime" TempBlenderRot ;save the value to the config for GUI use and Remote control
									}
								}
							}
							break
						}
					}
				}
			}
		}
		IniWrite TimerInterval, "settings\nm_config.ini", "Blender", "TimerInterval"
		IniWrite BlenderRot, "settings\nm_config.ini", "Blender", "BlenderRot"
		IniWrite BlenderIndex%BlenderRot%, "settings\nm_config.ini", "Blender", "BlenderIndex" BlenderRot
	}
}

co_BlenderRotation() {
	global BlenderRot, BlenderItem1, BlenderItem2, BlenderItem3, BlenderIndex1, BlenderIndex2, BlenderIndex3, BlenderCheck
	loop {
		if ((BlenderIndex%BlenderRot% = "Infinite" || BlenderIndex%BlenderRot% > 0) && (BlenderItem%BlenderRot% != "None" && BlenderItem%BlenderRot% != "")) {
			BlenderCheck := 1
			IniWrite BlenderCheck, "settings\nm_config.ini", "Blender", "BlenderCheck"
			break
		} else {
			BlenderRot := Mod(BlenderRot, 3) + 1
			if (A_Index = 4) {
				if (BlenderCheck) {
					BlenderCheck := 0
					IniWrite BlenderCheck, "settings\nm_config.ini", "Blender", "BlenderCheck"
					nm_setStatus("Confirmed", "No more items to rotate through. Turning blender off")
				}
				break
			}
		}
	}
}
