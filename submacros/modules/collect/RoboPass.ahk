/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_RoboPass(){
	global RoboPassCheck, LastRoboPass
	static RoboPassNum:=1

	if (RoboPassCheck && (RoboPassNum < 10) && (nowUnix()-LastRoboPass)>79200) { ;22 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			nm_Reset()
			nm_setStatus("Traveling", "Robo Pass" ((A_Index > 1) ? " (Attempt 2)" : ""))

			nm_gotoCollect("robopass")

			if (nm_imgSearch("e_button.png",30,"high")[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				co_updateConfig()
				Sleep 500
				nm_setStatus("Collected", "Robo Pass")
				++RoboPassNum
				break
			}
			else {
				prompt := co_PassPrompt("Robo", offsetY)
				if (prompt = "full") {
					(RoboPassNum < 10) && nm_setStatus("Confirmed", "10/10 Robo Passes")
					RoboPassNum:=10
					break
				}
				if (prompt = "cooldown") {
					co_updateConfig()
					break
				}
			}
		}
	}

	co_updateConfig() {
		LastRoboPass:=nowUnix()
		IniWrite LastRoboPass, "settings\nm_config.ini", "Collect", "LastRoboPass"
	}
}
