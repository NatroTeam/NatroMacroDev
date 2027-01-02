/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/


; todo, replace with dll, wrote one that works far better.
nm_LocateSprinkler(&x := "", &y := "") {
	global windowX, windowY, windowWidth, windowHeight
	static cyan := Buffer(16, 0)
	x := y := ""

	if !(hwnd := GetRobloxHWND()) || !GetRobloxClientPos(hwnd)
		return 0

	if !NumGet(cyan, "UInt")
		loop 4
			NumPut("UInt", 0xFF12D6F5, cyan, (A_Index-1)*4)

	crop_y := GetYOffset(hwnd) + 75
	width := windowWidth, height := windowHeight - crop_y
	if width < 4 || height <= 0
		return 0
	screen := Gdip_BitmapFromScreen(windowX "|" (windowY+crop_y) "|" width "|" height)
	if screen <= 1
		return 0

	locked := false
	try {
		if Gdip_LockBits(screen, 0, 0, width, height, &stride, &scan, &data, 1)
			return 0
		locked := true
		groups := []
		loop (height+4)//5 {
			row := (A_Index-1)*5
			start := 0
			while start < width-3 && !Gdip_LockedBitsSearch(stride, scan, width, height,
				16, cyan.Ptr, 4, 1, &col, &hit_y, start, row, width-3, row+1, 38) {
				start := col+6
				group := {left: col, right: col+3, top: row, bottom: row, hits: 1}
				i := groups.Length+1
				loop groups.Length {
					i--
					other := groups[i]
					if row-other.bottom > 15
						break
					if col > other.right+12 || col+3 < other.left-12
						continue
					group.left := Min(group.left, other.left)
					group.right := Max(group.right, other.right)
					group.top := Min(group.top, other.top)
					group.hits += other.hits
					groups.RemoveAt(i)
				}
				groups.Push(group)
			}
		}

		best := width*width + windowHeight*windowHeight
		for body in groups {
			w := body.right-body.left+1, h := body.bottom-body.top+5
			if body.hits < 8 || h < 15 || w < 8 || w > 2*h || h > 4*w || body.hits*120 < w*h
				continue
			cx := (body.left+body.right)//2, cy := (body.top+body.bottom)//2
			distance := (cx-width//2)**2 + (cy+crop_y-windowHeight//2)**2
			if distance >= best || !has_cap(body, cx, w, h)
				continue
			best := distance, x := cx, y := cy+crop_y
		}
		return x != ""
	} finally {
		if locked
			Gdip_UnlockBits(screen, &data)
		Gdip_DisposeImage(screen)
	}

	; top cap of sprinkler actual black magic fuckery.
	has_cap(body, cx, w, h)
	{
		radius := Max(5, w//3)
		left := Max(0, cx-radius), right := Min(width-1, cx+radius)
		top := Max(0, body.top-h//2)
		step := Max(2, h//16)
		hits := 0
		loop (body.bottom-top)//step+1 {
			ptr := scan+(top+(A_Index-1)*step)*stride
			loop (right-left)//step+1 {
				rgb := NumGet(ptr+(left+(A_Index-1)*step)*4, "UInt")
				r := (rgb>>16)&255, g := (rgb>>8)&255, b := rgb&255
				if r >= 60 && r-g <= 35 && g-r <= 60 && r-b >= 16 && g-b >= 42 && ++hits >= 5
					return true
			}
		}
		return false
	}
}
