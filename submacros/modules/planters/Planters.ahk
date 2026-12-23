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

nm_planter() => (mp_Planter(),ba_planter())

ba_interrupted()
{
    global AutoFieldBoostActive, FieldLastBoosted, FieldLastBoostedBy
    if PlanterMode = PlanterRules.Automatic && AutoFieldBoostActive && FieldLastBoostedBy = "dice" {
        elapsed := nowUnix() - FieldLastBoosted
        if elapsed > PlanterRules.DiceWindowStart && elapsed < PlanterRules.DiceWindowEnd
            return true
    }
    return nm_NightInterrupt() || nm_MondoInterrupt() || nm_GatherBoostInterrupt()
}

ba_saveSlot(index, changes)
{
    global
    local prefix, value, key
    for prefix, value in changes.OwnProps() {
        key := prefix index
        if %key% == value
            continue
        %key% := value
        IniWrite value, PlanterRules.Config, "Planters", key
    }
}

ba_fieldNectar(field) => PlanterData.Has(field) ? PlanterData[field].Nectar : "None"

ba_inventoryAt(field, name)
{
    nm_setShiftLock(0)
    nm_Reset()
    nm_OpenMenu("itemmenu")
    nm_setStatus("Traveling", name " (" field ")")
    nm_gotoPlanter(field, false)

    pos := nm_InventorySearch(name, "up", PlanterRules.InventoryScroll)
    arrived := KeyWait("F14", PlanterRules.WalkTimeout)

    nm_endWalk()

    if !arrived
        return false

    if !pos
        nm_setStatus("Missing", name)

    return pos
}

ba_findPlanter(slot)
{
    static checks := 5, variation := 10, result_index := 1, found := 0
    loop checks {
        if nm_imgSearch("e_button.png", variation)[result_index] = found
            return true
        Sleep PlanterRules.FrameMs
    }
    nm_setStatus("Searching", slot.Name " (" slot.Field ")")
    return nm_searchForE()
}

ba_incrementHarvest()
{
    global TotalPlantersCollected, SessionPlantersCollected
    static stat_message := 0x5555, planter_counter := 4, increment := 1
    TotalPlantersCollected += increment
    SessionPlantersCollected += increment
    PostSubmacroMessage("StatMonitor", stat_message, planter_counter, increment)
    IniWrite TotalPlantersCollected, PlanterRules.Config, "Status", "TotalPlantersCollected"
    IniWrite SessionPlantersCollected, PlanterRules.Config, "Status", "SessionPlantersCollected"
}

nm_gotoPlanter(location, waitEnd := 1){
    global HiveConfirmed:=0
    path := paths["gtp"][StrReplace(location, " ")]

    nm_setShiftLock(0)

    nm_createPath(path)
    KeyWait "F14", "D T5 L"
    if WaitEnd
    {
        KeyWait "F14", "T120 L"
        nm_endWalk()
    }
}

