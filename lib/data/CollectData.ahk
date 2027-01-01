/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

; AHK requires declarations for settings accessed by dynamic name.
global ClockCheck, LastClock, BlenderCheck, AntPassCheck, LastAntPass
global RoboPassCheck, LastRoboPass, HoneyDisCheck, LastHoneyDis, TreatDisCheck, LastTreatDis
global BlueberryDisCheck, LastBlueberryDis, StrawberryDisCheck, LastStrawberryDis, CoconutDisCheck, LastCoconutDis
global GlueDisCheck, LastGlueDis, RoyalJellyDisCheck, LastRoyalJellyDis, StockingsCheck, LastStockings
global FeastCheck, LastFeast, GingerbreadCheck, LastGingerbread, SnowMachineCheck, LastSnowMachine
global CandlesCheck, LastCandles, SamovarCheck, LastSamovar, LidArtCheck, LastLidArt
global GummyBeaconCheck, LastGummyBeacon, RBPDelevelCheck, LastRBPDelevel, WinterMemoryMatchCheck, LastWinterMemoryMatch
global NormalMemoryMatchCheck, LastNormalMemoryMatch, MegaMemoryMatchCheck, LastMegaMemoryMatch, ExtremeMemoryMatchCheck, LastExtremeMemoryMatch
global HoneystormCheck, LastHoneystorm, HoneySSCheck, StickerPrinterCheck, LastStickerPrinter
global WreathCheck, LastWreath, NightMemoryMatchCheck, LastNightMemoryMatch, StickerStackCheck, LastStickerStack
global ShrineCheck, LastShrine
global BlenderTime1, BlenderTime2, BlenderTime3, LastBlenderRot, AntPassAction, AntPassBuyCheck, StickerPrinterEgg, StickerStackTimer

CollectData := Map()
CollectData.CaseSense := false

; Machines
CollectData["Clock"] := {Name: "Wealth Clock", Path: "clock", Handler: co_Clock,
    Section: "Collect", Check: "ClockCheck", Last: "LastClock", Cooldown: 3600,
    After: "Stockings"}
CollectData["Blender"] := {Name: "Blender", Path: "blender", Handler: co_Blender,
    Section: "Blender", Check: "BlenderCheck", Last: "", Cooldown: "",
    DueKeys: ["BlenderTime1", "BlenderTime2", "BlenderTime3"], IndexKey: "LastBlenderRot"}
CollectData["AntPass"] := {Name: "Ant Pass", Path: "antpass", Handler: co_Ant,
    Section: "Collect", Check: "AntPassCheck", Last: "LastAntPass", Cooldown: 7200,
    Capacity: 10, ActionKey: "AntPassAction", BuyKey: "AntPassBuyCheck"}
CollectData["RoboPass"] := {Name: "Robo Pass", Path: "robopass", Handler: co_RoboPass,
    Section: "Collect", Check: "RoboPassCheck", Last: "LastRoboPass", Cooldown: 79200,
    Capacity: 10}

; Dispensers
CollectData["HoneyDis"] := {Name: "Honey Dispenser", Path: "honeydis", Handler: co_HoneyDis,
    Section: "Collect", Check: "HoneyDisCheck", Last: "LastHoneyDis", Cooldown: 3600}
CollectData["TreatDis"] := {Name: "Treat Dispenser", Path: "treatdis", Handler: co_TreatDis,
    Section: "Collect", Check: "TreatDisCheck", Last: "LastTreatDis", Cooldown: 3600}
CollectData["BlueberryDis"] := {Name: "Blueberry Dispenser", Path: "blueberrydis", Handler: co_BlueberryDis,
    Section: "Collect", Check: "BlueberryDisCheck", Last: "LastBlueberryDis", Cooldown: 14400}
CollectData["StrawberryDis"] := {Name: "Strawberry Dispenser", Path: "strawberrydis", Handler: co_StrawberryDis,
    Section: "Collect", Check: "StrawberryDisCheck", Last: "LastStrawberryDis", Cooldown: 14400}
