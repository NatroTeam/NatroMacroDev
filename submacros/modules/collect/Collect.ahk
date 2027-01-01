/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

;@note This file is for UNIFIED functions between collects!

#Include "WealthClock.ahk"
#Include "Blender.ahk"
#Include "AntPass.ahk"
#Include "RoboPass.ahk"
#Include "HoneyDispenser.ahk"
#Include "TreatDispenser.ahk"
#Include "BlueberryDispenser.ahk"
#Include "StrawberryDispenser.ahk"
#Include "CoconutDispenser.ahk"
#Include "GlueDispenser.ahk"
#Include "RoyalJellyDispenser.ahk"
#Include "HoneyWreath.ahk"
#Include "Stockings.ahk"
#Include "Feast.ahk"
#Include "GingerbreadHouse.ahk"
#Include "SnowMachine.ahk"
#Include "Candles.ahk"
#Include "Samovar.ahk"
#Include "LidArt.ahk"
#Include "GummyBeacon.ahk"
#Include "RoboBearPartyDelevel.ahk"
#Include "MemoryMatch.ahk"
#Include "Honeystorm.ahk"
#Include "HoneyLeaderboard.ahk"
#Include "StickerPrinter.ahk"

;//todo: add: 1. cooldown detection, set Last__ according to detected time, 2. remove double loop for going to collects unless cooldown could not be detected
nm_Collect(){
	if nm_NightInterrupt() || nm_MondoInterrupt() || nm_GatherBoostInterrupt()
		return

	for key in CollectData.Order
		co_Run(key)
}

co_Run(key, args*) {
	data := CollectData[key]
	return data.Handler.Call(data, args*)
}

; Resolve live settings on each check so GUI changes and chained collects take effect immediately.
co_Ready(data, now?, cooldown?) {
	global
	if !%data.Check% || (data.HasOwnProp("Beesmas") && data.Beesmas && !beesmasActive)
		return false
	if data.HasOwnProp("NoWalk") && data.NoWalk && MoveMethod = "Walk"
		return false
	if !IsSet(now)
		now := nowUnix()
	if data.HasOwnProp("DueKeys")
		return now > %data.DueKeys[%data.IndexKey%]%
	if data.HasOwnProp("SessionOnly")
		return FormatTime(A_NowUTC, "H") = data.UtcHour && now - data.LastRun > data.Cooldown
	if !IsSet(cooldown)
		cooldown := data.HasOwnProp("CooldownKey") ? %data.CooldownKey% : data.Cooldown
	return now - %data.Last% > cooldown
}

co_AnyReady(entries) {
	now := nowUnix()
	for data in entries
		if co_Ready(data, now)
			return true
	return false
}

co_Save(data, stamp?) {
	global
	if !IsSet(stamp)
		stamp := nowUnix()
	if data.HasOwnProp("SessionOnly") {
		data.LastRun := stamp
		return
	}
	%data.Last% := stamp
	IniWrite stamp, "settings\nm_config.ini", data.Section, data.Last
}

co_Travel(data) {
	nm_gotoCollect(data.Path, !data.HasOwnProp("WaitEnd") || data.WaitEnd)
}

co_PassPrompt(passType, offsetY) {
	global OCREngine
	w := Min(windowWidth, Max(400, windowWidth // 3))
	h := Min(windowHeight - offsetY, Max(125, windowHeight // 6))
	if !OCREngine || w <= 0 || h <= 0
		return ""

	pBMScreen := Gdip_BitmapFromScreen(windowX + (windowWidth - w) // 2 "|" windowY + offsetY "|" w "|" h)
	try text := OCREngine.ReadFromGpBitmap(pBMScreen).Text
	catch
		return ""
	finally Gdip_DisposeImage(pBMScreen)

	if RegExMatch(text, "i)\bYou\s*Already\s*Have\s*[1Il][0O]\s*or\s*More\s*" passType "\s*Passes\b")
		return "full"
	if RegExMatch(text, "i)\bFree\s*" passType "\s*Pass\s*Dispenser\s*\(?\s*[\dIlO]{1,2}(?:\s*:\s*[\dIlO]{2}){1,2}\b")
		return "cooldown"

	return ""
}