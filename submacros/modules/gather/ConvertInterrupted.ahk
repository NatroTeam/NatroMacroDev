/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_ConvertInterrupted(phase, started, &inactive) {
	global GameFrozenCounter
	nm_AutoFieldBoost(CurrentField)
	if AFBuseGlitter || AFBuseBooster {
		nm_setStatus("Interrupted", "AFB")
		return true
	}
	if DisconnectCheck()
		return true

	now := nowUnix()
	boostAge := now - GatherFieldBoostedStart
	if PFieldBoosted && boostAge > 780 && boostAge < 900 && now - LastGlitter > 900 && GlitterKey != "None" {
		nm_setStatus("Interrupted", "Field Boosted")
		return true
	}

	inactive := nm_activeHoney() ? 0 : inactive + 1
	if now - started > 60 && inactive > 30 {
		GameFrozenCounter++
		nm_setStatus("Interrupted", "Inactive Honey")
		return true
	}
	if now - started >= (phase = "Backpack" ? 300 : 600) {
		nm_setStatus("Interrupted", phase " timed out")
		return true
	}
	return false
}