CollectData["CoconutDis"] := {Name: "Coconut Dispenser", Path: "coconutdis", Handler: co_CoconutDis,
    Section: "Collect", Check: "CoconutDisCheck", Last: "LastCoconutDis", Cooldown: 14400}
CollectData["GlueDis"] := {Name: "Glue Dispenser", Path: "gluedis", Handler: co_GlueDis,
    Section: "Collect", Check: "GlueDisCheck", Last: "LastGlueDis", Cooldown: 79200,
    WaitEnd: false}
CollectData["RoyalJellyDis"] := {Name: "Royal Jelly Dispenser", Path: "royaljellydis", Handler: co_RoyalJellyDis,
    Section: "Collect", Check: "RoyalJellyDisCheck", Last: "LastRoyalJellyDis", Cooldown: 79200,
    NoWalk: true}

; Beesmas
CollectData["Stockings"] := {Name: "Stockings", Path: "stockings", Handler: co_Stockings,
    Section: "Collect", Check: "StockingsCheck", Last: "LastStockings", Cooldown: 3600,
    Beesmas: true, FromClockCooldown: 3580}
CollectData["Feast"] := {Name: "Beesmas Feast", Path: "feast", Handler: co_Feast,
    Section: "Collect", Check: "FeastCheck", Last: "LastFeast", Cooldown: 5400,
    Beesmas: true}
CollectData["Gingerbread"] := {Name: "Gingerbread House", Path: "gingerbread", Handler: co_GingerbreadHouse,
    Section: "Collect", Check: "GingerbreadCheck", Last: "LastGingerbread", Cooldown: 7200,
    Beesmas: true}
CollectData["SnowMachine"] := {Name: "Snow Machine", Path: "snowmachine", Handler: co_SnowMachine,
    Section: "Collect", Check: "SnowMachineCheck", Last: "LastSnowMachine", Cooldown: 7200,
    Beesmas: true, After: "Honeystorm"}
CollectData["Candles"] := {Name: "Candles", Path: "candles", Handler: co_Candles,
    Section: "Collect", Check: "CandlesCheck", Last: "LastCandles", Cooldown: 14400,
    Beesmas: true}
CollectData["Samovar"] := {Name: "Samovar", Path: "samovar", Handler: co_Samovar,
    Section: "Collect", Check: "SamovarCheck", Last: "LastSamovar", Cooldown: 21600,
    Beesmas: true}
CollectData["LidArt"] := {Name: "Lid Art", Path: "lidart", Handler: co_LidArt,
    Section: "Collect", Check: "LidArtCheck", Last: "LastLidArt", Cooldown: 28800,
    Beesmas: true}
CollectData["GummyBeacon"] := {Name: "Gummy Beacon", Path: "gummybeacon", Handler: co_GummyBeacon,
    Section: "Collect", Check: "GummyBeaconCheck", Last: "LastGummyBeacon", Cooldown: 28800,
    Beesmas: true, NoWalk: true}
CollectData["RBPDelevel"] := {Name: "RBP De-Level", Path: "rbpdelevel", Handler: co_RBPDelevel,
    Section: "Collect", Check: "RBPDelevelCheck", Last: "LastRBPDelevel", Cooldown: 10800,
    Beesmas: true, NoWalk: true}
CollectData["WinterMemoryMatch"] := {Name: "Winter Memory Match", Path: "wintermm", Handler: co_MemoryMatch,
    Section: "Collect", Check: "WinterMemoryMatchCheck", Last: "LastWinterMemoryMatch", Cooldown: MemoryMatchGames["Winter"].cooldown,
    Beesmas: true, Game: "Winter", WaitEnd: false}

; Memory Match
CollectData["NormalMemoryMatch"] := {Name: "Normal Memory Match", Path: "normalmm", Handler: co_MemoryMatch,
    Section: "Collect", Check: "NormalMemoryMatchCheck", Last: "LastNormalMemoryMatch", Cooldown: MemoryMatchGames["Normal"].cooldown,
    Game: "Normal", WaitEnd: false}
