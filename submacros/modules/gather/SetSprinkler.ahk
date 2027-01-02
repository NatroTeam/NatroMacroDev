/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

; Maximum vertical and horizontal offsets in tiles at distance 10.
; THE old 18 studs/second timings translate to 4.5 tiles/second.
nm_setSprinkler(field, loc, dist){
	global FwdKey, BackKey, LeftKey, RightKey, SC_1, SprinklerType
	static spacing := 4.5, diagonal := 6.3
	static offsets := Map(
		"sunflower", [5.625, 9],
		"dandelion", [11.25, 4.5],
		"mushroom", [5.625, 7.875],
		"blue flower", [12.375, 3.375],
		"clover", [9, 6.75],
		"spider",[9, 9],
		"strawberry",[6.75, 9],
		"bamboo",[13.5, 5.625],
		"pineapple", [7.875, 13.5],
		"stump", [6.75, 6.75],
		"cactus", [6.75, 11.25],
		"pumpkin", [6.75, 11.25],
		"pine tree", [11.25, 7.875],
		"rose", [11.25, 6.75],
		"mountain top", [10.125, 6.75],
		"pepper", [6.75, 10.125],
		"coconut", [6.75, 10.125]
	)

	if SprinklerType = "None"
		return

	single := SprinklerType = "Basic" || SprinklerType = "Supreme"
	if single && loc = "Center" {
		Sleep 1000
		Send "{" SC_1 "}"
		return
	}

	upper := InStr(loc, "Upper")
	left := InStr(loc, "Left")
	vertical := upper ? FwdKey : BackKey
	horizontal := left ? LeftKey : RightKey

	approach := ""
	if loc = "Center"
		approach := "Sleep 1000"
		
	else {
		offset := offsets[StrLower(field)]
		if upper || InStr(loc, "Lower")
			approach .= nm_Walk(offset[1] * dist / 10, vertical) "`n"
		if left || InStr(loc, "Right")
			approach .= nm_Walk(offset[2] * dist / 10, horizontal)
	}

	legs := [approach]
	if !single {
		legs.Push(nm_Walk(spacing, upper ? BackKey : FwdKey))
		if SprinklerType != "Silver"
			legs.Push(nm_Walk(spacing, left ? RightKey : LeftKey))
		switch SprinklerType {
			case "Silver":  legs.Push(nm_Walk(spacing, vertical))
			case "Golden":  legs.Push(nm_Walk(diagonal, vertical, horizontal))
			case "Diamond": legs.Push(nm_Walk(spacing, vertical), nm_Walk(spacing, horizontal))
		}
	}

	movement := "static leg := 0`nswitch ++leg {`n"
	for i, path in legs
		movement .= "case " i ":`n" path "`n"

	if !nm_createWalk(movement "}", "sprinkler")
		return

	loop legs.Length {
		if A_Index > 1
			SendInput "{F13}"

		if !KeyWait("F14", "D T5 L") || !KeyWait("F14", "T20 L")
			return

		if single {
			Send "{" SC_1 "}"
			return
		}

		if A_Index = legs.Length
			break

		if A_Index > 1
			Sleep 500

		nm_JumpSprinkler(A_Index = 1)
	}

	nm_endWalk()
}
