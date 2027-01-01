/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_Feast(){ ; Beesmas Feast
	global FeastCheck, LastFeast
	if (FeastCheck && (nowUnix()-LastFeast)>5400) { ;1.5 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			nm_Reset()
			nm_setStatus("Traveling", "Beesmas Feast" ((A_Index > 1) ? " (Attempt 2)" : ""))

			nm_gotoCollect("feast")

			searchRet := nm_imgSearch("e_button.png",30,"high")
			If (searchRet[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				Sleep 3000
				sendinput "{" RotLeft "}"

				movement :=
				(
				nm_Walk(3, FwdKey, RightKey) '
				' nm_Walk(1, RightKey) '
				Loop 2 {
					' nm_Walk(5, BackKey) '
					' nm_Walk(1.5, LeftKey) '
					' nm_Walk(5, FwdKey) '
					' nm_Walk(1.5, LeftKey) '
				}
				' nm_Walk(5, BackKey)
				)
				nm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				nm_endWalk()

				nm_setStatus("Collected", "Beesmas Feast")
				break
			}
		}
		LastFeast:=nowUnix()
		IniWrite LastFeast, "settings\nm_config.ini", "Collect", "LastFeast"
	}
}
