; import patterns and syntax check
nm_importPatterns()
{
	global patterns := Map()
	patterns.CaseSense := 0
	global patternlist := []

	installedPatternHashes := []

	if FileExist("settings\imported\patterns.ahk")
		file := FileOpen("settings\imported\patterns.ahk", "r"), imported := file.Read(), file.Close()
	else
		imported := ""

	if FileExist("settings\imported\patternHashes.ahk")
		getHashes()
	else
		hashDefaults()

	import := ""
	Loop Files A_WorkingDir "\patterns\*.ahk"
	{
		bypassWarning := 0
		file := FileOpen(A_LoopFilePath, "r"), pattern := file.Read(), file.Close()
		if RegexMatch(pattern, "im)patterns\[")
			MsgBox
			(
			"Pattern '" A_LoopFileName "' seems to be deprecated!
			This means the pattern will NOT work!
			Check for an updated version of the pattern
			or ask the creator to update it"
			), "Error", 0x40010 " T60"
		if !InStr(imported, imported_pattern := '("' (pattern_name := StrReplace(A_LoopFileName, "." A_LoopFileExt)) '")`r`n' pattern '`r`n`r`n')
		{
			patternhash := HashFile(A_LoopFilePath, 6)
			for hash in installedPatternHashes {
				if patternhash = hash {
					bypassWarning := 1
				}
			}
			if !bypassWarning {
				MsgBox(
					(
						'IMPORTANT!! READ THIS WHOLE MESSAGE

						Pattern files can execute any AutoHotkey code, including potentially malicious code.
						You should only run patterns from sources you trust.

						We provide a few sources for trusted pattern downloads, including:

						- Our discord server, in the #patterns channel
						- https://github.com/NatroTeam/Paths-Patterns, a collection of verified patterns

						We review every pattern or path submitted to these sources, so you can be sure that they are 100% safe.

						HOWEVER, you should not download a pattern from a stranger telling you to test out their pattern.
						If all else fails, just download it from the sources above.


						IMPORTANT!! READ THIS WHOLE MESSAGE
						'
					), "Pattern Import Warning", 0x40030
				)
				if (MsgBox("Do you FULLY trust the pattern " pattern_name " and want to import it?", "Pattern Import Confirmation", 0x40004 " T60") != "Yes")
					continue
			}
			script :=
			(
			'
			#NoTrayIcon
			#SingleInstance Off
			#Warn All, StdOut

			' nm_KeyVars() '

			size:=1, reps:=1, facingcorner:=0
			FieldName:=FieldPattern:=FieldPatternSize:=FieldReturnType:=FieldSprinklerLoc:=FieldRotateDirection:=""
			FieldUntilPack:=FieldPatternReps:=FieldPatternShift:=FieldSprinklerDist:=FieldRotateTimes:=FieldDriftCheck:=FieldPatternInvertFB:=FieldPatternInvertLR:=FieldUntilMins:=0

			Walk(param1, param2?) => ""
			HyperSleep(param1) => ""
			nm_Walk(param1, param2, param3?) => ""
			Gdip_ImageSearch(*) => ""
			Gdip_BitmapFromBase64(*) => ""
			' nm_PathVars(true, true) '

			' pattern '

			'
			)

			exec := ComObject("WScript.Shell").Exec('"' exe_path64 '" /script /Validate /ErrorStdOut *'), exec.StdIn.Write(script), exec.StdIn.Close()
			if (stdout := exec.StdOut.ReadAll())
			{
				MsgBox
				(
				"Unable to import '" pattern_name "' pattern!
				Click 'OK' to continue loading the macro without this pattern installed, otherwise fix the error and reload the macro.

				The error found on loading is stated below:
				" stdout
				), "Unable to Import Pattern!", 0x40010 " T60"
				continue
			}
		}

		import .= imported_pattern
		patternlist.Push(pattern_name)
		patterns[pattern_name] := pattern
	}

	if (import != imported)
		file := FileOpen(A_WorkingDir "\settings\imported\patterns.ahk", "w-d"), file.Write(import), file.Close()


	hashDefaults(){
		hashes := []

		output := FileOpen(A_WorkingDir "\settings\imported\patternHashes.ahk", "w-d")

		loop files "patterns/*.ahk" {
			fileHash := HashFile(A_LoopFileFullPath, 6)
			hashes.push(fileHash)
		}

		output.Write(JSON.stringify(hashes))
		output.Close()
		installedPatternHashes := hashes
	}
	getHashes() => (installedPatternHashes := JSON.parse(FileRead("settings\imported\patternHashes.ahk")))
}
