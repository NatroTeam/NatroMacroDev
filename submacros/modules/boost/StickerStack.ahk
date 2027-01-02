/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_StickerStack(){
	global StickerStackCheck, LastStickerStack, StickerStackItem, StickerStackMode, StickerStackTimer, StickerStackHive, StickerStackCub, StickerStackVoucher, SC_E, bitmaps
	static bitmapWidth := 275, bitmapHeight := 45, HighQuality := 2

	if (StickerStackCheck && (nowUnix()-LastStickerStack)>StickerStackTimer) {
		loop 6 { ; 4-8 Attempts necessary due to inherent volatility of sticker stack timer on laggy servers
			nm_Reset()
			nm_setStatus("Traveling", "Sticker Stack (Attempt " . A_Index . ")")

			nm_gotoCollect("stickerstack")
			GetRobloxClientPos()

			searchRet := nm_imgSearch("e_button.png",30,"high")
			If (searchRet[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				sleep 500 ;//todo: wait for GUI with timeout instead of fixed time

				; detect stack boost time
				bitmapX := windowX + (windowWidth // 2) - bitmapWidth
				bitmapY := windowY + ((4 * windowHeight) // 10)
				pBMScreen := Gdip_BitmapFromScreen(bitmapX "|" bitmapY "|" (bitmapWidth * 2) "|220")
				pBMTimer := Gdip_CloneBitmapArea(pBMScreen, bitmapWidth, 0, bitmapWidth, bitmapHeight)
				pBMNew := Gdip_ResizeBitmap(pBMTimer, bitmapWidth * 3, bitmapHeight * 3, HighQuality)
				try result := OCREngine.ReadFromGpBitmap(pBMNew,, true)
				catch {
					nm_setStatus("Error", "Unable to detect Stack Boost time!")
				} else {
					result := RegExReplace(StrReplace(result, " "), "[oOøØ]", "0") ; ocr reads the slashed zeros as "ø"
					if RegExMatch(result, "\((?:\d+:)?[0-5]?\d:[0-5]\d\)", &match) {
						hms := StrSplit(StrReplace(StrReplace(SubStr(result, match.Pos, match.Len), "("), ")"), ":")
						time := 0
						for numbers in hms
							time += numbers * (60 ** (hms.Length - A_Index))
						nm_setStatus("Detected", "Stack Boost Time: " hmsFromSeconds(time))
						if StickerStackMode = 0 && time >= 900 && time <= 86400
							StickerStackTimer := time
					} else {
						nm_setStatus("Error", "Unable to detect Stack Boost time!")
					}
				} finally {
					Gdip_DisposeImage(pBMTimer)
					Gdip_DisposeImage(pBMNew)
				}

				; check if sticker is available to donate
				if (InStr(StickerStackItem, "Sticker") && (((Gdip_ImageSearch(pBMScreen, bitmaps["stickernormal"], &pos, , , 275, , 25) = 1) && (stack := "Sticker"))
					|| ((Gdip_ImageSearch(pBMScreen, bitmaps["stickernormalalt"], &pos, , , 275, , 25) = 1) && (stack := "Sticker"))
					|| ((StickerStackHive = 1) && (Gdip_ImageSearch(pBMScreen, bitmaps["stickerhive"], &pos, , , 275, , 25) = 1) && (stack := "Hive Skin"))
					|| ((StickerStackCub = 1) && (Gdip_ImageSearch(pBMScreen, bitmaps["stickercub"], &pos, , , 275, , 25) = 1) && (stack := "Cub Skin"))
					|| ((StickerStackVoucher = 1) && (Gdip_ImageSearch(pBMScreen, bitmaps["stickervoucher"], &pos, , , 275, , 25) = 1) && (stack := "Voucher")))) {
					nm_setStatus("Stacking", stack)
					MouseMove windowX+windowWidth//2-275+SubStr(pos, 1, InStr(pos, ",")-1)+26, windowY+4*windowHeight//10+SubStr(pos, InStr(pos, ",")+1)-10 ; select sticker
					if (StickerStackMode = 0)
						StickerStackTimer += 10
				} else if InStr(StickerStackItem, "Tickets") {
					nm_setStatus("Stacking", stack := "Tickets")
					MouseMove windowX+windowWidth//2+105, windowY+4*windowHeight//10-78 ; select tickets
				} else { ; StickerStackItem = "Sticker", and nosticker was found or error
					Gdip_DisposeImage(pBMScreen)
					nm_setStatus("Error", "No Stickers left to stack!`nSticker Stack has been disabled.")
					StickerStackCheck := 0
					Sleep 500
					sendinput "{" SC_E " down}"
					Sleep 100
					sendinput "{" SC_E " up}"
					break
				}
				Sleep 100
				Click
				Gdip_DisposeImage(pBMScreen)

				i := 0
				loop 16 {
					sleep 250
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
					if nm_textPrompt(pBMScreen, "Yes", &outX, &outY) {
						MouseMove windowX+windowWidth//2-250+outX, windowY+windowHeight//2-52+outY
						sleep 150
						Click
						sleep 100
						pBMNewScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
						foundYes := nm_textPrompt(pBMNewScreen, "Yes") = true
						Gdip_DisposeImage(pBMNewScreen)
						if foundYes {
							; hardcoded coordinates in case it somehow misses the "Yes" button
							MouseMove(windowX + windowWidth // 2 - 50, windowY + windowHeight // 2 + 45)
							sleep 150
							Click
							sleep 100
						}

						; voucher separate for aesthetic
						if ((++i >= 4) && !InStr(stack, "Skin") && !(stack="Voucher")) { ; Yes/No prompt appeared too many times, assume this is not a regular sticker
							Gdip_DisposeImage(pBMScreen)
							nm_setStatus("Error", "Yes/No appeared too many times!")
							Sleep 500
							sendinput "{" SC_E " down}"
							Sleep 100
							sendinput "{" SC_E " up}"
							break 2
						}
					} else if (i > 0) {
						Gdip_DisposeImage(pBMScreen)
						break
					} else if (A_Index = 16) {
						Gdip_DisposeImage(pBMScreen)
						nm_setStatus("Error", "No Tickets left to use!`nSticker Stack has been disabled.")
						StickerStackCheck := 0
						Sleep 500
						sendinput "{" SC_E " down}"
						Sleep 100
						sendinput "{" SC_E " up}"
						break 2
					}
					Gdip_DisposeImage(pBMScreen)
				}
				Sleep 2000
				nm_SetStatus("Collected", "Sticker Stack")
				break
			}
		}
		if (StickerStackCheck = 1) {
			LastStickerStack:=nowUnix()
			IniWrite LastStickerStack, "settings\nm_config.ini", "Boost", "LastStickerStack"
			if (StickerStackMode = 0) {
				MainGui["StickerStackTimer"].Value := StickerStackTimer
				IniWrite StickerStackTimer, "settings\nm_config.ini", "Boost", "StickerStackTimer"
			}
		}
	}
}
