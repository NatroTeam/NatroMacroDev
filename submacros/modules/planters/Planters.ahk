/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

; @Note This file is used for UNIFIED functions between AutoPlanters and ManualPlanters.

global PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3
global PlanterNectar1, PlanterNectar2, PlanterNectar3

global MPlanterSmoking1, MPlanterSmoking2, MPlanterSmoking3
global PlanterHarvestNow1, PlanterHarvestNow2, PlanterHarvestNow3

global PlanterGlitter1, PlanterGlitter2, PlanterGlitter3
global PlanterGlitterC1, PlanterGlitterC2, PlanterGlitterC3
global PlanterHarvestFull1, PlanterHarvestFull2, PlanterHarvestFull3
global PlanterSS1, PlanterSS2, PlanterSS3

nm_planter() => (mp_Planter(), ba_planter())

ba_interrupted(placing := false) {
    global AutoFieldBoostActive, FieldLastBoosted, FieldLastBoostedBy
    if PlanterMode = PlanterRules.Automatic && AutoFieldBoostActive && FieldLastBoostedBy = "dice" {
        elapsed := nowUnix() - FieldLastBoosted
        if elapsed > PlanterRules.DiceWindowStart && elapsed < PlanterRules.DiceWindowEnd
            return true
    }

    planterGlitter := placing && PlanterMode = PlanterRules.Manual
        && (LastGlitter = PlanterGlitter1 || LastGlitter = PlanterGlitter2 || LastGlitter = PlanterGlitter3)
    return nm_NightInterrupt() || nm_MondoInterrupt() || nm_GatherBoostInterrupt(planterGlitter)
}

ba_saveSlot(index, changes) {
    global
    local prefix, value, key

    for prefix, value in changes.OwnProps() {
        key := prefix index
        if %key% == value
            continue
        %key% := value
        IniWrite value, PlanterRules.AutoConfig, "Planters", key
    }
}

ba_fieldNectar(field) => PlanterData.Has(field) ? PlanterData[field].Nectar : "None"

ba_inventoryAt(field, name) {
    nm_setShiftLock(false)
    nm_Reset()
    nm_OpenMenu("itemmenu")
    nm_setStatus("Traveling", name " (" field ")")

    if !nm_gotoPlanter(field, false) {
        nm_endWalk()
        return "Interrupted"
    }

    pos := nm_InventorySearch(name, "up", PlanterRules.InventoryScroll, , , , &unread)
    arrived := KeyWait("F14", PlanterRules.WalkTimeout)

    nm_endWalk()

    if !arrived
        return "Interrupted"

    if !pos {
        nm_setStatus(unread ? "Error" : "Missing", unread ? "Unable to read inventory!" : name)
        return unread ? "Limit" : "Missing"
    }

    return pos
}

ba_PlanterPrompt(choice, &clicked?, prompt_timeout := 10000) {
    global windowX, windowY, windowWidth, windowHeight
    static prompt_width := 500, prompt_height := 200, top_offset := 75
    static clear_timeout := 15000, stable_frames := 2
    static retry_ms := 750, hover_ms := 150, park_x := 350, park_y := 100

    clicked := false
    if !(hwnd := GetRobloxHWND())
        return false

    started := A_TickCount, clear := 0, retry_at := 0
    
    while A_TickCount - started < (clicked ? clear_timeout : prompt_timeout) {
        if !GetRobloxClientPos(hwnd)
            return false

        x := windowX + (windowWidth - prompt_width) // 2
        y := windowY + windowHeight // 2 - top_offset
        screen := Gdip_BitmapFromScreen(x "|" y "|" prompt_width "|" prompt_height)

        if screen <= 1 {
            clear := 0
            Sleep PlanterRules.PollMs
            continue
        }

        ocr_lines := 0
        found := nm_textPrompt(screen, choice, &dx, &dy, &ocr_lines)
        visible := found || (clicked && nm_textPrompt(screen, choice = "Yes" ? "No" : "Yes", , , &ocr_lines))
        Gdip_DisposeImage(screen)

        if found && A_TickCount >= retry_at {
            MouseMove x + dx, y + dy
            Sleep hover_ms
            Click
            MouseMove windowX + park_x, windowY + GetYOffset(hwnd) + park_y
            if !clicked
                started := A_TickCount
            clicked := true
            retry_at := A_TickCount + retry_ms
        }

        if clicked {
            clear := visible ? 0 : clear + 1
            if clear >= stable_frames
                return true
        }

        Sleep PlanterRules.PollMs
    }

    return false
}

