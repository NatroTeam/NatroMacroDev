/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

ba_planter()
{
    global AFBrollingDice, AFBuseGlitter, AFBuseBooster, AutoFieldBoostActive, FieldLastBoosted, FieldLastBoostedBy, FieldBoostStacks, AutoFieldBoostRefresh, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable
    global planternames, nectarnames, CurrentField,
    PlanterName1, PlanterName2, PlanterName3,
    PlanterField1, PlanterField2, PlanterField3,
    PlanterHarvestTime1, PlanterHarvestTime2,
    PlanterHarvestTime3, PlanterNectar1, PlanterNectar2,
    PlanterNectar3, PlanterEstPercent1, PlanterEstPercent2,
    PlanterEstPercent3, ComfortingFields, MotivatingFields,
    SatisfyingFields, RefreshingFields, InvigoratingFields,
    LastComfortingField, LastMotivatingField,
    LastSatisfyingField, LastRefreshingField,
    LastInvigoratingField, MaxAllowedPlanters,
    GotoPlanterField, GatherFieldSipping, LostPlanters,
    GatherFieldBoostedStart, LastGlitter, PlanterMode,
    HarvestInterval, HarvestFullGrown, n1priority,
    n2priority, n3priority, n4priority, n5priority,
    n1minPercent, n2minPercent, n3minPercent,
    n4minPercent, n5minPercent, PlasticPlanterCheck,
    CandyPlanterCheck, BlueClayPlanterCheck,
    RedClayPlanterCheck, TackyPlanterCheck,
    PesticidePlanterCheck, HeatTreatedPlanterCheck,
    HydroponicPlanterCheck, PetalPlanterCheck,
    PaperPlanterCheck, TicketPlanterCheck,
    PlanterOfPlentyCheck, BambooFieldCheck,
    BlueFlowerFieldCheck, CactusFieldCheck,
    CloverFieldCheck, CoconutFieldCheck,
    DandelionFieldCheck, MountainTopFieldCheck,
    MushroomFieldCheck, PepperFieldCheck,
    PineTreeFieldCheck, PineappleFieldCheck,
    PumpkinFieldCheck, RoseFieldCheck, SpiderFieldCheck,
    StrawberryFieldCheck, StumpFieldCheck,
    SunflowerFieldCheck, PlanterSS1, PlanterSS2,
    PlanterSS3, MPlanterHold1, MPlanterHold2,
    MPlanterHold3, MPlanterSmoking1, MPlanterSmoking2,
    MPlanterSmoking3, PlanterData

    if PlanterMode != 2 ; caller should handle this but keep this in anyways.
        return 

    ;reset manual planter disable auto harvest variables to 
    if PlanterMode = 2 
    {
        loop 3
        {
            MPlanterHold%A_Index% := 0
            IniWrite MPlanterHold%A_Index%, "settings\nm_config.ini", "Planters", "MPlanterHold" A_Index
            MPlanterSmoking%A_Index% := 0
            IniWrite MPlanterSmoking%A_Index%, "settings\nm_config.ini", "Planters", "MPlanterSmoking" A_Index
        }
    }

    ;skip over planters in this critical timeframe if AFB is active. It helps avoid the loss of 4x field boost.
	if (AutoFieldBoostActive && (FieldLastBoostedBy="dice") && (nowUnix()-FieldLastBoosted)>360 && (nowUnix()-FieldLastBoosted)<900)
		return

    local Interrupts := ["Night", "Mondo", "GatherBoost"]

    for Interrupt in Interrupts
        if nm_%Interrupt%Interrupt() = True 
            return

    ; Planter screenshots.
    if PlanterSS1 || PlanterSS2 || PlanterSS3 
        nm_planterSS()

    ; Interrupts and preliminary actions all complete now
}

ba_estimatePlacedNectar(nectar)
{
    global PlanterNectar1, PlanterNectar2, PlanterNectar3
    global PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3

    local total := 0

    loop 3 
    {
        slot := A_Index
        if PlanterNectar%slot% = nectar
            total += PlanterEstPercent%slot%
    }

    return total
}

ba_queueHarvests(currentFieldNectar)
{
    global n1priority, n2priority, n3priority, n4priority, n5priority
    global CurrentField, HarvestFullGrown, GatherFieldSipping, AutomaticHarvestInterval
    global PlanterNectar1, PlanterNectar2, PlanterNectar3
    global PlanterField1, PlanterField2, PlanterField3
    global PlanterHarvestTime1, PlanterHarvestTime2, PlanterHarvestTime3

    for nectar in [n1priority, n2priority, n3priority, n4priority, n5priority]
    {
        if nectar = "None"
            break

        estimated := ba_estimatePlacedNectar(nectar)
        current := ba_GetNectarPercent(nectar)
        projected := current + estimated
        sipping := nectar = currentFieldNectar && !HarvestFullGrown && GatherFieldSipping
        overfill := AutomaticHarvestInterval && (current > 99 || (current > 90 && projected > 110) || projected > 120)

        loop 3
        {
            slot := A_Index

            if PlanterNectar%slot% != nectar
                continue

            if (!overfill && !(sipping && PlanterField%slot% != CurrentField))
                continue

            PlanterHarvestTime%slot% := nowUnix() - 1
            IniWrite PlanterHarvestTime%slot%, "settings\nm_config.ini", "Planters", "PlanterHarvestTime" slot
        }
    }
}

