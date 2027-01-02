/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_toBooster(location){
	global LastBlueBoost, LastRedBoost, LastMountainBoost, LastCoconutDis, RecentFBoost
	static blueBoosterFields:=["Pine Tree", "Bamboo", "Blue Flower", "Stump"], redBoosterFields:=["Rose", "Strawberry", "Mushroom", "Pepper"], mountainBoosterfields:=["Cactus", "Pumpkin", "Pineapple", "Spider", "Clover", "Dandelion", "Sunflower"], coconutBoosterfields:=["Coconut"]

	Loop 2 {
		nm_Reset(0)
		nm_setStatus("Traveling", ((location="Mountain") ? "Mountain Top Booster" : StrTitle(location) " Field Booster") . ((A_Index=2) ? " (Attempt 2)" : ""))
		(location="coconut") ? (nm_gotoCollect("coconutdis")) : (nm_gotoBooster(location))
		if (nm_imgSearch("e_button.png",30,"high")[1] = 0) {
			sendinput "{" SC_E " down}"
			Sleep 100
			sendinput "{" SC_E " up}"
			Sleep 1000
			If (location = "coconut")
				LastCoconutDis:=nowUnix(), IniWrite(LastCoconutDis, "settings\nm_config.ini", "Collect", "LastCoconutDis")
			else
				Last%location%Boost:=nowUnix(), IniWrite(Last%location%Boost, "settings\nm_config.ini", "Collect", "Last" location "Boost")

			nm_createWalk((location = "mountain") ? nm_Walk(8, LeftKey) : (location = "red") ? nm_Walk(8, BackKey) : nm_Walk(8, RightKey))
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T10 L"
			nm_endWalk()
			if location = "red"
				nm_Move(2000*round(18/MoveSpeedNum, 3), FwdKey, RightKey) ; red needs additional steps to avoid the leaderboard area
			Loop 10 {
				for k,v in %location%BoosterFields {
					if nm_fieldBoostCheck(v, 1)
					{
						nm_setStatus("Boosted", v), RecentFBoost := v
						break 2
					}

				}

				sleep 200
				If A_Index = 10
					nm_setStatus("Failed", "Could not find field boost!")
			}
			break
		}
		else if (A_Index = 2)
		{
			If (location = "coconut") {
				LastCoconutDis:=nowUnix()-7200
				IniWrite LastCoconutDis, "settings\nm_config.ini", "Collect", "LastCoconutDis"
			} else {
				Last%location%Boost:=nowUnix()-1500
				IniWrite Last%location%Boost, "settings\nm_config.ini", "Collect", "Last" location "Boost"
			}
		}
	}
}
