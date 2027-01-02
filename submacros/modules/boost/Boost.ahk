/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

#Include "StickerStack.ahk"
#Include "Shrine.ahk"
#Include "ShrineRotation.ahk"
#Include "ToAnyBooster.ahk"
#Include "ToBooster.ahk"
#Include "GoToBooster.ahk"
#Include "Hotbar.ahk"
#Include "GatherBoostInterrupt.ahk"
#Include "BoostBypassCheck.ahk"

; Auto Field Boost
#Include "AutoFieldBoost.ahk"
#Include "FieldBoostCheck.ahk"
#Include "FieldBoostBooster.ahk"
#Include "FieldBoostDice.ahk"
#Include "FieldBoostGlitter.ahk"

;//todo: pending rewrite of detections?
nm_Boost(){
	if(nm_NightInterrupt() || nm_MondoInterrupt())
		return

	nm_StickerStack()

	if ((QuestBoostCheck = 0) && QuestGatherField && (QuestGatherField != "None"))
		return
	try
		if (nm_PBoost() = 1)
			return
	nm_shrine()
	nm_toAnyBooster()
}