CollectData["MegaMemoryMatch"] := {Name: "Mega Memory Match", Path: "megamm", Handler: co_MemoryMatch,
    Section: "Collect", Check: "MegaMemoryMatchCheck", Last: "LastMegaMemoryMatch", Cooldown: MemoryMatchGames["Mega"].cooldown,
    Game: "Mega", WaitEnd: false}
CollectData["ExtremeMemoryMatch"] := {Name: "Extreme Memory Match", Path: "extrememm", Handler: co_MemoryMatch,
    Section: "Collect", Check: "ExtremeMemoryMatchCheck", Last: "LastExtremeMemoryMatch", Cooldown: MemoryMatchGames["Extreme"].cooldown,
    Game: "Extreme", WaitEnd: false}

; Other
CollectData["Honeystorm"] := {Name: "Honeystorm", Path: "honeystorm", Handler: co_Honeystorm,
    Section: "Collect", Check: "HoneystormCheck", Last: "LastHoneystorm", Cooldown: 14400}
CollectData["HoneyLB"] := {Name: "Daily Honey LB", Path: "honeylb", Handler: co_HoneyLB,
    Section: "Status", Check: "HoneySSCheck", Last: "", Cooldown: 3600,
    UtcHour: 4, SessionOnly: true, LastRun: 1}
CollectData["StickerPrinter"] := {Name: "Sticker Printer", Path: "stickerPrinter", Handler: co_StickerPrinter,
    Section: "Collect", Check: "StickerPrinterCheck", Last: "LastStickerPrinter", Cooldown: 3600,
    EggKey: "StickerPrinterEgg"}

; Outside nm_Collect
CollectData["Wreath"] := {Name: "Honey Wreath", Path: "wreath", Handler: co_Wreath,
    Section: "Collect", Check: "WreathCheck", Last: "LastWreath", Cooldown: 1800,
    Trigger: "WalkBack", Beesmas: true}
CollectData["NightMemoryMatch"] := {Name: "Night Memory Match", Path: "nightmm", Handler: co_MemoryMatch,
    Section: "Collect", Check: "NightMemoryMatchCheck", Last: "LastNightMemoryMatch", Cooldown: MemoryMatchGames["Night"].cooldown,
    Game: "Night", WaitEnd: false, Trigger: "Night"}
CollectData["StickerStack"] := {Name: "Sticker Stack", Path: "stickerstack", Handler: nm_StickerStack,
    Section: "Boost", Check: "StickerStackCheck", Last: "LastStickerStack", Cooldown: "",
    Trigger: "Boost", CooldownKey: "StickerStackTimer"}
CollectData["Shrine"] := {Name: "Wind Shrine", Path: "WindShrine", Handler: nm_shrine,
    Section: "Shrine", Check: "ShrineCheck", Last: "LastShrine", Cooldown: 3600,
    Trigger: "Boost"}

; Map iteration is not scheduling order. Wreath, Night MM and boosts run separately.
CollectData.Order := [
    "Clock", "Blender", "AntPass", "RoboPass",
    "HoneyDis", "TreatDis", "BlueberryDis", "StrawberryDis",
    "CoconutDis", "GlueDis", "RoyalJellyDis",
    "Stockings", "Feast", "Gingerbread", "SnowMachine", "Candles",
    "Samovar", "LidArt", "GummyBeacon", "RBPDelevel", "WinterMemoryMatch",
    "NormalMemoryMatch", "MegaMemoryMatch", "ExtremeMemoryMatch",
    "Honeystorm", "HoneyLB", "StickerPrinter"
]

; Only scheduled activities can interrupt gathering. Winter belongs to both lists.
CollectData.Beesmas := []
CollectData.Matches := []
for collectKey in CollectData.Order {
	if CollectData[collectKey].HasOwnProp("Beesmas")
		CollectData.Beesmas.Push(CollectData[collectKey])
	if CollectData[collectKey].HasOwnProp("Game")
		CollectData.Matches.Push(CollectData[collectKey])
}