nm_planterSS(){
    Global

    Loop 3 {
        If (PlanterSS%A_Index%) {
            nm_setShiftLock(0)
            nm_Reset(nm_Reset(1, ((PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Pine Tree") || (PlanterField%A_Index% = "Pumpkin") || (PlanterField%A_Index% = "Cactus") || (PlanterField%A_Index% = "Spider")) ? min(20000, (60-HiveBees)*1000) : 0))
            nm_setStatus("Traveling", PlanterName%A_Index% " (" PlanterField%A_Index% ")")
            nm_gotoPlanter(PlanterField%A_Index%, 1)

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

            PlanterSS%A_Index%:=0
            IniWrite 0, "settings\nm_config.ini", "Planters", "PlanterSS" A_Index
        }
    }
}

nm_PlanterDetection()
{
    static pBMProgressStart, pBMProgressEnd, pBMRemain

    ;defines the bitmaps via hex color
    if !(IsSet(pBMProgressStart) && IsSet(pBMProgressEnd) && IsSet(pBMRemain))
    {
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
        x := SubStr(PStart, 1, InStr(PStart, ",")-1), y := SubStr(PStart, InStr(PStart, ",")+1)
        sPlanterEnd := Gdip_ImageSearch(pBMScreen, pBMProgressEnd, &PEnd, x, y, , y+2, , , 8)
        sPBarEnd := Gdip_ImageSearch(pBMScreen, pBMRemain, &PBarEnd, x, y, , y+8, , , 8)
    }

    Gdip_DisposeImage(pBMScreen)

    if !((sPlanterStart = 0) || (sPlanterEnd = 0) || (sPBarEnd = 0))
    {
        cx2 := SubStr(PEnd, 1, InStr(PEnd, ",")-1)+1, dx2 := SubStr(PBarEnd, 1, InStr(PBarEnd, ",")-1)+1
        PlanterBarRemain := Round((dx2-cx2)/(dx2-x)*100, 2)
        PlanterBarProgress := (cx2-x)/(dx2-x)
        return PlanterBarProgress
    }
    else
        return 0
}

nm_PlanterTimeUpdate(FieldName, SetStatus := 1)
{
    global
    local i, field, k, v, r:=0, PlanterGrowTime, PlanterBarProgress, CurrentPlanterBarProgress, NewPlanterBarProgress, VerifiedPlanterBarProgress

    Loop 3
    {
        i := A_Index
        if ((((PlanterMode = 2) && HarvestFullGrown) || ((PlanterMode = 1) && (PlanterHarvestFull%i% = "Full"))) && (PlanterField%i% = FieldName))
        {
            field := StrReplace(FieldName, " ")
            for k,v in %field%Planters
            {
                if (v[1] = PlanterName%i%)
                {
                    PlanterGrowTime := v[4]
                    break
                }
            }

            sendinput "{" RotUp " 4}"
            Sleep 200

            ; get prior PlanterBarProgress bounds for comparison
            CurrentPlanterBarProgress := 1 - ((PlanterHarvestTime%i% - nowUnix()) / 3600 / PlanterGrowTime)  ; PlanterBarProgress0

            Loop 20
            {
                if (((PlanterBarProgress := nm_PlanterDetection()) > 0) && PlanterBarProgress <= 1)
                {
                    ; if new estimate within +/-10%, update
                    if (Abs(PlanterBarProgress - CurrentPlanterBarProgress) <= 0.10)
                    {
                        PlanterHarvestTime%i% := nowUnix() + Round((1 - PlanterBarProgress) * PlanterGrowTime * 3600)
                        IniWrite PlanterHarvestTime%i%, "settings\nm_config.ini", "Planters", "PlanterHarvestTime" i
                        (SetStatus) && nm_setStatus("Detected", PlanterName%i% "`nField: " FieldName " - Est. Progress: " Round(PlanterBarProgress*100) "%")
                        ;NewPlanterBarProgress := PlanterBarProgress  ; variable only needed here for testing status update
                        break
                    }
                    else ; if new estimate not within +/-10%, screenshot again
                    {
                        NewPlanterBarProgress := PlanterBarProgress  ; PlanterBarProgress1

                        sleep 2000

                        sendinput "{" RotRight " 2}"
                        sleep 100
                        PlanterBarProgress := nm_PlanterDetection()
                        sendinput "{" RotLeft " 2}"
                        sleep 100

                        ; if second screenshot within +/-10% of first, update
                        if ((PlanterBarProgress > 0) && (PlanterBarProgress <= 1) && (Abs(PlanterBarProgress - NewPlanterBarProgress) <= 0.10))
                        {
                            VerifiedPlanterBarProgress := PlanterBarProgress  ; PlanterBarProgress2, variable only needed for testing status update
                            PlanterBarProgress := (NewPlanterBarProgress + PlanterBarProgress) / 2

                            PlanterHarvestTime%i% := nowUnix() + Round((1 - PlanterBarProgress) * PlanterGrowTime * 3600)
                            IniWrite PlanterHarvestTime%i%, "settings\nm_config.ini", "Planters", "PlanterHarvestTime" i
                            (SetStatus) && nm_setStatus("Detected", PlanterName%i% "`nField: " FieldName " - Est. Progress: " Round(PlanterBarProgress*100) "%")
                            break
                        }
                    }
                }

                Sleep 100
                sendinput "{" ZoomOut "}"
                if (A_Index = 10)
                {
                    sendinput "{" RotLeft " 2}"
                    r := 1
                }
            }
            sendinput "{" RotDown " 4}" ((r = 1) ? "{" RotRight " 2}" : "")
            Sleep 500
        }
    }
}
