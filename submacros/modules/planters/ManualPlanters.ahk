/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

mp_Planter() {
    global
    local i, empty, remaining, failed := Map(), limit := false
    static passes := 2, glitter_cooldown := 900

    if PlanterMode != PlanterRules.Manual || ba_interrupted()
        return

    if PlanterSS1 || PlanterSS2 || PlanterSS3
        nm_planterSS()

    ; The second pass fills slots freed by harvesting on the first.
    loop passes {
        loop PlanterRules.Slots {
            i := A_Index
            if !MSlot%i%Cycle1Field
                continue

            empty := PlanterField%i% = "None"
            if empty
                ba_saveSlot(i, {PlanterHarvestNow: false})

            if empty || !MPuffModeA || !MPuffMode%i% || PlanterHarvestNow%i%
                ba_saveSlot(i, {MPlanterHold: false, MPlanterSmoking: false})

            if PlanterHarvestTime%i% >= PlanterRules.EmptyTime {
                if limit || failed.Has(i)
                    continue

                switch mp_PlantPlanter(i) {
                    case "Interrupted":
                        return
                    case "Limit":
                        limit := true
                    case "Busy", "Missing", "Unconfirmed":
                        failed[i] := true
                }
                continue
            }

            if empty || MPlanterHold%i% || PlanterName%i% = "None"
                continue

            if nowUnix() >= PlanterHarvestTime%i%
                mp_HarvestPlanter(i)

            if PlanterHarvestFull%i% != "Full" || !PlanterGlitterC%i% || PlanterGlitter%i%
                continue

            remaining := PlanterHarvestTime%i% - nowUnix()
            if nowUnix() - LastGlitter >= glitter_cooldown && remaining >= Round(mp_GrowTime(PlanterField%i%, PlanterName%i%) / 2)
                mp_UseGlitter(i)
        }
    }
}

mp_GrowTime(field, name) {
    if !PlanterData.Has(field)
        return PlanterRules.EmptyTime

    for planter in PlanterData[field].Types
        if planter.Name = name
            return planter.GrowTime

    return PlanterRules.EmptyTime
}

mp_Cycle(i) {
    global
    local cycle := PlanterManualCycle%i%, name := MSlot%i%Cycle%cycle%Planter
    return {Field: MSlot%i%Cycle%cycle%Field, Name: StrReplace(name, " ") (name = "Planter Of Plenty" ? "" : "Planter"),
        Glitter: MSlot%i%Cycle%cycle%Glitter, Harvest: MSlot%i%Cycle%cycle%AutoFull}
}

mp_NextCycle(i) {
    global
    PlanterManualCycle%i% := Mod(PlanterManualCycle%i%, MSlot%i%MaxCycle) + 1
    mp_UpdateCycles()
}

mp_PlantPlanter(i) {
    global
    local task, due, grow_time, result
    static intervals := Map("30 mins", 0.5, "1 hour", 1, "2 hours", 2, "3 hours", 3, "4 hours", 4, "5 hours", 5, "6 hours", 6)
    static sync_window := 300, glitter_cooldown := 900

    loop MSlot%i%MaxCycle {
        task := mp_Cycle(i)
        if !(PlanterField1 = task.Field || PlanterField2 = task.Field || PlanterField3 = task.Field
            || PlanterName1 = task.Name || PlanterName2 = task.Name || PlanterName3 = task.Name)
            break

        mp_NextCycle(i)
        if A_Index = MSlot%i%MaxCycle
            return
    }

    grow_time := mp_GrowTime(task.Field, task.Name)
    if grow_time = PlanterRules.EmptyTime
        return 0

    result := ba_placePlanter(task)
    if result != "Placed"
        return result

    due := nowUnix() + grow_time
    if task.Harvest != "Full" {
        due := nowUnix() + Integer(PlanterRules.Hour * intervals[MHarvestInterval])
        loop PlanterRules.Slots
            if PlanterHarvestTime%A_Index% < due && PlanterHarvestTime%A_Index% > due - sync_window
                due := PlanterHarvestTime%A_Index%
    }

    ba_saveSlot(i, {PlanterName: task.Name, PlanterField: task.Field, PlanterNectar: ba_fieldNectar(task.Field),
        PlanterGlitterC: task.Glitter, PlanterGlitter: 0, PlanterHarvestFull: task.Harvest, PlanterHarvestTime: due})

    if task.Glitter && nowUnix() - LastGlitter >= glitter_cooldown
        mp_UseGlitter(i, true)

    return result
}