ba_placePlanter(task) {
    global OCREngine, windowX, windowY
    static inventory_x := 1, inventory_y := 2

    if !OCREngine
        return "Limit"

    if ba_interrupted(true)
        return "Interrupted"

    nm_updateAction("Planters")
    pos := ba_inventoryAt(task.Field, task.Name)

    if !IsObject(pos)
        return pos

    if ba_interrupted(true) || !ActivateRoblox() || !GetRobloxClientPos()
        return "Interrupted"

    if ba_planterEButton(true) {
        nm_setStatus("Failed", task.Field " already has a planter")
        return "Busy"
    }

    nm_setStatus("Placing", task.Name)
    MouseMove windowX + pos[inventory_x], windowY + pos[inventory_y]
    Click

    if !ba_PlanterPrompt("Yes") {
        nm_setStatus("Error", "Placement not confirmed for " task.Name)
        return "Unconfirmed"
    }

    return ba_placementResult()
}

ba_placementResult() {
    global OCREngine, windowX, windowY, windowWidth, windowHeight
    static message_frames := 10
    loop message_frames {

        if !GetRobloxClientPos()
            return "Unconfirmed"

        width := windowWidth // 2, height := windowHeight // 2
        screen := Gdip_BitmapFromScreen((windowX + width) "|" (windowY + height) "|" width "|" height)

        if screen <= 1 {
            Sleep PlanterRules.PollMs
            continue
        }

        result := false
        try result := OCREngine.ReadFromGpBitmap(screen)
        Gdip_DisposeImage(screen)

        if result {
            switch {
                case InStr(result.Text, PlanterRules.Slots " Planters"):
                    nm_setStatus("Error", PlanterRules.Slots " Planters already placed!")
                    return "Limit"
                case InStr(result.Text, "already in"), InStr(result.Text, "in this field"):
                    nm_setStatus("Failed", "This field already has a planter")
                    return "Busy"
                case InStr(result.Text, "already have"):
                    nm_setStatus("Failed", "This planter is already placed")
                    return "Missing"
                case InStr(result.Text, "standing") || InStr(result.Text, "not in a field"):
                    nm_setStatus("Failed", "Not standing in a field")
                    return "Unconfirmed"
            }
        }
        Sleep PlanterRules.PollMs
    }

    loop 20 {
        if ba_planterProgressBarVisible()
            return "Placed"
        Sleep 1000
    }
    return "Unconfirmed"
}

ba_planterProgressBarVisible(){
    global windowX, windowY, windowWidth, windowHeight
    static ProgressBar

    if !IsSet(ProgressBar){
        ProgressBar := Gdip_CreateBitmap(5, 5)
        G := Gdip_GraphicsFromImage(ProgressBar)
        Gdip_GraphicsClear(G, 0xFF567848)
        Gdip_DeleteGraphics(G)
    }

    screen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
    found := Gdip_ImageSearch(screen, ProgressBar) > 0
    Gdip_DisposeImage(screen)

    return found
}

ba_planterEButton(visible) {
    global bitmaps, windowX, windowY, windowWidth

    if !(hwnd := GetRobloxHWND()) || !GetRobloxClientPos(hwnd)
        return false

    x := windowX + windowWidth // 2 - 200
    y := windowY + GetYOffset(hwnd) + 36
    screen := Gdip_BitmapFromScreen(x "|" y "|200|120")
    found := Gdip_ImageSearch(screen, bitmaps["e_button"], , , , , , 2, , 6)
    Gdip_DisposeImage(screen)
    return found = visible
}

ba_findPlanter(slot) {
    loop 5 {
        if ba_planterEButton(true)
            return true
        Sleep PlanterRules.FrameMs
    }

    nm_setStatus("Searching", slot.Name " (" slot.Field ")")

    return nm_searchForE()
}

