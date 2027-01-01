/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_Ant() { ;collect Ant Pass then do Challenge
	global AntPassCheck, AntPassBuyCheck, AntPassAction, QuestAnt, LastAntPass
	static AntPassNum := 2
	started := false

	passReady := nowUnix()-LastAntPass > 7200
	regular := AntPassCheck && (AntPassNum < 10 || AntPassAction = "challenge") && passReady
	if regular || (QuestAnt && (AntPassNum > 0 || AntPassBuyCheck || passReady)) {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			nm_Reset(1, (QuestAnt || (AntPassAction = "challenge")) ? 20000 : 2000)
			nm_setStatus("Traveling", (QuestAnt ? "Ant Challenge" : ("Ant " . AntPassAction)) ((A_Index > 1) ? " (Attempt 2)" : ""))

			nm_gotoCollect("antpass")

			If (nm_imgSearch("e_button.png",30,"high")[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				co_updateConfig()
				Sleep 500
				nm_setStatus("Collected", "Ant Pass")
				++AntPassNum
				break
			}
			else {
				prompt := co_PassPrompt("Ant", offsetY)
				if (prompt = "full") {
					(AntPassNum < 10) && nm_setStatus("Confirmed", "10/10 Ant Passes")
					AntPassNum:=10
					break
				}
				if (prompt = "cooldown") {
					co_updateConfig()
					break
				}
			}
		}

		;do ant challenge
		if(QuestAnt || AntPassAction="challenge"){
			QuestAnt:=0
			movement :=
			(
			nm_Walk(12, FwdKey, RightKey) '
			' nm_Walk(4, FwdKey)
			)
			nm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T30 L"
			nm_endWalk()
			Sleep 500
			Loop 2 {
				If (nm_imgSearch("e_button.png",30,"high")[1] = 0) {
					sendinput "{" SC_E " down}"
					Sleep 100
					sendinput "{" SC_E " up}"
					--AntPassNum
					started := true
					nm_setStatus("Attacking", "Ant Challenge")
					Sleep 500
					send "{" SC_1 "}"
					movement :=
					(
					nm_Walk(9, BackKey) "
					" nm_Walk(3, RightKey, FwdKey) "
					" nm_Walk(1, FwdKey)
					)
					nm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T30 L"
					nm_endWalk()
					click "down"
					loop 300 {
						if (Mod(A_Index, 10) = 1)
							PostSubmacroMessage("Background", 0x5554, 1, nowUnix())
						if nm_AmuletPrompt(1, "Ant") {
							MouseMove windowX+350, windowY+offsetY+100
							break 2
						}
						sleep 1000
					}
					click "up"
				}
				else {
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
					if (Gdip_ImageSearch(pBMScreen, bitmaps["passnone"], , , , , , 2, , 2) = 1) {
						Gdip_DisposeImage(pBMScreen)
						AntPassNum:=0
						if ((AntPassBuyCheck = 1) && (A_Index = 1)) {
							movement :=
							(
							nm_Walk(6, LeftKey) "
							" nm_Walk(10, BackKey, LeftKey)
							)
							nm_createWalk(movement)
							KeyWait "F14", "D T5 L"
							KeyWait "F14", "T30 L"
							nm_endWalk()
							Sleep 200

							If (nm_imgSearch("e_button.png",30,"high")[1] = 0) {
								sendinput "{" SC_E " down}"
								Sleep 100
								sendinput "{" SC_E " up}"
								Sleep 500
								nm_setStatus("Bought", "Ant Pass")
								++AntPassNum
							} else {
								nm_setStatus("Aborting", "Cannot buy Ant Pass")
								break
							}

							movement :=
							(
							nm_Walk(10, FwdKey, RightKey) "
							" nm_Walk(6, RightKey)
							)
							nm_createWalk(movement)
							KeyWait "F14", "D T5 L"
							KeyWait "F14", "T30 L"
							nm_endWalk()
							Sleep 200
							continue
						} else {
							nm_setStatus("Aborting", "No Ant Pass in Inventory")
							break
						}
					}
					Gdip_DisposeImage(pBMScreen)
				}
			}
		}
	}

	return started

	co_updateConfig() {
		LastAntPass:=nowUnix()
		IniWrite LastAntPass, "settings\nm_config.ini", "Collect", "LastAntPass"
	}
}
