/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_fieldBoostGlitter(){
	global AFBuseGlitter, AFBglitterUsed, CurrentField, FieldBooster, boostTimer, FieldLastBoosted, FieldLastBoostedBy, FieldNextBoostedBy, FieldBoostStacks
		, AutoFieldBoostRefresh, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable, AFBdiceHotbar, AFBGlitterHotbar, AFBGlitterLimit, AFBGlitterLimitEnable, AutoFieldBoostActive
	if(not AFBuseGlitter)
		return
	send "{sc00" AFBGlitterHotbar+1 "}"
	Sleep 2000
	;check if gathering field was boosted
	if (stacks := nm_fieldBoostCheck(CurrentField)) {
		nm_setStatus(0, "Field was Boosted: Glitter")
		AFBglitterUsed:=AFBglitterUsed+1
		IniWrite AFBglitterUsed, "settings\nm_config.ini", "Boost", "AFBglitterUsed"
		if(AFBGlitterLimitEnable && AFBglitterUsed >= AFBglitterLimit) {
			try AFBGui["AFBGlitterEnable"].Value := 0
			IniWrite AFBGlitterEnable := 0, "settings\nm_config.ini", "Boost", "AFBGlitterEnable"
		}
		if(not AFBGlitterEnable and not AFBDiceEnable){
			try AFBGui["AutoFieldBoostActive"].Value := 0
			MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
			IniWrite AutoFieldBoostActive := 0, "settings\nm_config.ini", "Boost", "AutoFieldBoostActive"
		}
		AFBuseGlitter:=0
		FieldLastBoosted:=nowUnix()
		FieldLastBoostedBy:="glitter"
		IniWrite FieldLastBoosted, "settings\nm_config.ini", "Boost", "FieldLastBoosted"
		IniWrite FieldLastBoostedBy, "settings\nm_config.ini", "Boost", "FieldLastBoostedBy"
		FieldBoostStacks := stacks
		IniWrite FieldBoostStacks, "settings\nm_config.ini", "Boost", "FieldBoostStacks"
		;determine next boost item
		;is it booster?
		booster := FieldBooster[StrLower(CurrentField)].booster
		if(booster="blue") {
			boosterName:="bbooster"
			boostTimer := LastBlueBoost
		}
		else if(booster="red") {
			boosterName:="rbooster"
			boostTimer := LastRedBoost
		}
		else if(booster="mountain") {
			boosterName:="mbooster"
			boostTimer := LastMountainBoost
		}
		if(AFBFieldEnable && (nowUnix()-boostTimer)>(3600-AutoFieldBoostRefresh*60)) {
			FieldNextBoostedBy:=boosterName
			IniWrite FieldNextBoostedBy, "settings\nm_config.ini", "Boost", "FieldNextBoostedBy"
		}
		;is it dice?
		else if(AFBDiceEnable) {
			FieldNextBoostedBy:="dice"
			IniWrite FieldNextBoostedBy, "settings\nm_config.ini", "Boost", "FieldNextBoostedBy"
		}
		;is it glitter?
		else if(not AFBDiceEnable) {
			FieldNextBoostedBy:="glitter"
			IniWrite FieldNextBoostedBy, "settings\nm_config.ini", "Boost", "FieldNextBoostedBy"
		}

	}
}
