/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_Honeystorm(fromSnowMachine:=0){
	global HoneystormCheck, LastHoneyStorm
	if (fromSnowMachine || (HoneystormCheck && (nowUnix()-LastHoneystorm)>14400)) { ;4 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			if (fromSnowMachine && (A_Index = 1)) {
				movement :=
				(
				nm_Walk(18, LeftKey) '
				' nm_Walk(7, RightKey) '
				' nm_Walk(11, FwdKey) '
				' nm_Walk(2, LeftKey) '
				Sleep 1000
				'
				)
				nm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T30 L"
				nm_endWalk()
			} else {
				nm_Reset()
				nm_setStatus("Traveling", "Honeystorm" ((A_Index > 1) ? " (Attempt 2)" : ""))

				nm_gotoCollect("honeystorm")
			}

			collected := 0
			If (HoneystormCheck && (nm_imgSearch("e_button.png",30,"high")[1] = 0)) {
				collected := 1
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				nm_setStatus("Collected", "Honeystorm")
				co_updateConfig()
			}

			if (fromSnowMachine || collected) {
				movement :=
				(
				nm_Walk(11, FwdKey) '
				loop 2 {
					loop 3 {
					' nm_Walk(20, LeftKey) '
					' nm_Walk(3, FwdKey) '
					' nm_Walk(20, RightKey) '
					' nm_Walk(3, FwdKey) '
					}
					' nm_Walk(1.5, FwdKey) '
					loop 3 {
					' nm_Walk(20, LeftKey) '
					' nm_Walk(3, BackKey) '
					' nm_Walk(20, RightKey) '
					' nm_Walk(3, BackKey) '
					}
				}'
				)

				if(!DisableToolUse)
					Click "Down"
				nm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T35 L"
				nm_endWalk()
				Click "Up"

				if (!collected && HoneystormCheck) ;try again if Honeystorm collection failed but enabled
					continue
				else
					break
			}
		}
		(HoneystormCheck) && co_updateConfig()
	}
	co_updateConfig() {
		LastHoneystorm:=nowUnix()
		IniWrite LastHoneystorm, "settings\nm_config.ini", "Collect", "LastHoneystorm"
	}
}
