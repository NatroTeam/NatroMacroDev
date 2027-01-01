/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

; Memory Match code written by OfficerAC
co_MemoryMatch(MemoryMatchGame) {

	global NormalMemoryMatchCheck, MegaMemoryMatchCheck, ExtremeMemoryMatchCheck, NightMemoryMatchCheck, WinterMemoryMatchCheck
		, LastNormalMemoryMatch, LastMegaMemoryMatch, LastExtremeMemoryMatch, LastNightMemoryMatch, LastWinterMemoryMatch

	if !(%MemoryMatchGame%MemoryMatchCheck && (nowUnix()-Last%MemoryMatchGame%MemoryMatch)>MemoryMatchGames[MemoryMatchGame].cooldown) || nm_AmuletPrompt()
		return

	success := deaths := 0
	loop 2 {
		nm_reset(MemoryMatchGame = "Night" ? 0 : 1, 0, 0)
		nm_SetStatus("Traveling", MemoryMatchGame " Memory Match" ((A_Index > 1) ? " (Attempt 2)" : "" ))
		nm_GoToCollect(MemoryMatchGame "mm", 0)
		loop 720 { ; 3 min timeout
			Sleep 250
			if ((!GetKeyState("F14") && success := 1) || (youDied && ++deaths))
				break
		}
		nm_endWalk()

		If ((success = 1) && nm_imgSearch("e_button.png",30,"high")[1] = 0) {
			nm_setStatus("Found", MemoryMatchGame " Memory Match")
			sendinput "{" SC_E " down}"
			Sleep 100
			sendinput "{" SC_E " up}"
			co_updateConfig()
			sleep 1500
			Break
		} else if (A_Index = 2) {
			(MemoryMatchGame != "Night") && co_updateConfig()
			return
		}
	} ;  close Try twice to find MM

	co_SolveMemoryMatch(MemoryMatchGame)

	co_updateConfig() {
		IniWrite Last%MemoryMatchGame%MemoryMatch:=nowUnix(), "settings\nm_config.ini", "Collect", "Last" MemoryMatchGame "MemoryMatch"
	}
}