mp_UseGlitter(i, at_field := false) {
    global
    local pos, arrived, now, due, field := PlanterField%i%
    static remaining_factor := 0.75, drag_speed := 5, boost_checks := 10

    if nm_fieldBoostCheck(field)
        return 0

    nm_setShiftLock(false)
    if !at_field {
        nm_Reset()
        nm_OpenMenu("itemmenu")
        nm_setStatus("Traveling", "Glitter: " PlanterName%i% " (" field ")")
        if !nm_gotoPlanter(field, false) {
            nm_endWalk()
            return 0
        }
    }

    pos := nm_InventorySearch("glitter", "down", 30, "up")
    if !at_field {
        arrived := KeyWait("F14", PlanterRules.WalkTimeout)
        nm_endWalk()
        if !arrived
            return 0
    }

    if !pos {
        nm_setStatus("Missing", "Glitter")
        return 0
    }

    if !ActivateRoblox() || !GetRobloxClientPos()
        return 0

    MouseClickDrag "Left", windowX + pos[1], windowY + pos[2], windowX + windowWidth // 2, windowY + windowHeight // 2, drag_speed
    loop boost_checks {
        Sleep PlanterRules.FrameMs
        if nm_fieldBoostCheck(field)
            break
        if A_Index = boost_checks {
            nm_setStatus("Unconfirmed", "Glitter: " field)
            return 0
        }
    }

    nm_setStatus("Boosted", "Glitter: " PlanterName%i%)
    now := LastGlitter := nowUnix()
    IniWrite LastGlitter, PlanterRules.AutoConfig, "Boost", "LastGlitter"
    due := now + Integer((PlanterHarvestTime%i% - now) * remaining_factor)
    ba_saveSlot(i, {PlanterGlitter: now, PlanterHarvestTime: due})
}

mp_FinishCycle(i) {
    global
    local task := mp_Cycle(i)
    if task.Name = PlanterName%i% && task.Field = PlanterField%i%
        mp_NextCycle(i)

    ba_saveSlot(i, {PlanterName: "None", PlanterField: "None", PlanterNectar: "None",
        PlanterGlitterC: false, PlanterGlitter: 0, PlanterHarvestFull: "", PlanterHarvestTime: PlanterRules.EmptyTime,
        PlanterHarvestNow: false, MPlanterSmoking: false})
}