ba_incrementHarvest() {
    global TotalPlantersCollected, SessionPlantersCollected
    static planter_counter := 4
    TotalPlantersCollected += 1
    SessionPlantersCollected += 1
    PostSubmacroMessage("StatMonitor", 0x5555, planter_counter, 1)
    IniWrite TotalPlantersCollected, PlanterRules.AutoConfig, "Status", "TotalPlantersCollected"
    IniWrite SessionPlantersCollected, PlanterRules.AutoConfig, "Status", "SessionPlantersCollected"
}

nm_gotoPlanter(location, waitEnd := true) {
    global HiveConfirmed := false

    path := paths["gtp"][StrReplace(location, " ")]

    nm_setShiftLock(false)

    nm_createPath(path)

    started := KeyWait("F14", PlanterRules.WalkStart)
    
    if !waitEnd
        return started

    arrived := KeyWait("F14", PlanterRules.WalkTimeout)
    nm_endWalk()
    
    return started && arrived
}

nm_planterSS() {
    Global

    Loop 3 {
        If (PlanterSS%A_Index%) {
            nm_setShiftLock(false)
            nm_Reset(nm_Reset(1, ((PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Pine Tree") || (PlanterField%A_Index% = "Pumpkin") || (PlanterField%A_Index% = "Cactus") || (PlanterField%A_Index% = "Spider")) ? min(20000, (60 - HiveBees) * 1000) : 0))
            nm_setStatus("Traveling", PlanterName%A_Index% " (" PlanterField%A_Index% ")")
            nm_gotoPlanter(PlanterField%A_Index%, true)

            sendinput "{" ZoomIn " 2}"

            ; fields where the view is initially obstructed
            If ((PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Mountain Top")) {
                sleep 200
                sendinput "{" RotRight " 3}"
            }
            If ((PlanterField%A_Index% = "Bamboo") || (PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Cactus") || (PlanterField%A_Index% = "Mountain Top")) {
                loop 3 {
                    sleep 200
                    sendinput "{" ZoomOut " 2}"
                }
            }

            Sleep 2000
            nm_setStatus("Screenshot", (PlanterName%A_Index% . " (" . PlanterField%A_Index% . ")"))
            Sleep 2000

            PlanterSS%A_Index% := false
            IniWrite false, PlanterRules.AutoConfig, "Planters", "PlanterSS" A_Index
        }
    }
}

nm_PlanterDetection() {
    static pBMProgressStart, pBMProgressEnd, pBMRemain

    ;defines the bitmaps via hex color
    if !(IsSet(pBMProgressStart) && IsSet(pBMProgressEnd) && IsSet(pBMRemain)) {
        pBMProgressStart := Gdip_CreateBitmap(1,8)
        pGraphics := Gdip_GraphicsFromImage(pBMProgressStart), Gdip_GraphicsClear(pGraphics, 0xff86d570), Gdip_DeleteGraphics(pGraphics)
        pBMProgressEnd := Gdip_CreateBitmap(1,2)
        pGraphics := Gdip_GraphicsFromImage(pBMProgressEnd), Gdip_GraphicsClear(pGraphics, 0xff86d570), Gdip_DeleteGraphics(pGraphics)
        pBMRemain := Gdip_CreateBitmap(1,8)
        pGraphics := Gdip_GraphicsFromImage(pBMRemain), Gdip_GraphicsClear(pGraphics, 0xff567848), Gdip_DeleteGraphics(pGraphics)
    }

    ActivateRoblox()
    GetRobloxClientPos()
    pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)

    if ((sPlanterStart := Gdip_ImageSearch(pBMScreen, pBMProgressStart, &PStart, , , , , , , 5)) = 1) {
        x := SubStr(PStart, 1, InStr(PStart, ",") - 1), y := SubStr(PStart, InStr(PStart, ",") + 1)
        sPlanterEnd := Gdip_ImageSearch(pBMScreen, pBMProgressEnd, &PEnd, x, y, , y + 2, , , 8)
        sPBarEnd := Gdip_ImageSearch(pBMScreen, pBMRemain, &PBarEnd, x, y, , y + 8, , , 8)
    }

    Gdip_DisposeImage(pBMScreen)

    if !((sPlanterStart = 0) || (sPlanterEnd = 0) || (sPBarEnd = 0)) {
        cx2 := SubStr(PEnd, 1, InStr(PEnd, ",") - 1) + 1, dx2 := SubStr(PBarEnd, 1, InStr(PBarEnd, ",") - 1) + 1
        PlanterBarRemain := Round((dx2 - cx2) / (dx2 - x) * 100, 2)
        PlanterBarProgress := (cx2 - x) / (dx2 - x)
        return PlanterBarProgress
    }
    else
        return 0
}

nm_PlanterTimeUpdate(FieldName, SetStatus := true) {
    global
    local i, field, k, v, r := false, PlanterGrowTime, PlanterBarProgress, CurrentPlanterBarProgress, NewPlanterBarProgress, VerifiedPlanterBarProgress

    Loop 3 {
        i := A_Index
        if ((((PlanterMode = PlanterRules.Automatic) && HarvestFullGrown) || ((PlanterMode = PlanterRules.Manual) && (PlanterHarvestFull%i% = "Full"))) && (PlanterField%i% = FieldName)) {
            field := StrReplace(FieldName, " ")
            for k,v in %field%Planters {
                if (v[1] = PlanterName%i%) {
                    PlanterGrowTime := v[4]
                    break
                }
            }

            sendinput "{" RotUp " 4}"
            Sleep 200

            ; get prior PlanterBarProgress bounds for comparison
            CurrentPlanterBarProgress := 1 - ((PlanterHarvestTime%i% - nowUnix()) / 3600 / PlanterGrowTime)  ; PlanterBarProgress0

            Loop 20 {
                if (((PlanterBarProgress := nm_PlanterDetection()) > 0) && PlanterBarProgress <= 1) {
                    ; if new estimate within +/-10%, update
                    if (Abs(PlanterBarProgress - CurrentPlanterBarProgress) <= 0.10) {
                        PlanterHarvestTime%i% := nowUnix() + Round((1 - PlanterBarProgress) * PlanterGrowTime * 3600)
                        IniWrite PlanterHarvestTime%i%, PlanterRules.AutoConfig, "Planters", "PlanterHarvestTime" i
                        (SetStatus) && nm_setStatus("Detected", PlanterName%i% "`nField: " FieldName " - Est. Progress: " Round(PlanterBarProgress * 100) "%")
                        ;NewPlanterBarProgress := PlanterBarProgress  ; variable only needed here for testing status update
                        break
                    }
                    else { ; if new estimate not within +/-10%, screenshot again
                        NewPlanterBarProgress := PlanterBarProgress  ; PlanterBarProgress1

                        sleep 2000

                        sendinput "{" RotRight " 2}"
                        sleep 100
                        PlanterBarProgress := nm_PlanterDetection()
                        sendinput "{" RotLeft " 2}"
                        sleep 100

                        ; if second screenshot within +/-10% of first, update
                        if ((PlanterBarProgress > 0) && (PlanterBarProgress <= 1) && (Abs(PlanterBarProgress - NewPlanterBarProgress) <= 0.10)) {
                            VerifiedPlanterBarProgress := PlanterBarProgress  ; PlanterBarProgress2, variable only needed for testing status update
                            PlanterBarProgress := (NewPlanterBarProgress + PlanterBarProgress) / 2

                            PlanterHarvestTime%i% := nowUnix() + Round((1 - PlanterBarProgress) * PlanterGrowTime * 3600)
                            IniWrite PlanterHarvestTime%i%, PlanterRules.AutoConfig, "Planters", "PlanterHarvestTime" i
                            (SetStatus) && nm_setStatus("Detected", PlanterName%i% "`nField: " FieldName " - Est. Progress: " Round(PlanterBarProgress * 100) "%")
                            break
                        }
                    }
                }

                Sleep 100
                sendinput "{" ZoomOut "}"
                if (A_Index = 10) {
                    sendinput "{" RotLeft " 2}"
                    r := true
                }
            }
            sendinput "{" RotDown " 4}" (r ? "{" RotRight " 2}" : "")
            Sleep 500
        }
    }
}
