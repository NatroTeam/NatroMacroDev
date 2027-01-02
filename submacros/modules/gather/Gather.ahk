/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

#Include "GoGather.ahk"
#Include "GoToField.ahk"
#Include "WalkFrom.ahk"
#Include "Convert.ahk"
#Include "ConvertInterrupted.ahk"
#Include "ConfirmAtHive.ahk"
#Include "BalloonRefreshed.ahk"
#Include "SetSprinkler.ahk"
#Include "JumpSprinkler.ahk"
#Include "FieldDriftCompensation.ahk"
#Include "LocateSprinkler.ahk"

nm_gather(pattern, index, patternsize:="M", reps:=1, facingcorner:=0){
	if !patterns.Has(pattern) {
		global FieldPattern
		nm_setStatus("Error", "Pattern '" pattern "' does not exist!`nChanged back to '" (FieldPattern := pattern := StandardFieldDefault[FieldName]["pattern"]) "'")
		IniWrite FieldDefault[FieldName]["pattern"] := pattern, "settings\field_config.ini", FieldName, "pattern"
	}

	size := (patternsize="XS") ? 0.25
		: (patternsize="S") ? 0.5
		: (patternsize="L") ? 1.5
		: (patternsize="XL") ? 2
		: 1 ; medium (default)

	DetectHiddenWindows 1
	if ((index = 1) || !WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid))
	{
		nm_createWalk(patterns[pattern], "pattern",
			(
			'
			' nm_PathVars(true) '
			size:=' size '
			reps:=' reps '
			facingcorner:=' facingcorner '

			FieldName:="' FieldName '"
			FieldPattern:="' FieldPattern '"
			FieldPatternSize:="' FieldPatternSize '"
			FieldPatternReps:=' FieldPatternReps '
			FieldPatternShift:=' FieldPatternShift '
			FieldPatternInvertFB:=' FieldPatternInvertFB '
			FieldPatternInvertLR:=' FieldPatternInvertLR '
			FieldUntilMins:=' FieldUntilMins '
			FieldUntilPack:=' FieldUntilPack '
			FieldReturnType:="' FieldReturnType '"
			FieldSprinklerLoc:="' FieldSprinklerLoc '"
			FieldSprinklerDist:=' FieldSprinklerDist '
			FieldRotateDirection:="' FieldRotateDirection '"
			FieldRotateTimes:=' FieldRotateTimes '
			FieldDriftCheck:=' FieldDriftCheck '
			'
			)
		) ; create / replace cycled walk script for this gather session
	}
	else
		Send "{F13}" ; start new cycle
	DetectHiddenWindows 0

	if (KeyWait("F14", "D T5 L") = 0) ; wait for pattern start
		nm_endWalk()
}