mp_HarvestPlanter(PlanterIndex) {
    global
    local MPlanterName, MFieldName, hold, pBMScreen, hwnd, offsetY
    local label, choice, prompted, clicked, used, unread, key
    static danger_fields := Map("Rose", true, "Pine Tree", true, "Pumpkin", true, "Cactus", true, "Spider", true)
    static full_bag := 95, drop_delay := 1000, sidestep_ms := 1500, base_speed := 18
    static loot_width := 9, passes := 5, button_frames := 50
    static misses := [0, 0, 0], missed := ["", "", ""]
    static max_wait := 20000, safe_bees := 60, ms_per_bee := 1000

    nm_updateAction("Planters")
    MPlanterName := PlanterName%PlanterIndex%
    MFieldName := PlanterField%PlanterIndex%
    label := MPlanterName " (" MFieldName ")"

    nm_setShiftLock(false)
    nm_Reset(nm_Reset(1, danger_fields.Has(MFieldName) ? Min(max_wait, (safe_bees-HiveBees)*ms_per_bee) : 0))
    nm_setStatus("Traveling", label)
    nm_gotoPlanter(MFieldName)

    hold := MPuffModeA && MPuffMode%PlanterIndex% && !PlanterHarvestNow%PlanterIndex%
    nm_setStatus(hold ? "Checking" : "Collecting", label)
    key := label PlanterHarvestTime%PlanterIndex%
    if missed[PlanterIndex] != key
        missed[PlanterIndex] := key, misses[PlanterIndex] := 0

    if !ba_findPlanter({Name: MPlanterName, Field: MFieldName}) {
        nm_setStatus("Checking", "Phantom Planter: " MPlanterName)
        if ba_returned({Name: MPlanterName}, &unread) {
            nm_setStatus("Found", MPlanterName ". Clearing Data.")
            misses[PlanterIndex] := 0
            mp_FinishCycle(PlanterIndex)
        } else if !unread && ++misses[PlanterIndex] >= PlanterRules.HarvestAttempts {
            nm_setStatus("Error", "Cleared " label " after " misses[PlanterIndex] " unconfirmed harvest attempts")
            misses[PlanterIndex] := 0
            mp_FinishCycle(PlanterIndex)
        }
        return 1
    }
    misses[PlanterIndex] := 0

    if hold {
        Sleep PlanterRules.FrameMs
        nm_PlanterTimeUpdate(MFieldName)
        Sleep 1000
        if nowUnix() >= PlanterHarvestTime%PlanterIndex% {
            nm_setStatus("Holding", label)
            Sleep 2000
            ba_saveSlot(PlanterIndex, {MPlanterHold: true})
        }
        return 1
    }

    sendinput "{" SC_E " down}"
    Sleep 100
    sendinput "{" SC_E " up}"

    hwnd := GetRobloxHWND()
    offsetY := GetYOffset(hwnd)

    loop button_frames {
        GetRobloxClientPos(hwnd)
        pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY+36 "|200|120")
        if (Gdip_ImageSearch(pBMScreen, bitmaps["e_button"], , , , , , 2, , 6) = 0) {
            Gdip_DisposeImage(pBMScreen)
            break
        }
        Gdip_DisposeImage(pBMScreen)

        Sleep 100

        if A_Index = button_frames
            return 0
    }

    choice := PlanterHarvestFull%PlanterIndex% == "Full" && !PlanterHarvestNow%PlanterIndex% ? "No" : "Yes"
    prompted := ba_PlanterPrompt(choice, &clicked, PlanterRules.HarvestPromptMs)
    if prompted && choice = "No" {
        nm_PlanterTimeUpdate(MFieldName)
        return 2
    }

    if !prompted && (clicked || !ba_planterEButton(false))
        return 0

    if prompted {
        mp_FinishCycle(PlanterIndex)
        ba_incrementHarvest()
    }

    if MGatherPlanterLoot {
        nm_setStatus("Looting", MPlanterName " Loot")
        Sleep drop_delay
        nm_Move(sidestep_ms * Round(base_speed/MoveSpeedNum, 2), BackKey, RightKey)
        nm_loot(loot_width, passes, "left")
    }

    if !prompted {
        used := MPlanterName = "PaperPlanter" || MPlanterName = "TicketPlanter"
        if !used && !ba_returned({Name: MPlanterName}, &unread)
            return 0
        mp_FinishCycle(PlanterIndex)
        ba_incrementHarvest()
    }

    if !MConvertFullBagHarvest || BackpackPercent < full_bag
        return 1

    if MGatherPlanterLoot && (MFieldName = "Cactus" || MFieldName = "Sunflower") {
        Sleep PlanterRules.FrameMs
        nm_Move(sidestep_ms * Round(base_speed/MoveSpeedNum, 6), RightKey)
        Sleep PlanterRules.FrameMs
    }

    nm_walkFrom(MFieldName)
    DisconnectCheck()
    nm_findHiveSlot()

    return 1
}