co_SolveMemoryMatch(MemoryMatchGame:="") {

	; initialize variables
	GetRobloxClientPos()
	middleX := windowX+(windowWidth//2)
	middleY := windowY+(windowHeight//2)

	switch MemoryMatchGame {
		case "Extreme","Winter":
		Xoffset := 40, Tiles := 20

		case "Normal","Mega","Night":
		Xoffset := 0, Tiles := 16

		default:
		pBMScreen := Gdip_BitmapFromScreen(middleX-250 "|" middleY-210 "|500|50")
		if (Gdip_ImageSearch(pBMScreen, bitmaps["MMTitleWide"], , , , , , 8) = 1)
			Xoffset := 40, Tiles := 20
		else if (Gdip_ImageSearch(pBMScreen, bitmaps["MMTitle"], , , , , , 8) = 1)
			Xoffset := 0, Tiles := 16
		else {
			Gdip_DisposeImage(pBMScreen)
			return
		}
		Gdip_DisposeImage(pBMScreen)
	}

	StoreItemOAC := [], StoreItemOAC.Default := "", StoreItemOAC.Length := 20
	IgnoreItemOAC := [], IgnoreItemOAC.Default := 0, IgnoreItemOAC.Length := 20

	GridOAC:= [] ;Define MM Tile Coordinates
	Loop 5 {
		Xcord:=middleX-200+80*A_Index
		x:=A_index
		Loop 4 {
			row := []
			Ycord:=middleY-200+80*A_Index
			R:=A_index+(x-1)*4
			Row.push(Xcord)
			Row.push(Ycord)
			GridOAC.push(row)
		}
	}
	Tile:=0
	PriorityClaimedOAC:=0
	MMTempTile1OAC:=0
	MMTempTile2OAC:=0
	PairFoundOAC:=0
	MatchFoundOAC:=0
	ClickNum:=0
	Chances:=8
	LastChance:=0
	seenBoard := !MemoryMatchGame

	Loop 10 { ; Numer of available Chances.
		loop 2 {
			pBMScreen := Gdip_BitmapFromScreen(middleX-250 "|" middleY-210 "|500|50")
			visible := Gdip_ImageSearch(pBMScreen, bitmaps[Xoffset ? "MMTitleWide" : "MMTitle"], , , , , , 8) = 1
			Gdip_DisposeImage(pBMScreen)
			if visible {
				seenBoard := true
				break
			}
			if !seenBoard && (!ClickNum || MMItemOAC)
				break
			if A_Index = 2
				break 2
			Sleep 200
		}
		if(Chances=2) {
			Loop 20 {
				pBMScreen := Gdip_BitmapFromScreen(middleX-275-Xoffset "|" middleY-146 "|100|100") ; Detect Number of Chances
				if(Gdip_ImageSearch(pBMScreen, bitmaps["Chances1"], , , , , , 10, , 2) = 1)  {
					LastChance := 1
					Gdip_DisposeImage(pBMScreen)
					break
				}
				Gdip_DisposeImage(pBMScreen)
				sleep 10
			}
		}
		loop 2 { ;Click tile, store item and compare
			if(A_Index=1) {
				; Compare Tiles before Click 1
				loop Tiles {
					i:=A_index
					loop Tiles {
						j := A_index

						if (i = j)
							continue ; Skip self-comparison

						; Check if either variable is Null or Ignored
						if(StoreitemOAC[i] = 0 || StoreitemOAC[j] = 0 || IgnoreitemOAC[i] = 1 || IgnoreitemOAC[j] = 1 || StoreitemOAC[i] = "" || StoreitemOAC[j] = "")
							continue ; Skip the comparison if either Item is Null or Not Priority

						; Check if variables have the same value
						if (Gdip_ImageSearch(StoreitemOAC[i], StoreitemOAC[j], , , , , , 10, , 2)=1) {
							MMTempTile1OAC:=i
							MMTempTile2OAC:=j
							Gdip_DisposeImage(StoreitemOAC[i]), StoreitemOAC[i]:=0	;claimed
							Gdip_DisposeImage(StoreitemOAC[j]), StoreitemOAC[j]:=0	;claimed
							PairFoundOAC:=1
							Break 2
						} else {
							PairFoundOAC:=0
						}
					}
				}
				;end compare1
				if(PairFoundOAC) {
					LastTile:=Tile
					Tile:=MMTempTile1OAC ;-1
				}
			} else {
				if(PairFoundOAC=0 || LastChance=1) {
					; Compare all other tiles to click 1
					j:=Tile

					loop Tiles {
						i:=A_index

						if (i = Tile)
							continue ; Skip self-comparison

						; Check if either variable is Null or Ignored
						if(StoreitemOAC[i] = 0 || StoreitemOAC[j] = 0 || (IgnoreitemOAC[i] = 1 && LastChance!=1) || StoreitemOAC[i] = "" || StoreitemOAC[j] = "")
							continue ; Skip the comparison if either Item is Null or Not Priority

						; Check if Items are the same.
						if (Gdip_ImageSearch(StoreitemOAC[j], StoreitemOAC[i], , , , , , 10, , 2)=1) {
							MMTempTile2OAC:=i
							Gdip_DisposeImage(StoreitemOAC[i]), StoreitemOAC[i]:=0	;claimed
							Gdip_DisposeImage(StoreitemOAC[j]), StoreitemOAC[j]:=0	;claimed
							MatchFoundOAC:=1
							Break
						} else {
							MatchFoundOAC:=0
						}
					}
					;end compare2
					if(MatchFoundOAC) {
						LastTile:=Tile
						Tile:=MMTempTile2OAC
					}
				}
				if(PairFoundOAC)
					Tile:=MMTempTile2OAC
			}

			if(!MatchFoundOAC && !PairFoundOAC) {
				Loop 20 {
					Tile := Random(1, Tiles)
					If(StoreItemOAC[Tile]="")
						break
				}
			}
			;tile:=1
			TileXCordOAC:=GridOAC[Tile][1]-Xoffset ; Determine click coordinates
			TileYCordOAC:=GridOAC[Tile][2]
			ClickNum++
			MMItemOAC:=0

			MouseMove TileXCordOAC, TileYCordOAC
			sleep 400 ; I know this looks excessive, but it is to compensate for lag.
			sendinput "{click down}"
			sleep 100
			sendinput "{click up}"
			DllCall("GetSystemTimeAsFileTime", "int64p", &s:=0)
			sleep 100
			MouseMove middleX, middleY-190
			DllCall("GetSystemTimeAsFileTime", "int64p", &f:=s)
			Sleep Max(500 - (f - s)//10000, -1) ; match previous version's total sleep 500

			Loop 300 {
				pBMScreen := Gdip_BitmapFromScreen(TileXCordOAC-35 "|" TileYCordOAC-20 "|45|30") ; Detect Clicked Item
				;Gdip_SaveBitmapToFile(pBMScreen, "empty" A_index ".png")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["MMBorder"], , , , 8, 20, 1, , 2) = 1) {
					if (Gdip_ImageSearch(pBMScreen, bitmaps["MMEmptyTile"], , 25, 10, , , 1, , 2) != 1) {
						MMItemOAC := 1
						Gdip_DisposeImage(pBMScreen)
						break
					}
				}
				Gdip_DisposeImage(pBMScreen)
				sleep 10
			}
			Sleep 300

			if(MMItemOAC=1 && PairFoundOAC!=1 && (A_Index=1 || (A_Index=2 && MatchFoundOAC!=1))) {
				StoreItemOAC[Tile] := Gdip_BitmapFromScreen(TileXCordOAC-25 "|" TileYCordOAC-25 "|50|50") ; Detect Clicked Item
				;nm_CreateFolder(path := A_WorkingDir "\MMScreenshots"), Gdip_SaveBitmapToFile(StoreItemOAC[Tile], path "\image" Tile ".png") ; comment out this line for public release
				for item, data in MemoryMatch {
  					if ((MemoryMatchGame && (%item%MatchIgnore & MemoryMatchGames[MemoryMatchGame].bit)) || (!MemoryMatchGame && (%item%MatchIgnore = data.games))) {
						loop 2 {
							bitmap:="MM" . item . A_index
							if (Gdip_ImageSearch(StoreItemOAC[Tile], bitmaps[bitmap], , , , , , 10, , 2) = 1 && LastChance!=1) {
								IgnoreitemOAC[Tile]:=1
								Break 2
							}
						}
					}
				}
			}

			if(A_index=1) {
				pBMScreen := Gdip_BitmapFromScreen(middleX-275-Xoffset "|" middleY-146 "|100|100") ; Detect Number of Chances
				if (Gdip_ImageSearch(pBMScreen, bitmaps["Chances2"], , , , , , 10, , 2) = 1)
				Chances:=2
				Gdip_DisposeImage(pBMScreen)
			}

			if(A_Index=1) {
				Click1Tile:=Tile
				if(PairFoundOAC) {
					Tile:=MMTempTile2OAC
				}
			} else {
				if((Gdip_ImageSearch(StoreitemOAC[Click1Tile], StoreitemOAC[Tile], , , , , , 10, , 2) = 1) && PairFoundOAC!=1 && MatchFoundOAC!=1) {
					Gdip_DisposeImage(StoreitemOAC[Click1Tile]), StoreitemOAC[Click1Tile]:=0 ;"claimed"
					Gdip_DisposeImage(StoreitemOAC[Tile]), StoreitemOAC[Tile]:=0 ;"claimed"
				}
				if(PairFoundOAC || MatchFoundOAC) {
					Tile:=LastTile
					if(PairFoundOAC)
						PairFoundOAC:=0
					if(MatchFoundOAC)
						MatchFoundOAC:=0
				}
			}

			if(A_Index=2 && LastChance=1)
				break 2
		} ;Close loop 2 Click tile, store item, and compare
	} ;close Chances Loop

	; dispose remnant bitmaps
	for pBM in StoreitemOAC
		IsSet(pBM) && IsInteger(pBM) && (pBM > 0) && Gdip_DisposeImage(pBM)

	MouseMove windowX+350, windowY+GetYOffset()+100
	Sleep 1200
	nm_setStatus("Collected", (MemoryMatchGame ? (MemoryMatchGame " ") : "") "Memory Match")

	; wait for window to close
	Loop 50 {
		pBMScreen := Gdip_BitmapFromScreen(middleX-250 "|" middleY-210 "|500|50")
		if (Gdip_ImageSearch(pBMScreen, bitmaps[Xoffset ? "MMTitleWide" : "MMTitle"], , , , , , 8) = 0) {
			Gdip_DisposeImage(pBMScreen)
			break
		}
		Gdip_DisposeImage(pBMScreen)
		Sleep 250
	}
}
