/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

co_Wreath(){
	global LastWreath, WreathCheck
	if (WreathCheck && (nowUnix()-LastWreath)>1800) { ;0.5 hours
		nm_setStatus("Traveling", "Honey Wreath")
		nm_gotoCollect("wreath")

		searchRet := nm_imgSearch("e_button.png",30,"high")
		if (searchRet[1] = 0) {
			SendInput "{" SC_E " down}"
			Sleep 100
			SendInput "{" SC_E " up}"

			LastWreath:=nowUnix()
			IniWrite LastWreath, "settings\nm_config.ini", "Collect", "LastWreath"

			Sleep 4000

			;loot
			movement :=
			(
			nm_Walk(1, BackKey) "
			" nm_Walk(4.5, BackKey, LeftKey) "
			" nm_Walk(1, LeftKey) "
			Loop 3 {
				" nm_Walk(6, FwdKey) "
				" nm_Walk(1.25, RightKey) "
				" nm_Walk(6, BackKey) "
				" nm_Walk(1.25, RightKey) "
			}
			" nm_Walk(6, FwdKey)
			)
			nm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T60 L"
			nm_endWalk()

			nm_setStatus("Collected", "Honey Wreath")
		}

		;walk back
		movement :=
		(
		nm_Walk(4, BackKey) "
		" nm_Walk(12, FwdKey, RightKey) "
		" nm_Walk(24, LeftKey) "
		" nm_Walk(6, BackKey, LeftKey)
		)
		nm_createWalk(movement)
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T60 L"
		nm_endWalk()
	}
}
