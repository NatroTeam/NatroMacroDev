/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

nm_convert() {
	global ConvertStartTime, TotalConvertTime, SessionConvertTime
	global ConvertGatherFlag, LastConvertBalloon, LastEnzymes

	if !HiveConfirmed || ConvertStartTime || nm_NightInterrupt() || nm_MondoInterrupt()
		return

	prompt := nm_ConfirmAtHive(true)
	if prompt != "Make" && prompt != "Making"
		return

	ConvertStartTime := nowUnix()
	
	try {
		phase := "Backpack"
		started := ConvertStartTime
		inactive := 0
		refreshed := false
		if BackpackPercentFiltered > 0
			nm_setStatus("Converting", phase)

		loop {
			if prompt = "Make" && !refreshed {
				SendInput "{" SC_E " down}"
				Sleep 100
				SendInput "{" SC_E " up}"
			}

			now := nowUnix()
			if phase = "Backpack" && (BackpackPercentFiltered <= 0 || prompt = "Empty" || refreshed) {
				if A_Index > 1
					nm_setStatus("Converting", "Backpack Emptied`nTime: " DurationFromSeconds(now - started, "mm:ss"))

				age := now - LastConvertBalloon
				due := ConvertBalloon = "Always"
					|| (ConvertBalloon = "Every" && age > ConvertMins * 60)
					|| (ConvertBalloon = "Gather" && (ConvertGatherFlag || age > 2700))
					
				if !due
					return

				ConvertGatherFlag := 0
				phase := "Balloon"
				started := now
				inactive := 0
				if !refreshed
					nm_setStatus("Converting", phase)
			}

			if refreshed {
				LastConvertBalloon := now
				IniWrite now, "settings\nm_config.ini", "Settings", "LastConvertBalloon"
				PostSubmacroMessage("Background", 0x5554, 6, now)
				nm_setStatus("Converting", "Balloon Refreshed`nTime: " DurationFromSeconds(now - started, "mm:ss"))
				return
			}

			Sleep 1000
			if nm_ConvertInterrupted(phase, started, &inactive)
				return

			prompt := nm_ConfirmAtHive(true)

			refreshed := prompt = "Gone" || nm_BalloonRefreshed(Mod(A_Index, 3) = 0)
			if refreshed || phase != "Balloon" || !prompt || prompt = "Empty"
				continue

			now := nowUnix()
			if Mod(A_Index, 30) = 0 {
				MouseMove windowX + windowWidth - 30, windowY + GetYOffset() + 16
				Click
			}
			if now - started >= 5 && !inactive && EnzymesKey != "None" && now - LastEnzymes > 600
				&& (!PFieldBoosted || GatherFieldBoosted) {
				Send "{" EnzymesKey "}"
				LastEnzymes := now
				IniWrite now, "settings\nm_config.ini", "Boost", "LastEnzymes"
			}
		}
	} finally {
		elapsed := nowUnix() - ConvertStartTime
		TotalConvertTime += elapsed
		SessionConvertTime += elapsed
		ConvertStartTime := 0
	}
}