ba_harvestPlanter(planterNum)
{
    global PlanterName1, PlanterName2, PlanterName3
    global PlanterField1, PlanterField2, PlanterField3
    global PlanterHarvestNow1, PlanterHarvestNow2, PlanterHarvestNow3
    global BackKey, RightKey, SC_E, HiveBees, MoveSpeedNum
    global TotalPlantersCollected, SessionPlantersCollected
    global HarvestFullGrown, ConvertFullBagHarvest, GatherPlanterLoot, BackpackPercent
    global bitmaps, windowX, windowY, windowWidth

    planterName := PlanterName%planterNum%
    fieldName := PlanterField%planterNum%

    nm_updateAction("Planters")
    nm_setShiftLock(0)

    resetWait := 0
    if (GatherPlanterLoot && fieldName = "Rose"
        || GatherPlanterLoot && fieldName = "Pine Tree"
        || GatherPlanterLoot && fieldName = "Pumpkin"
        || GatherPlanterLoot && fieldName = "Cactus"
        || GatherPlanterLoot && fieldName = "Spider")
        resetWait := Min(20000, (60-HiveBees)*1000)

    nm_Reset(1, resetWait)
    nm_setStatus("Traveling", planterName " (" fieldName ")")
    nm_gotoPlanter(fieldName)
    nm_setStatus("Collecting", planterName " (" fieldName ")")

    foundPlanter := false
    Loop 5 {
        if (nm_imgSearch("e_button.png", 10)[1] = 0) {
            foundPlanter := true
            break
        }
        Sleep 200
    }

    if !foundPlanter {
        nm_setStatus("Searching", planterName " (" fieldName ")")
        foundPlanter := nm_searchForE() != 0
    }

    if !foundPlanter {
        nm_setStatus("Checking", "Phantom Planter: " planterName)
        ActivateRoblox()
        GetRobloxClientPos()
        nm_OpenMenu("itemmenu")

        if (nm_InventorySearch(planterName, "up", 4) = 0)
            return 0

        nm_setStatus("Found", planterName ". Clearing Data.")
        ba_clearPlanterSlot(planterNum)
        return 1
    }

    SendInput "{" SC_E " down}"
    Sleep 100
    SendInput "{" SC_E " up}"

    hwnd := GetRobloxHWND()
    offsetY := GetYOffset(hwnd)
    promptClosed := false

    Loop 50 {
        GetRobloxClientPos(hwnd)
        screen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY+36 "|200|120")
        promptClosed := Gdip_ImageSearch(screen, bitmaps["e_button"], , , , , , 2, , 6) = 0
        Gdip_DisposeImage(screen)

        if promptClosed
            break

        Sleep 100
    }

    if !promptClosed
        return 0

    Sleep 50

    if (HarvestFullGrown && !PlanterHarvestNow%planterNum%) {
        if !ba_clickHarvestChoice("no")
            return 0

        nm_PlanterTimeUpdate(fieldName)
        return 1
    }

    if !ba_clickHarvestChoice("yes")
        return 0

    if PlanterHarvestNow%planterNum% {
        PlanterHarvestNow%planterNum% := 0
        IniWrite 0, "settings\nm_config.ini", "Planters", "PlanterHarvestNow" planterNum
    }

    ba_clearPlanterSlot(planterNum)

    TotalPlantersCollected += 1
    SessionPlantersCollected += 1
    PostSubmacroMessage("StatMonitor", 0x5555, 4, 1)
    IniWrite TotalPlantersCollected, "settings\nm_config.ini", "Status", "TotalPlantersCollected"
    IniWrite SessionPlantersCollected, "settings\nm_config.ini", "Status", "SessionPlantersCollected"

    if GatherPlanterLoot {
        nm_setStatus("Looting", planterName " Loot")
        Sleep 1000
        movement := nm_Walk(7, BackKey, RightKey)
        nm_createWalk(movement)
        KeyWait "F14", "D T5 L"
        KeyWait "F14", "T20 L"
        nm_endWalk()
        nm_loot(9, 5, "left")
    }

    if (ConvertFullBagHarvest && BackpackPercent >= 95) {
        if (GatherPlanterLoot && (fieldName = "Cactus" || fieldName = "Sunflower")) {
            Sleep 200
            nm_Move(1500*Round(18/MoveSpeedNum, 8), RightKey)
            Sleep 200
        }

        nm_walkFrom(fieldName)
        DisconnectCheck()
        nm_findHiveSlot()
    }

    return 1
}

ba_clearPlanterSlot(slot)
{
    global PlanterName1, PlanterName2, PlanterName3
    global PlanterField1, PlanterField2, PlanterField3
    global PlanterNectar1, PlanterNectar2, PlanterNectar3
    global PlanterHarvestTime1, PlanterHarvestTime2, PlanterHarvestTime3
    global PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3
    global PlanterGlitterC1, PlanterGlitterC2, PlanterGlitterC3
    global PlanterGlitter1, PlanterGlitter2, PlanterGlitter3

    PlanterName%slot% := "None"
    PlanterField%slot% := "None"
    PlanterNectar%slot% := "None"
    PlanterHarvestTime%slot% := 2147483647
    PlanterEstPercent%slot% := 0
    PlanterGlitterC%slot% := 0
    PlanterGlitter%slot% := 0

    for var in ["PlanterName", "PlanterField", "PlanterNectar", "PlanterHarvestTime", "PlanterEstPercent", "PlanterGlitterC", "PlanterGlitter"]
        IniWrite %var%%slot%, "settings\nm_config.ini", "Planters", var slot
}