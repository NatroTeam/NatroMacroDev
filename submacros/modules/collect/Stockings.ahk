/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_Stockings(data, fromClock:=0){
	if co_Ready(data,, fromClock ? data.FromClockCooldown : data.Cooldown) {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			if (fromClock && (A_Index = 1)) {
				Sleep 500
				nm_setStatus("Traveling", data.Name " (Clock)")

				movement :=
				(
				'
				Send "{' FwdKey ' down}"
				Walk(6.5)
				Send "{' SC_Space ' down}"
				Sleep 100
				Send "{' SC_Space ' up}"
				Walk(6.5)
				Send "{' FwdKey ' up}"
				' nm_Walk(24.5, RightKey) '
				' nm_Walk(3, FwdKey)
				)
				nm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				nm_endWalk()
			} else {
				nm_Reset()
				nm_setStatus("Traveling", data.Name ((A_Index > 1) ? " (Attempt 2)" : ""))

				co_Travel(data)
			}

			searchRet := nm_imgSearch("e_button.png",30,"high")
			If (searchRet[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				Sleep 500

				movement :=
				(
				nm_Walk(8, FwdKey) '
				' nm_Walk(2.5, BackKey) '
				' nm_Walk(3, RightKey) '
				Send "{' SC_Space ' down}"
				HyperSleep(500)
				Send "{' SC_Space ' up}"
				DllCall("GetSystemTimeAsFileTime", "int64p", &s:=0)
				' nm_Walk(3, RightKey) '
				DllCall("GetSystemTimeAsFileTime", "int64p", &t:=0)
				Sleep 600-(t-s)//10000
				' nm_Walk(9, LeftKey) '
				Send "{' SC_Space ' down}"
				HyperSleep(500)
				Send "{' SC_Space ' up}"
				DllCall("GetSystemTimeAsFileTime", "int64p", &s:=0)
				' nm_Walk(3, LeftKey) '
				DllCall("GetSystemTimeAsFileTime", "int64p", &t:=0)
				Sleep 600-(t-s)//10000
				' nm_Walk(6, RightKey)
				)
				nm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				nm_endWalk()

				nm_setStatus("Collected", data.Name)
				break
			}
		}
		co_Save(data)
	}
}
