nm_importConfig()
{
	global
	local config := Map() ; store default values, these are loaded initially

	config["Settings"] := Map("GuiTheme", "MacLion3"
		, "AlwaysOnTop", 0
		, "MoveSpeedNum", 28
		, "MoveMethod", "Cannon"
		, "SprinklerType", "Supreme"
		, "ConvertBalloon", "Gather"
		, "ConvertMins", 30
		, "LastConvertBalloon", 1
		, "DisableToolUse", 0
		, "AnnounceGuidingStar", 0
		, "NewWalk", 1
		, "HiveSlot", 6
		, "HiveBees", 50
		, "PrivServer", ""
		, "FallbackServer1", ""
		, "FallbackServer2", ""
		, "FallbackServer3", ""
		, "ReconnectMethod", "Deeplink"
		, "ClaimMethod", "ToSlot"
		, "ReconnectInterval", ""
		, "ReconnectHour", ""
		, "ReconnectMin", ""
		, "PublicFallback", 1
		, "GuiX", ""
		, "GuiY", ""
		, "GuiTransparency", 0
		, "BuffDetectReset", 0
		, "ClickCount", 1000
		, "ClickDelay", 10
		, "ClickMode", 1
		, "ClickDuration", 50
		, "KeyDelay", 20
		, "StartHotkey", "F1"
		, "PauseHotkey", "F2"
		, "StopHotkey", "F3"
		, "AutoClickerHotkey", "F4"
		, "TimersHotkey", "F5"
		, "ShowOnPause", 0
		, "IgnoreUpdateVersion", ""
		, "IgnoreIncorrectRobloxSettings", 0
		, "IgnoreTouchscreen", 0
		, "IgnoreHDR", 0
		, "FDCWarn", 1
		, "priorityListNumeric", 12345678
		, "EnableBeesmasTime", 0
		, "HideErrors", 1
		, "DebugHotkey", "F6"
		, "ReleaseChannel", "Stable"
	)

	config["Status"] := Map("StatusLogReverse", 0
		, "TotalRuntime", 0
		, "SessionRuntime", 0
		, "TotalGatherTime", 0
		, "SessionGatherTime", 0
		, "TotalConvertTime", 0
		, "SessionConvertTime", 0
		, "TotalViciousKills", 0
		, "SessionViciousKills", 0
		, "TotalBossKills", 0
		, "SessionBossKills", 0
		, "TotalBugKills", 0
		, "SessionBugKills", 0
		, "TotalPlantersCollected", 0
		, "SessionPlantersCollected", 0
		, "TotalQuestsComplete", 0
		, "SessionQuestsComplete", 0
		, "TotalDisconnects", 0
		, "SessionDisconnects", 0
		, "DiscordMode", 0
		, "DiscordCheck", 0
		, "Webhook", ""
		, "BotToken", ""
		, "MainChannelCheck", 1
		, "MainChannelID", ""
		, "ReportChannelCheck", 1
		, "ReportChannelID", ""
		, "WebhookEasterEgg", 0
		, "ssCheck", 0
		, "ssDebugging", 0
		, "CriticalSSCheck", 1
		, "AmuletSSCheck", 1
		, "MachineSSCheck", 1
		, "BalloonSSCheck", 1
		, "ViciousSSCheck", 1
		, "DeathSSCheck", 1
		, "PlanterSSCheck", 1
		, "HoneySSCheck", 0
		, "criticalCheck", 0
		, "discordUID", ""
		, "discordUIDCommands", ""
		, "CriticalErrorPingCheck", 1
		, "DisconnectPingCheck", 1
		, "GameFrozenPingCheck", 1
		, "PhantomPingCheck", 1
		, "UnexpectedDeathPingCheck", 0
		, "EmergencyBalloonPingCheck", 0
		, "commandPrefix", "?"
		, "NightAnnouncementCheck", 0
		, "NightAnnouncementName", ""
		, "NightAnnouncementPingID", ""
		, "NightAnnouncementWebhook", ""
		, "DebugLogEnabled", 1
		, "SessionTotalHoney", 0
		, "HoneyAverage", 0
		, "HoneyUpdateSSCheck", 1)

	config["Gather"] := Map("FieldName1", "Sunflower"
		, "FieldName2", "None"
		, "FieldName3", "None"
		, "FieldPattern1", "Squares"
		, "FieldPattern2", "Lines"
		, "FieldPattern3", "Lines"
		, "FieldPatternSize1", "M"
		, "FieldPatternSize2", "M"
		, "FieldPatternSize3", "M"
		, "FieldPatternReps1", 3
		, "FieldPatternReps2", 3
		, "FieldPatternReps3", 3
		, "FieldPatternShift1", 0
		, "FieldPatternShift2", 0
		, "FieldPatternShift3", 0
		, "FieldPatternInvertFB1", 0
		, "FieldPatternInvertFB2", 0
		, "FieldPatternInvertFB3", 0
		, "FieldPatternInvertLR1", 0
		, "FieldPatternInvertLR2", 0
		, "FieldPatternInvertLR3", 0
		, "FieldUntilMins1", 20
		, "FieldUntilMins2", 15
		, "FieldUntilMins3", 15
		, "FieldUntilPack1", 95
		, "FieldUntilPack2", 95
		, "FieldUntilPack3", 95
		, "FieldReturnType1", "Walk"
		, "FieldReturnType2", "Walk"
		, "FieldReturnType3", "Walk"
		, "FieldSprinklerLoc1", "Center"
		, "FieldSprinklerLoc2", "Center"
		, "FieldSprinklerLoc3", "Center"
		, "FieldSprinklerDist1", 10
		, "FieldSprinklerDist2", 10
		, "FieldSprinklerDist3", 10
		, "FieldRotateDirection1", "None"
		, "FieldRotateDirection2", "None"
		, "FieldRotateDirection3", "None"
		, "FieldRotateTimes1", 1
		, "FieldRotateTimes2", 1
		, "FieldRotateTimes3", 1
		, "FieldDriftCheck1", 1
		, "FieldDriftCheck2", 1
		, "FieldDriftCheck3", 1
		, "CurrentFieldNum", 1)

	config["Collect"] := Map("ClockCheck", 1
		, "LastClock", 1
		, "MondoBuffCheck", 0
		, "MondoAction", "Buff"
		, "MondoLootDirection", "Random"
		, "LastMondoBuff", 1
		, "AntPassCheck", 0
		, "AntPassBuyCheck", 0
		, "AntPassAction", "Pass"
		, "LastAntPass", 1
		, "RoboPassCheck", 0
		, "LastRoboPass", 1
		, "HoneystormCheck", 0
		, "LastHoneystorm", 1
		, "HoneyDisCheck", 0
		, "LastHoneyDis", 1
		, "TreatDisCheck", 0
		, "LastTreatDis", 1
		, "BlueberryDisCheck", 0
		, "LastBlueberryDis", 1
		, "StrawberryDisCheck", 0
		, "LastStrawberryDis", 1
		, "CoconutDisCheck", 0
		, "LastCoconutDis", 1
		, "RoyalJellyDisCheck", 0
		, "LastRoyalJellyDis", 1
		, "GlueDisCheck", 0
		, "LastGlueDis", 1
		, "LastBlueBoost", 1
		, "LastRedBoost", 1
		, "LastMountainBoost", 1
		, "BeesmasGatherInterruptCheck", 0
		, "StockingsCheck", 0
		, "LastStockings", 1
		, "WreathCheck", 0
		, "LastWreath", 1
		, "FeastCheck", 0
		, "LastFeast", 1
		, "RBPDelevelCheck", 0
		, "LastRBPDelevel", 1
		, "GingerbreadCheck", 0
		, "LastGingerbread", 1
		, "SnowMachineCheck", 0
		, "LastSnowMachine", 1
		, "CandlesCheck", 0
		, "LastCandles", 1
		, "SamovarCheck", 0
		, "LastSamovar", 1
		, "LidArtCheck", 0
		, "LastLidArt", 1
		, "GummyBeaconCheck", 0
		, "LastGummyBeacon", 1
		, "MonsterRespawnTime", 0
		, "BugrunInterruptCheck", 0
		, "BugrunLadybugsCheck", 0
		, "BugrunLadybugsLoot", 0
		, "LastBugrunLadybugs", 1
		, "BugrunRhinoBeetlesCheck", 0
		, "BugrunRhinoBeetlesLoot", 0
		, "LastBugrunRhinoBeetles", 1
		, "BugrunSpiderCheck", 0
		, "BugrunSpiderLoot", 0
		, "LastBugrunSpider", 1
		, "BugrunMantisCheck", 0
		, "BugrunMantisLoot", 0
		, "LastBugrunMantis", 1
		, "BugrunScorpionsCheck", 0
		, "BugrunScorpionsLoot", 0
		, "LastBugrunScorpions", 1
		, "BugrunWerewolfCheck", 0
		, "BugrunWerewolfLoot", 0
		, "LastBugrunWerewolf", 1
		, "TunnelBearCheck", 0
		, "TunnelBearBabyCheck", 0
		, "LastTunnelBear", 1
		, "KingBeetleCheck", 0
		, "KingBeetleBabyCheck", 0
		, "KingBeetleAmuletMode", 1
		, "LastKingBeetle", 1
		, "InputSnailHealth", 100.00
		, "SnailTime", 15
		, "InputChickHealth", 100.00
		, "ChickLevel", 10
		, "ChickTime", 15
		, "StumpSnailCheck", 0
		, "ShellAmuletMode", 1
		, "LastStumpSnail", 1
		, "CommandoCheck", 0
		, "LastCommando", 1
		, "CocoCrabCheck", 0
		, "LastCocoCrab", 1
		, "StingerCheck", 0
		, "StingerPepperCheck", 1
		, "StingerMountainTopCheck", 1
		, "StingerRoseCheck", 1
		, "StingerCactusCheck", 1
		, "StingerSpiderCheck", 1
		, "StingerCloverCheck", 1
		, "StingerDailyBonusCheck", 0
		, "VBLastKilled", 1
		, "MondoSecs", 120
		, "NormalMemoryMatchCheck", 0
		, "LastNormalMemoryMatch", 1
		, "MegaMemoryMatchCheck", 0
		, "LastMegaMemoryMatch", 1
		, "ExtremeMemoryMatchCheck", 0
		, "LastExtremeMemoryMatch", 1
		, "NightMemoryMatchCheck", 0
		, "LastNightMemoryMatch", 1
		, "WinterMemoryMatchCheck", 0
		, "LastWinterMemoryMatch", 1
		, "MicroConverterMatchIgnore", 0
		, "SunflowerSeedMatchIgnore", 0
		, "JellyBeanMatchIgnore", 0
		, "RoyalJellyMatchIgnore", 0
		, "TicketMatchIgnore", 0
		, "CyanTrimMatchIgnore", 0
		, "OilMatchIgnore", 0
		, "StrawberryMatchIgnore", 0
		, "CoconutMatchIgnore", 0
		, "TropicalDrinkMatchIgnore", 0
		, "RedExtractMatchIgnore", 0
		, "MagicBeanMatchIgnore", 0
		, "PineappleMatchIgnore", 0
		, "StarJellyMatchIgnore", 0
		, "EnzymeMatchIgnore", 0
		, "BlueExtractMatchIgnore", 0
		, "GumdropMatchIgnore", 0
		, "FieldDiceMatchIgnore", 0
		, "MoonCharmMatchIgnore", 0
		, "BlueberryMatchIgnore", 0
		, "GlitterMatchIgnore", 0
		, "StingerMatchIgnore", 0
		, "TreatMatchIgnore", 0
		, "GlueMatchIgnore", 0
		, "CloudVialMatchIgnore", 0
		, "SoftWaxMatchIgnore", 0
		, "HardWaxMatchIgnore", 0
		, "SwirledWaxMatchIgnore", 0
		, "NightBellMatchIgnore", 0
		, "HoneysuckleMatchIgnore", 0
		, "SuperSmoothieMatchIgnore", 0
		, "SmoothDiceMatchIgnore", 0
		, "NeonberryMatchIgnore", 0
		, "GingerbreadMatchIgnore", 0
		, "SilverEggMatchIgnore", 0
		, "GoldEggMatchIgnore", 0
		, "DiamondEggMatchIgnore", 0
		, "MemoryMatchInterruptCheck", 0
		, "StickerPrinterCheck", 0
		, "LastStickerPrinter", 1
		, "StickerPrinterEgg", "Basic")

	config["Shrine"] := Map("ShrineCheck", 0
		, "LastShrine", 1
		, "ShrineAmount1", 0
		, "ShrineAmount2", 0
		, "ShrineItem1", "None"
		, "ShrineItem2", "None"
		, "ShrineIndex1", 1
		, "ShrineIndex2", 1
		, "ShrineRot", 1)

	config["Blender"] := Map("BlenderRot", 1
		, "BlenderCheck", 1
		, "TimerInterval", 0
		, "BlenderItem1", "None"
		, "BlenderItem2", "None"
		, "BlenderItem3", "None"
		, "BlenderAmount1", 0
		, "BlenderAmount2", 0
		, "BlenderAmount3", 0
		, "BlenderIndex1", 1
		, "BlenderIndex2", 1
		, "BlenderIndex3", 1
		, "BlenderTime1", 0
		, "BlenderTime2", 0
		, "BlenderTime3", 0
		, "BlenderEnd",  0
		, "LastBlenderRot", 1
		, "BlenderCount1", 0
		, "BlenderCount2", 0
		, "BlenderCount3", 0)

	config["Boost"] := Map("FieldBoostStacks", 0
		, "FieldBooster1", "None"
		, "FieldBooster2", "None"
		, "FieldBooster3", "None"
		, "BoostChaserCheck", 0
		, "HotbarWhile2", "Never"
		, "HotbarWhile3", "Never"
		, "HotbarWhile4", "Never"
		, "HotbarWhile5", "Never"
		, "HotbarWhile6", "Never"
		, "HotbarWhile7", "Never"
		, "FieldBoosterMins", 15
		, "HotbarTime2", 900
		, "HotbarTime3", 900
		, "HotbarTime4", 900
		, "HotbarTime5", 900
		, "HotbarTime6", 900
		, "HotbarTime7", 900
		, "HotbarMax2", 0
		, "HotbarMax3", 0
		, "HotbarMax4", 0
		, "HotbarMax5", 0
		, "HotbarMax6", 0
		, "HotbarMax7", 0
		, "LastHotkey2", 1
		, "LastHotkey3", 1
		, "LastHotkey4", 1
		, "LastHotkey5", 1
		, "LastHotkey6", 1
		, "LastHotkey7", 1
		, "LastWhirligig", 1
		, "LastEnzymes", 1
		, "LastGlitter", 1
		, "LastMicroConverter", 1
		, "LastGuid", 1
		, "AutoFieldBoostActive", 0
		, "AutoFieldBoostRefresh", 12.5
		, "AFBDiceEnable", 0
		, "AFBGlitterEnable", 0
		, "AFBFieldEnable", 0
		, "AFBDiceHotbar", "None"
		, "AFBGlitterHotbar", "None"
		, "AFBDiceLimitEnable", 1
		, "AFBGlitterLimitEnable", 1
		, "AFBHoursLimitEnable", 0
		, "AFBDiceLimit", 1
		, "AFBGlitterLimit", 1
		, "AFBHoursLimit", .01
		, "FieldLastBoosted", 1
		, "FieldLastBoostedBy", "None"
		, "FieldNextBoostedBy", "None"
		, "AFBdiceUsed", 0
		, "AFBglitterUsed", 0
		, "BlueFlowerBoosterCheck", 1
		, "BambooBoosterCheck", 1
		, "PineTreeBoosterCheck", 1
		, "DandelionBoosterCheck", 1
		, "SunflowerBoosterCheck", 1
		, "CloverBoosterCheck", 1
		, "SpiderBoosterCheck", 1
		, "PineappleBoosterCheck", 1
		, "CactusBoosterCheck", 1
		, "PumpkinBoosterCheck", 1
		, "MushroomBoosterCheck", 1
		, "StrawberryBoosterCheck", 1
		, "RoseBoosterCheck", 1
		, "PepperBoosterCheck", 1
		, "StumpBoosterCheck", 1
		, "CoconutBoosterCheck", 0
		, "StickerStackCheck", 0
		, "LastStickerStack", 1
		, "StickerStackItem", "Tickets"
		, "StickerStackMode", 0
		, "StickerStackTimer", 900
		, "StickerStackHive", 0
		, "StickerStackCub", 0
		, "StickerStackVoucher", 0)

	config["Quests"] := Map("QuestGatherMins", 5
		, "QuestGatherReturnBy", "Walk"
		, "QuestBoostCheck", 0
		, "PolarQuestCheck", 0
		, "PolarQuestGatherInterruptCheck", 1
		, "PolarQuestProgress", "Unknown"
		, "HoneyQuestCheck", 0
		, "HoneyQuestProgress", "Unknown"
		, "BlackQuestCheck", 0
		, "BlackQuestProgress", "Unknown"
		, "LastBlackQuest", 1
		, "BrownQuestCheck", 0
		, "BrownQuestProgress", "Unknown"
		, "LastBrownQuest", 1
		, "BuckoQuestCheck", 0
		, "BuckoQuestGatherInterruptCheck", 1
		, "BuckoQuestProgress", "Unknown"
		, "RileyQuestCheck", 0
		, "RileyQuestGatherInterruptCheck", 1
		, "RileyQuestProgress", "Unknown")

	config["Planters"] := Map("LastComfortingField", "None"
		, "LastRefreshingField", "None"
		, "LastSatisfyingField", "None"
		, "LastMotivatingField", "None"
		, "LastInvigoratingField", "None"
		, "MPlanterGatherA", 0
		, "MPlanterGather1", 0
		, "MPlanterGather2", 0
		, "MPlanterGather3", 0
		, "MPlanterHold1", 0
		, "MPlanterHold2", 0
		, "MPlanterHold3", 0
		, "MPlanterSmoking1", 0
		, "MPlanterSmoking2", 0
		, "MPlanterSmoking3", 0
		, "MPuffModeA", 0
		, "MPuffMode1", 0
		, "MPuffMode2", 0
		, "MPuffMode3", 0
		, "MConvertFullBagHarvest", 0
		, "MGatherPlanterLoot", 1
		, "PlanterHarvestNow1", 0
		, "PlanterHarvestNow2", 0
		, "PlanterHarvestNow3", 0
		, "PlanterSS1", 0
		, "PlanterSS2", 0
		, "PlanterSS3", 0
		, "LastPlanterGatherSlot", 3
		, "PlanterName1", "None"
		, "PlanterName2", "None"
		, "PlanterName3", "None"
		, "PlanterField1", "None"
		, "PlanterField2", "None"
		, "PlanterField3", "None"
		, "PlanterHarvestTime1", 2147483647
		, "PlanterHarvestTime2", 2147483647
		, "PlanterHarvestTime3", 2147483647
		, "PlanterNectar1", "None"
		, "PlanterNectar2", "None"
		, "PlanterNectar3", "None"
		, "PlanterEstPercent1", 0
		, "PlanterEstPercent2", 0
		, "PlanterEstPercent3", 0
		, "PlanterGlitter1", 0
		, "PlanterGlitter2", 0
		, "PlanterGlitter3", 0
		, "PlanterGlitterC1", 0
		, "PlanterGlitterC2", 0
		, "PlanterGlitterC3", 0
		, "PlanterHarvestFull1", ""
		, "PlanterHarvestFull2", ""
		, "PlanterHarvestFull3", ""
		, "PlanterManualCycle1", 1
		, "PlanterManualCycle2", 1
		, "PlanterManualCycle3", 1
		, "PlanterMode", 0
		, "nPreset", "Blue"
		, "MaxAllowedPlanters", 3
		, "n1priority", "Comforting"
		, "n2priority", "Motivating"
		, "n3priority", "Satisfying"
		, "n4priority", "Refreshing"
		, "n5priority", "Invigorating"
		, "n1minPercent", 70
		, "n2minPercent", 80
		, "n3minPercent", 80
		, "n4minPercent", 80
		, "n5minPercent", 40
		, "HarvestInterval", 2
		, "AutomaticHarvestInterval", 0
		, "HarvestFullGrown", 0
		, "GotoPlanterField", 0
		, "GatherFieldSipping", 0
		, "ConvertFullBagHarvest", 0
		, "GatherPlanterLoot", 1
		, "PlasticPlanterCheck", 1
		, "CandyPlanterCheck", 1
		, "BlueClayPlanterCheck", 1
		, "RedClayPlanterCheck", 1
		, "TackyPlanterCheck", 1
		, "PesticidePlanterCheck", 1
		, "HeatTreatedPlanterCheck", 0
		, "HydroponicPlanterCheck", 0
		, "PetalPlanterCheck", 0
		, "PaperPlanterCheck", 0
		, "TicketPlanterCheck", 0
		, "PlanterOfPlentyCheck", 0
		, "BambooFieldCheck", 0
		, "BlueFlowerFieldCheck", 1
		, "CactusFieldCheck", 1
		, "CloverFieldCheck", 1
		, "CoconutFieldCheck", 0
		, "DandelionFieldCheck", 1
		, "MountainTopFieldCheck", 0
		, "MushroomFieldCheck", 0
		, "PepperFieldCheck", 1
		, "PineTreeFieldCheck", 1
		, "PineappleFieldCheck", 1
		, "PumpkinFieldCheck", 0
		, "RoseFieldCheck", 1
		, "SpiderFieldCheck", 1
		, "StrawberryFieldCheck", 1
		, "StumpFieldCheck", 0
		, "SunflowerFieldCheck", 1
		, "TimerGuiTransparency", 0
		, "TimerX", 150
		, "TimerY", 150
		, "TimersOpen", 0)

	local k, v, i, j
	for k,v in config ; load the default values as globals, will be overwritten if a new value exists when reading
		for i,j in v
			%i% := j

	local inipath := A_WorkingDir "\settings\nm_config.ini"

	if FileExist(inipath) ; update default values with new ones read from any existing .ini
		nm_ReadIni(inipath)

	local ini := ""
	for k,v in config ; overwrite any existing .ini with updated one with all new keys and old values
	{
		ini .= "[" k "]`r`n"
		for i in v
			ini .= i "=" %i% "`r`n"
		ini .= "`r`n"
	}

	local file := FileOpen(inipath, "w-d")
	file.Write(ini), file.Close()
}

