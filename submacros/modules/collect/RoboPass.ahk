/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_RoboPass(data){
	static RoboPassNum:=1

	if RoboPassNum < data.Capacity && co_Ready(data) {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			nm_updateAction("Collect")

			nm_Reset()
			nm_setStatus("Traveling", data.Name ((A_Index > 1) ? " (Attempt 2)" : ""))

			co_Travel(data)

			if (nm_imgSearch("e_button.png",30,"high")[1] = 0) {
				sendinput "{" SC_E " down}"
				Sleep 100
				sendinput "{" SC_E " up}"
				co_Save(data)
				Sleep 500
				nm_setStatus("Collected", data.Name)
				++RoboPassNum
				break
			}
			else {
				prompt := co_PassPrompt("Robo", offsetY)
				if (prompt = "full") {
					(RoboPassNum < data.Capacity) && nm_setStatus("Confirmed", data.Capacity "/" data.Capacity " " data.Name "es")
					RoboPassNum := data.Capacity
					break
				}
				if (prompt = "cooldown") {
					co_Save(data)
					break
				}
			}
		}
	}
}
