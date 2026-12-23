/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

mp_Planter()
{
    global
    local i, empty, remaining
    static Manual := 1, passes := 2, glitter_cooldown := 900

    if PlanterMode != Manual || ba_interrupted()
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
                ba_saveSlot(i, {PlanterHarvestNow: 0})

            if empty || !MPuffModeA || !MPuffMode%i% || PlanterHarvestNow%i%
                ba_saveSlot(i, {MPlanterHold: 0, MPlanterSmoking: 0})

            if PlanterHarvestTime%i% >= PlanterRules.EmptyTime {
                mp_PlantPlanter(i)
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

mp_GrowTime(field, name)
{
    for planter in PlanterData[field].Types
        if planter.Name = name
            return planter.GrowTime
    return PlanterRules.EmptyTime
}

mp_Cycle(i)
{
    global
    local cycle := PlanterManualCycle%i%, name := MSlot%i%Cycle%cycle%Planter
    return {Field: MSlot%i%Cycle%cycle%Field, Name: StrReplace(name, " ") (name = "Planter Of Plenty" ? "" : "Planter"),
        Glitter: MSlot%i%Cycle%cycle%Glitter, Harvest: MSlot%i%Cycle%cycle%AutoFull}
}

mp_NextCycle(i)
{
    global
    PlanterManualCycle%i% := Mod(PlanterManualCycle%i%, MSlot%i%MaxCycle) + 1
    mp_UpdateCycles()
}

mp_PlantPlanter(i)
{
    global
    local task, pos, due, grow_time, result
    static intervals := Map("30 mins", 0.5, "1 hour", 1, "2 hours", 2, "3 hours", 3,
        "4 hours", 4, "5 hours", 5, "6 hours", 6)
    static sync_window := 300, glitter_cooldown := 900

    nm_updateAction("Planters")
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

    pos := ba_inventoryAt(task.Field, task.Name)
    if !pos
        return 0

    ActivateRoblox()
    nm_setStatus("Placing", task.Name)
    result := nm_plantPlanter(pos)
    if result != 1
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

    return 1
}

nm_plantPlanter(pos)
{
    static prompt_timeout := 10000, clear_timeout := 15000, stable_frames := 2, message_frames := 10
    static prompt_width := 500, prompt_height := 200, top_offset := 75

    GetRobloxClientPos()

    MouseMove(windowX + pos[1], windowY + pos[2])
    Click()

    start := A_TickCount
    while A_TickCount - start < prompt_timeout {
        pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
        foundPrompt := nm_textPrompt(pBMScreen, "Yes", &posX, &posY)
        Gdip_DisposeImage(pBMScreen)
        if foundPrompt
            break
        Sleep PlanterRules.PollMs
    }
    if foundPrompt {
        MouseMove(windowX + posX, windowY + posY)
        Click()
    } else {
        nm_setStatus("Error", "Timed out waiting for planter Yes prompt")
    }

    promptX := windowX+(windowWidth-prompt_width)//2
    promptY := windowY+windowHeight//2-top_offset
    start := A_TickCount, clearFrames := 0

    while A_TickCount - start < clear_timeout {
        pBMScreen := Gdip_BitmapFromScreen(promptX "|" promptY "|" prompt_width "|" prompt_height)
        promptClear := (!nm_textPrompt(pBMScreen, "Yes") && !nm_textPrompt(pBMScreen, "No"))
        Gdip_DisposeImage(pBMScreen)

        clearFrames := promptClear ? clearFrames + 1 : 0
        if clearFrames = stable_frames
            break
        Sleep PlanterRules.PollMs
    }

    if (clearFrames < stable_frames || A_TickCount - start >= clear_timeout) {
        nm_setStatus("Error", "Planter prompt did not clear after clicking Yes")
    }

    bmpX := windowX + windowWidth//2, bmpY := windowY + windowHeight//2
    bmpWidth := windowWidth - windowWidth//2, bmpHeight := windowHeight - windowHeight//2
    loop message_frames {
        pBMScreen := Gdip_BitmapFromScreen(bmpX "|" bmpY "|" bmpWidth "|" bmpHeight)
        try result := OCREngine.ReadFromGpBitmap(pBMScreen)
        catch {
            continue
        } else {
            if InStr(result.Text, "3 Planters") {
                nm_setStatus("Error", "3 Planters already placed!")
                return 3
            }
            if InStr(result.Text, "already in")
                return 2
            if InStr(result.Text, "already have")
                return 4
        } finally {
            Gdip_DisposeImage(pBMScreen)
        }
        Sleep PlanterRules.PollMs
    }

    return 1
}

mp_UseGlitter(i, at_field := false)
{
    global
    local pos, hwnd, offset_y, screen, area, found, row, now, due
    static attempts := 10, ready_frames := 40, retry_ms := 50, remaining_factor := 0.75
    static menu_top := 150, menu_width := 306, min_height := 480, item_strip := 6
    static drag_x := 30, drag_y := 190, drag_speed := 5, variation := 10, search_direction := 5

    nm_setShiftLock(0)
    if !at_field {
        nm_Reset()
        nm_OpenMenu("itemmenu")
        nm_setStatus("Traveling", "Glitter: " PlanterName%i% " (" PlanterField%i% ")")
        nm_gotoPlanter(PlanterField%i%, 0)
    }

    pos := nm_InventorySearch("glitter")
    if !pos {
        nm_setStatus("Missing", "Glitter")
        return 0
    }

    GetRobloxClientPos()
    MouseMove windowX+pos[1], windowY+pos[2]
    KeyWait "F14", PlanterRules.WalkTimeout
    nm_endWalk()

    hwnd := GetRobloxHWND()
    offset_y := GetYOffset(hwnd)
    loop attempts {
        if !GetRobloxClientPos(hwnd)
            return 0

        area := windowX "|" windowY+offset_y+menu_top "|" menu_width "|" Max(min_height, windowHeight-offset_y-menu_top)
        screen := Gdip_BitmapFromScreen(area)

        if A_Index = 1 {
            loop ready_frames {
                if Gdip_ImageSearch(screen, bitmaps["item"], , , , item_strip, , 2) = 1
                    break

                Gdip_DisposeImage(screen)
                if A_Index = ready_frames {
                    nm_setStatus("Missing", "Glitter")
                    return 0
                }

                Sleep retry_ms
                screen := Gdip_BitmapFromScreen(area)
            }
        }

        found := Gdip_ImageSearch(screen, bitmaps["glitter"], &pos, , , menu_width, , variation, , search_direction)
        Gdip_DisposeImage(screen)
        if found != 1
            break

        row := SubStr(pos, InStr(pos, ",")+1)
        MouseClickDrag "Left", windowX+drag_x, windowY+row+drag_y, windowX+windowWidth//2, windowY+windowHeight//2, drag_speed
        Sleep PlanterRules.FrameMs
    }

    nm_setStatus("Boosted", "Glitter: " PlanterName%i%)
    now := LastGlitter := nowUnix()
    IniWrite LastGlitter, PlanterRules.Config, "Boost", "LastGlitter"
    due := now + Integer((PlanterHarvestTime%i% - now) * remaining_factor)
    ba_saveSlot(i, {PlanterGlitter: now, PlanterHarvestTime: due})
}

mp_FinishCycle(i)
{
    global
    local task := mp_Cycle(i)
    if task.Name = PlanterName%i% && task.Field = PlanterField%i%
        mp_NextCycle(i)

    ba_saveSlot(i, {PlanterName: "None", PlanterField: "None", PlanterNectar: "None",
        PlanterGlitterC: 0, PlanterGlitter: 0, PlanterHarvestFull: "", PlanterHarvestTime: PlanterRules.EmptyTime,
        PlanterHarvestNow: 0, MPlanterSmoking: 0})
}

mp_HarvestPlanter(PlanterIndex)
{
    global
    local MPlanterName, MFieldName, hold, pBMScreen, hwnd, outX, outY, offsetY
    local label, choice
    static danger_fields := Map("Rose", true, "Pine Tree", true, "Pumpkin", true, "Cactus", true, "Spider", true)
    static full_bag := 95, drop_delay := 1000, sidestep_ms := 1500, base_speed := 18
    static loot_width := 9, passes := 5, button_frames := 50, prompt_frames := 3
    static max_wait := 20000, safe_bees := 60, ms_per_bee := 1000

    nm_updateAction("Planters")
    MPlanterName := PlanterName%PlanterIndex%
    MFieldName := PlanterField%PlanterIndex%
    label := MPlanterName " (" MFieldName ")"

    nm_setShiftLock(0)
    nm_Reset(nm_Reset(1, danger_fields.Has(MFieldName) ? Min(max_wait, (safe_bees-HiveBees)*ms_per_bee) : 0))
    nm_setStatus("Traveling", label)
    nm_gotoPlanter(MFieldName)

    hold := MPuffModeA && MPuffMode%PlanterIndex% && !PlanterHarvestNow%PlanterIndex%
    nm_setStatus(hold ? "Checking" : "Collecting", label)
    if !ba_findPlanter({Name: MPlanterName, Field: MFieldName}) {
        nm_setStatus("Checking", "Phantom Planter: " MPlanterName)
        if nm_InventorySearch(MPlanterName, "up", PlanterRules.InventoryScroll) {
            nm_setStatus("Found", MPlanterName ". Clearing Data.")
            mp_FinishCycle(PlanterIndex)
        }
        return 1
    }

    if hold {
        Sleep PlanterRules.FrameMs
        nm_PlanterTimeUpdate(MFieldName)
        Sleep 1000
        if nowUnix() >= PlanterHarvestTime%PlanterIndex% {
            nm_setStatus("Holding", label)
            Sleep 2000
            ba_saveSlot(PlanterIndex, {MPlanterHold: 1})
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

    Sleep 50 ; wait for game to update frame
    GetRobloxClientPos(hwnd)
    choice := PlanterHarvestFull%PlanterIndex% == "Full" && !PlanterHarvestNow%PlanterIndex% ? "No" : "Yes"
    loop prompt_frames {
        pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
        if nm_textPrompt(pBMScreen, choice, &outX, &outY) {
            Gdip_DisposeImage(pBMScreen)
            MouseMove windowX+windowWidth//2-250+outX, windowY+windowHeight//2-52+outY
            Sleep 150
            Click
            Sleep PlanterRules.PollMs
            MouseMove windowX+350, windowY+offsetY+100
            if choice = "No" {
                nm_PlanterTimeUpdate(MFieldName)
                return 2
            }
            break
        }
        Gdip_DisposeImage(pBMScreen)
        Sleep 50
    }

    mp_FinishCycle(PlanterIndex)
    ba_incrementHarvest()

    if MGatherPlanterLoot {
        nm_setStatus("Looting", MPlanterName " Loot")
        Sleep drop_delay
        nm_Move(sidestep_ms * Round(base_speed/MoveSpeedNum, 2), BackKey, RightKey)
        nm_loot(loot_width, passes, "left")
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