nm_ReadIni(path)
{
	global
	local ini, str, c, p, k, v

	ini := FileOpen(path, "r"), str := ini.Read(), ini.Close()
	Loop Parse str, "`n", "`r" A_Space A_Tab
	{
		switch (c := SubStr(A_LoopField, 1, 1))
		{
			; ignore comments and section names
			case "[",";":
			continue

			default:
			if (p := InStr(A_LoopField, "="))
				try k := SubStr(A_LoopField, 1, p-1), %k% := IsInteger(v := SubStr(A_LoopField, p+1)) ? Integer(v) : v
		}
	}
}

nm_importFieldDefaults()
{
	global FieldDefault := Map()
	FieldDefault.CaseSense := 0

	FieldDefault["Sunflower"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 4
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Upper Left"
		, "distance", 8
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Dandelion"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 6
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Upper Left"
		, "distance", 10
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Mushroom"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 2
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Upper Left"
		, "distance", 8
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Blue Flower"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 7
		, "camera", "Right"
		, "turns", 2
		, "sprinkler", "Center"
		, "distance", 1
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	FieldDefault["Clover"] := Map("pattern", "Stationary"
		, "size", "S"
		, "width", 1
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Center"
		, "distance", 1
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	FieldDefault["Spider"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 1
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Upper Left"
		, "distance", 6
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Strawberry"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 1
		, "camera", "Right"
		, "turns", 2
		, "sprinkler", "Upper Right"
		, "distance", 6
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Bamboo"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 3
		, "camera", "Left"
		, "turns", 2
		, "sprinkler", "Upper Left"
		, "distance", 4
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Pineapple"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 1
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Upper Left"
		, "distance", 8
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Stump"] := Map("pattern", "Stationary"
		, "size", "S"
		, "width", 1
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Center"
		, "distance", 1
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	FieldDefault["Cactus"] := Map("pattern", "Stationary"
		, "size", "S"
		, "width", 1
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Center"
		, "distance", 1
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	FieldDefault["Pumpkin"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 5
		, "camera", "Right"
		, "turns", 2
		, "sprinkler", "Right"
		, "distance", 8
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Pine Tree"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 3
		, "camera", "Left"
		, "turns", 2
		, "sprinkler", "Upper Left"
		, "distance", 7
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	FieldDefault["Rose"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 1
		, "camera", "Left"
		, "turns", 4
		, "sprinkler", "Lower Right"
		, "distance", 10
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Mountain Top"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 3
		, "camera", "Left"
		, "turns", 4
		, "sprinkler", "Lower Left"
		, "distance", 5
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	FieldDefault["Coconut"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 3
		, "camera", "Right"
		, "turns", 2
		, "sprinkler", "Right"
		, "distance", 6
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 1)

	FieldDefault["Pepper"] := Map("pattern", "CornerXSnake"
		, "size", "M"
		, "width", 5
		, "camera", "None"
		, "turns", 1
		, "sprinkler", "Upper Right"
		, "distance", 7
		, "percent", 95
		, "gathertime", 10
		, "convert", "Walk"
		, "drift", 0
		, "shiftlock", 0
		, "invertFB", 0
		, "invertLR", 0)

	global StandardFieldDefault := ObjFullyClone(FieldDefault)

	inipath := A_WorkingDir "\settings\field_config.ini"

	if FileExist(inipath) ; update default values with new ones read from any existing .ini
		nm_LoadFieldDefaults()

	; reset pattern to default if not exist
	global FieldPattern1, FieldPattern2, FieldPattern3
	loop 3 {
		i := A_Index
		if (FieldName%i% != "None") {
			for pattern in patternlist
				if (pattern = FieldPattern%i%)
					continue 2
			FieldPattern%i% := FieldDefault[FieldName%i%]["pattern"]
		}
	}

	ini := ""
	for k,v in FieldDefault ; overwrite any existing .ini with updated one with all new keys and old values
	{
		ini .= "[" k "]`r`n"
		for i,j in v
			ini .= i "=" j "`r`n"
		ini .= "`r`n"
	}
	file := FileOpen(inipath, "w-d"), file.Write(ini), file.Close()
}

nm_LoadFieldDefaults()
{
	global FieldDefault

	ini := FileOpen(A_WorkingDir "\settings\field_config.ini", "r"), str := ini.Read(), ini.Close()
	Loop Parse str, "`n", "`r" A_Space A_Tab
	{
		switch (c := SubStr(A_LoopField, 1, 1))
		{
			; ignore comments and section names
			case "[":
			s := SubStr(A_LoopField, 2, -1)

			case ";":
			continue

			default:
			if (p := InStr(A_LoopField, "="))
				k := SubStr(A_LoopField, 1, p-1), FieldDefault[s][k] := SubStr(A_LoopField, p+1)
		}
	}
}

nm_importManualPlanters()
{
	global
	local ManualPlanters := Map()

	ManualPlanters["General"] := Map("MHarvestInterval", "2 hours")

	ManualPlanters["Slot 1"] := Map("MSlot1Cycle1Planter", ""
		, "MSlot1Cycle2Planter", ""
		, "MSlot1Cycle3Planter", ""
		, "MSlot1Cycle4Planter", ""
		, "MSlot1Cycle5Planter", ""
		, "MSlot1Cycle6Planter", ""
		, "MSlot1Cycle7Planter", ""
		, "MSlot1Cycle8Planter", ""
		, "MSlot1Cycle9Planter", ""
		, "MSlot1Cycle1Field", ""
		, "MSlot1Cycle2Field", ""
		, "MSlot1Cycle3Field", ""
		, "MSlot1Cycle4Field", ""
		, "MSlot1Cycle5Field", ""
		, "MSlot1Cycle6Field", ""
		, "MSlot1Cycle7Field", ""
		, "MSlot1Cycle8Field", ""
		, "MSlot1Cycle9Field", ""
		, "MSlot1Cycle1Glitter", 0
		, "MSlot1Cycle2Glitter", 0
		, "MSlot1Cycle3Glitter", 0
		, "MSlot1Cycle4Glitter", 0
		, "MSlot1Cycle5Glitter", 0
		, "MSlot1Cycle6Glitter", 0
		, "MSlot1Cycle7Glitter", 0
		, "MSlot1Cycle8Glitter", 0
		, "MSlot1Cycle9Glitter", 0
		, "MSlot1Cycle1AutoFull", "Timed"
		, "MSlot1Cycle2AutoFull", "Timed"
		, "MSlot1Cycle3AutoFull", "Timed"
		, "MSlot1Cycle4AutoFull", "Timed"
		, "MSlot1Cycle5AutoFull", "Timed"
		, "MSlot1Cycle6AutoFull", "Timed"
		, "MSlot1Cycle7AutoFull", "Timed"
		, "MSlot1Cycle8AutoFull", "Timed"
		, "MSlot1Cycle9AutoFull", "Timed")

	ManualPlanters["Slot 2"] := Map("MSlot2Cycle1Planter", ""
		, "MSlot2Cycle2Planter", ""
		, "MSlot2Cycle3Planter", ""
		, "MSlot2Cycle4Planter", ""
		, "MSlot2Cycle5Planter", ""
		, "MSlot2Cycle6Planter", ""
		, "MSlot2Cycle7Planter", ""
		, "MSlot2Cycle8Planter", ""
		, "MSlot2Cycle9Planter", ""
		, "MSlot2Cycle1Field", ""
		, "MSlot2Cycle2Field", ""
		, "MSlot2Cycle3Field", ""
		, "MSlot2Cycle4Field", ""
		, "MSlot2Cycle5Field", ""
		, "MSlot2Cycle6Field", ""
		, "MSlot2Cycle7Field", ""
		, "MSlot2Cycle8Field", ""
		, "MSlot2Cycle9Field", ""
		, "MSlot2Cycle1Glitter", 0
		, "MSlot2Cycle2Glitter", 0
		, "MSlot2Cycle3Glitter", 0
		, "MSlot2Cycle4Glitter", 0
		, "MSlot2Cycle5Glitter", 0
		, "MSlot2Cycle6Glitter", 0
		, "MSlot2Cycle7Glitter", 0
		, "MSlot2Cycle8Glitter", 0
		, "MSlot2Cycle9Glitter", 0
		, "MSlot2Cycle1AutoFull", "Timed"
		, "MSlot2Cycle2AutoFull", "Timed"
		, "MSlot2Cycle3AutoFull", "Timed"
		, "MSlot2Cycle4AutoFull", "Timed"
		, "MSlot2Cycle5AutoFull", "Timed"
		, "MSlot2Cycle6AutoFull", "Timed"
		, "MSlot2Cycle7AutoFull", "Timed"
		, "MSlot2Cycle8AutoFull", "Timed"
		, "MSlot2Cycle9AutoFull", "Timed")

	ManualPlanters["Slot 3"] := Map("MSlot3Cycle1Planter", ""
		, "MSlot3Cycle2Planter", ""
		, "MSlot3Cycle3Planter", ""
		, "MSlot3Cycle4Planter", ""
		, "MSlot3Cycle5Planter", ""
		, "MSlot3Cycle6Planter", ""
		, "MSlot3Cycle7Planter", ""
		, "MSlot3Cycle8Planter", ""
		, "MSlot3Cycle9Planter", ""
		, "MSlot3Cycle1Field", ""
		, "MSlot3Cycle2Field", ""
		, "MSlot3Cycle3Field", ""
		, "MSlot3Cycle4Field", ""
		, "MSlot3Cycle5Field", ""
		, "MSlot3Cycle6Field", ""
		, "MSlot3Cycle7Field", ""
		, "MSlot3Cycle8Field", ""
		, "MSlot3Cycle9Field", ""
		, "MSlot3Cycle1Glitter", 0
		, "MSlot3Cycle2Glitter", 0
		, "MSlot3Cycle3Glitter", 0
		, "MSlot3Cycle4Glitter", 0
		, "MSlot3Cycle5Glitter", 0
		, "MSlot3Cycle6Glitter", 0
		, "MSlot3Cycle7Glitter", 0
		, "MSlot3Cycle8Glitter", 0
		, "MSlot3Cycle9Glitter", 0
		, "MSlot3Cycle1AutoFull", "Timed"
		, "MSlot3Cycle2AutoFull", "Timed"
		, "MSlot3Cycle3AutoFull", "Timed"
		, "MSlot3Cycle4AutoFull", "Timed"
		, "MSlot3Cycle5AutoFull", "Timed"
		, "MSlot3Cycle6AutoFull", "Timed"
		, "MSlot3Cycle7AutoFull", "Timed"
		, "MSlot3Cycle8AutoFull", "Timed"
		, "MSlot3Cycle9AutoFull", "Timed")

	local k, v, i, j
	for k,v in ManualPlanters ; load the default values as globals, will be overwritten if a new value exists when reading
		for i,j in v
			%i% := j

	local inipath := PlanterRules.ManualConfig

	if FileExist(inipath)
		nm_ReadIni(inipath)

	local ini := ""
	for k,v in ManualPlanters ; overwrite any existing .ini with updated one with all new keys and old values
	{
		ini .= "[" k "]`r`n"
		for i in v
			ini .= i "=" %i% "`r`n"
		ini .= "`r`n"
	}
	local file := FileOpen(inipath, "w-d")
	file.Write(ini), file.Close()
}
