/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

global LastComfortingField, LastRefreshingField, LastSatisfyingField, LastMotivatingField, LastInvigoratingField
global PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3
global PlanterNectar1, PlanterNectar2, PlanterNectar3

global MPlanterSmoking1, MPlanterSmoking2, MPlanterSmoking3
global PlanterHarvestNow1, PlanterHarvestNow2, PlanterHarvestNow3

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

ba_planter()
{
    global CurrentField, PlanterSS1, PlanterSS2, PlanterSS3

    if PlanterMode != PlanterRules.Automatic || ba_interrupted()
        return

    for slot in ba_getSlots()
        ba_saveSlot(slot.Index, {MPlanterHold: 0, MPlanterSmoking: 0})

    if PlanterSS1 || PlanterSS2 || PlanterSS3
        nm_planterSS()

    slots := ba_getSlots()
    levels := ba_GetNectarPercent()
    queue := ba_queueHarvests(slots, levels, ba_fieldNectar(CurrentField))

    if !ba_harvestReady(queue) || ba_interrupted()
        return

    if queue.Length
        levels := ba_GetNectarPercent()

    if levels
        ba_fillSlots(levels)
}

ba_getSlots()
{
    global
    local slots := [], i
    loop PlanterRules.Slots {
        i := A_Index
        slots.Push({Index: i, Name: PlanterName%i%, Field: PlanterField%i%, Nectar: PlanterNectar%i%,
            Due: PlanterHarvestTime%i%, Estimate: PlanterEstPercent%i%, Forced: PlanterHarvestNow%i%})
    }
    return slots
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

ba_clearPlanterSlot(index)
{
    ba_saveSlot(index, {PlanterName: "None", PlanterField: "None", PlanterNectar: "None",
        PlanterHarvestTime: PlanterRules.EmptyTime, PlanterEstPercent: 0, PlanterHarvestNow: 0,
        PlanterGlitter: 0, PlanterGlitterC: 0, PlanterHarvestFull: "", MPlanterHold: 0, MPlanterSmoking: 0})
}

ba_savePlacedPlanter(index, task)
{
    global
    static sync_window_seconds := 600
    local key, slot, item, saved, reduction, now := nowUnix(), due := now+task.Seconds
    local slots := ba_getSlots(), estimate := task.Estimate

    if !AutomaticHarvestInterval && !HarvestFullGrown {
        due := now + Min(task.GrowTime, Round(HarvestInterval*PlanterRules.Hour))
        for slot in slots
            if slot.Name != "None" && !slot.Forced && slot.Due > now
                due := Min(due, slot.Due)
        estimate := Min(PlanterRules.Cap, (due-now)*task.Rate/PlanterRules.SecondsPerPercent)
    }

    ba_saveSlot(index, {PlanterName: task.Name, PlanterField: task.Field, PlanterNectar: task.Nectar,
        PlanterHarvestTime: due, PlanterEstPercent: estimate, PlanterHarvestNow: 0,
        PlanterHarvestFull: "", PlanterGlitterC: 0, PlanterGlitter: 0, MPlanterHold: 0, MPlanterSmoking: 0})

    if PlanterMode = PlanterRules.Automatic {
        key := "Last" task.Nectar "Field"
        %key% := task.Field
        IniWrite task.Field, PlanterRules.Config, "Planters", key
    }

    if HarvestFullGrown
        return

    for slot in slots {
        reduction := slot.Due-due
        if slot.Name = "None" || slot.Forced || reduction <= 0 || reduction >= sync_window_seconds
            continue
        if !PlanterData.Has(slot.Field)
            continue
        for item in PlanterData[slot.Field].Types {
            if item.Name != slot.Name
                continue
            saved := Max(0, slot.Estimate-reduction*item.Rate/PlanterRules.SecondsPerPercent)
            ba_saveSlot(slot.Index, {PlanterHarvestTime: due, PlanterEstPercent: saved})
            break
        }
    }
}

ba_queueHarvests(slots, levels, current_nectar)
{
    global CurrentField, GatherFieldSipping, GotoPlanterField, HarvestFullGrown, AutomaticHarvestInterval
    queue := [], early := Map(), now := nowUnix()

    auto_harvest := AutomaticHarvestInterval && !HarvestFullGrown
    relocate := auto_harvest && GatherFieldSipping && !GotoPlanterField
    if levels && auto_harvest {
        for nectar, current in levels {
            projected := current
            for slot in slots
                if slot.Name != "None" && slot.Nectar = nectar
                    projected += slot.Estimate
            if current > PlanterRules.FullReading || projected > PlanterRules.Excess
                || (current > PlanterRules.NearCap && projected > PlanterRules.Overflow)
                early[nectar] := true
        }
    }

    for slot in slots {
        if slot.Name = "None" || !PlanterData.Has(slot.Field)
            continue

        sipping := relocate && slot.Nectar = current_nectar && slot.Field != CurrentField

        if slot.Forced || slot.Due <= now || sipping || early.Has(slot.Nectar)
            queue.Push(slot)
    }
    return queue
}

ba_harvestReady(queue)
{
    for slot in queue {
        loop PlanterRules.HarvestAttempts {
            if ba_interrupted()
                return false

            if ba_harvestPlanter(slot)
                break

            if A_Index = PlanterRules.HarvestAttempts
                nm_setStatus("Error", "Could not verify harvest of " slot.Name " in " slot.Field)
        }
    }
    return true
}

ba_occupied(slots)
{
    blocked := Map(), blocked.CaseSense := false

    for slot in slots {
        if slot.Name = "None"
            continue

        blocked[slot.Field] := blocked[slot.Name] := true
    }
    return blocked
}

ba_fillSlots(levels)
{
    global MaxAllowedPlanters
    static skipped := Map()

    slots := ba_getSlots(), blocked := ba_occupied(slots), free := []

    for slot in slots
        if slot.Name = "None"
            free.Push(slot.Index)

    available := Min(MaxAllowedPlanters, PlanterRules.Slots) - (slots.Length-free.Length)

    if available <= 0
        return

    pending := []
    loop PlanterRules.PlacementAttempts {
        if available <= 0 || ba_interrupted()
            return

        if !pending.Length {
            pending := ba_plan(levels, ba_getSlots(), blocked, available, skipped)
            if !pending.Length
                return
        }

        task := pending.RemoveAt(1)
        result := ba_placePlanter(task)

        if result = "Placed" {
            ba_savePlacedPlanter(free.RemoveAt(1), task)
            blocked[task.Field] := blocked[task.Name] := true
            if skipped.Has(task.Nectar)
                skipped.Delete(task.Nectar)
            for nectar, count in skipped
                skipped[nectar] := count+1
            available--
            continue
        }

        if result != "Busy" && result != "Missing"
            return

        blocked[result = "Busy" ? task.Field : task.Name] := true
        pending := []
    }
}

ba_plan(levels, slots, blocked, limit, skipped := Map())
{
    global
    local types := Map(), needs := [], now := nowUnix(), cap := PlanterRules.Cap, unit := PlanterRules.SecondsPerPercent
    local name, rank, slot, need, field, data, key, item, seconds, estimate, available, net, to_cap, horizon, fixed
    local task, events, event, elapsed, level, options, group, groups, mask, used, states, next_states, state, option
    local best_deficit, overdue_placements, longest_wait := 0, overdue_index := 0, group_limit
    local tasks, reserve, repeats, best, index, sipping, previous, count

    if limit <= 0
        return []

    fixed := !HarvestFullGrown && !AutomaticHarvestInterval

    if fixed && (!IsNumber(HarvestInterval) || HarvestInterval <= 0)
        return []
        
    horizon := fixed ? Round(HarvestInterval*PlanterRules.Hour) : 0

    if fixed {
        for slot in slots
            if slot.Name != "None" && !slot.Forced && slot.Due > now
                horizon := Min(horizon, slot.Due-now)
    }

    for index, name in planternames
        if %name%Check && !blocked.Has(name)
            types[name] := 1 << (index-1)

    loop nectarnames.Length {
        rank := A_Index
        name := n%rank%priority

        if name = "None"
            break

        if !levels.Has(name)
            continue

        need := {Minimum: n%rank%minPercent, Current: levels[name],
            Last: Last%name%Field, Events: [], Choices: []}
        available := cap-need.Current
        for slot in slots {
            if slot.Name = "None" || slot.Nectar != name
                continue
            available -= slot.Estimate
            need.Events.Push({Seconds: Max(0, slot.Due-now), Estimate: slot.Estimate})
        }

        sipping := GatherFieldSipping && !GotoPlanterField && name = ba_fieldNectar(CurrentField)
        for field, data in PlanterData {
            if data.Nectar != name || blocked.Has(field) || (sipping && field != CurrentField)
                continue
            key := StrReplace(field, " ")
            if !%key%FieldCheck
                continue
            for item in data.Types {

                if !types.Has(item.Name)
                    continue

                seconds := fixed ? Min(horizon, item.GrowTime) : item.GrowTime

                if AutomaticHarvestInterval && !HarvestFullGrown {
                    net := item.Rate-1
                    to_cap := net > 0 ? Min(cap/item.Rate, Max(0,available)/net) : cap/item.Rate
                    seconds := Min(seconds, Max(PlanterRules.MinimumAutoHours*PlanterRules.Hour, Floor(to_cap*unit)))
                }

                estimate := Min(cap, seconds * item.Rate / unit)
                horizon := Max(horizon, seconds)
                need.Choices.Push({Name: item.Name, Field: field, Nectar: name, Bit: types[item.Name],
                    Seconds: seconds, GrowTime: item.GrowTime, Rate: item.Rate, Estimate: estimate, Repeat: field = need.Last})
            }
        }

        if need.Choices.Length
            needs.Push(need)
        if !need.Choices.Length || need.Current >= need.Minimum || need.Events.Length {
            if skipped.Has(name)
                skipped.Delete(name)
            continue
        }

        skipped[name] := skipped.Get(name, 0)
        ; Allow one full round of placements per priority rank before reserving a slot.
        overdue_placements := skipped[name] - rank*MaxAllowedPlanters
        if overdue_placements >= 0 && (!overdue_index || overdue_placements > longest_wait) {
            longest_wait := overdue_placements
            overdue_index := needs.Length
        }
    }

    if overdue_index
        needs.InsertAt(1, needs.RemoveAt(overdue_index))

    states := Map(0, {Tasks: [], Reserve: 0, Repeats: 0})
    for index, need in needs {
        group_limit := overdue_index && index = 1 ? 1 : limit
        groups := [{Tasks: [], Mask: 0, Repeats: 0}]
        previous := ""
        for task in need.Choices {
            if task.Field != previous {
                count := groups.Length
                previous := task.Field
            }

            loop count {
                group := groups[A_Index]

                if group.Mask & task.Bit || group.Tasks.Length >= group_limit
                    continue

                tasks := group.Tasks.Clone()
                tasks.Push(task)
                groups.Push({Tasks: tasks, Mask: group.Mask | task.Bit, Repeats: group.Repeats+task.Repeat})
            }
        }

        options := Map()
        for group in groups {
            events := need.Events.Clone()
            events.Push(group.Tasks*)
            level := need.Current, elapsed := 0

            while events.Length {
                index := 1

                for key, event in events
                    if event.Seconds < events[index].Seconds
                        index := key

                event := events.RemoveAt(index)

                if event.Seconds > horizon
                    break

                level := Min(cap, Max(0, level-(event.Seconds-elapsed)/unit)+event.Estimate)
                elapsed := event.Seconds
            }

            level := Max(0, level-(horizon-elapsed)/unit)
            group.Deficit := Max(0, need.Minimum-level)
            group.Reserve := (cap-level)**2
            best := options.Get(group.Mask, false)

            if !best || group.Deficit < best.Deficit || (group.Deficit = best.Deficit &&
                (group.Reserve < best.Reserve || (group.Reserve = best.Reserve && group.Repeats < best.Repeats)))
                options[group.Mask] := group
        }

        best_deficit := cap
        next_states := Map()
        for used, state in states {
            for mask, option in options {

                if used & mask || state.Tasks.Length+option.Tasks.Length > limit
                    continue

                if option.Deficit > best_deficit
                    continue

                if option.Deficit < best_deficit {
                    best_deficit := option.Deficit
                    next_states.Clear()
                }

                key := used | mask
                reserve := state.Reserve+option.Reserve
                repeats := state.Repeats+option.Repeats
                best := next_states.Get(key, false)

                if best && (reserve > best.Reserve || (reserve = best.Reserve && repeats >= best.Repeats))
                    continue
                    
                tasks := state.Tasks.Clone()
                tasks.Push(option.Tasks*)
                next_states[key] := {Tasks: tasks, Reserve: reserve, Repeats: repeats}
            }
        }

        states := next_states
    }

    best := false
    for mask, state in states {

        if best && state.Tasks.Length < best.Tasks.Length
            continue

        if !best || state.Tasks.Length > best.Tasks.Length || state.Reserve < best.Reserve
            || (state.Reserve = best.Reserve && state.Repeats < best.Repeats)
            best := state
    }
    return best.Tasks
}

ba_GetNectarPercent(nectar := "")
{
    global windowX, windowY, windowWidth, windowHeight
    static colors := Map(0x7E9EB3,"Comforting", 0x937DB3, "Motivating", 0xB398A7, "Satisfying", 0x78B375, "Refreshing", 0xB35951, "Invigorating")
    static bar_height := 38, rgb_mask := 0xFFFFFF, pixel_bytes := 4
    static bar_top := 30, strip_width := 861, strip_height := 121, read_only := 1

    if !(hwnd := GetRobloxHWND()) || !GetRobloxClientPos(hwnd)
        return false

    top := GetYOffset(hwnd) + bar_top
    width := Min(strip_width, windowWidth), height := Min(strip_height, windowHeight-top)
    screen := Gdip_BitmapFromScreen(windowX "|" (windowY+top) "|" width "|" height)

    locked := false
    try {
        if Gdip_LockBits(screen, 0, 0, width, height, &stride, &scan, &data, read_only)
            return false

        locked := true
        levels := Map()

        for color, name in colors
            levels[name] := 0

        loop width {
            ptr := scan + (A_Index-1)*pixel_bytes
            previous := -1, run := 0
            loop height {
                color := NumGet(ptr, "UInt") & rgb_mask
                ptr += stride
                run := color = previous ? run+1 : 1
                previous := color
                if colors.Has(color) {
                    name := colors[color]
                    levels[name] := Max(levels[name], Min(run, bar_height))
                }
            }
        }

        for name, pixels in levels
            levels[name] := pixels * PlanterRules.Cap / bar_height
        return nectar = "" ? levels : levels.Get(nectar, 0)

    } finally {
        if locked
            Gdip_UnlockBits(screen, &data)
        Gdip_DisposeImage(screen)
    }
}

ba_fieldNectar(field) => PlanterData.Has(field) ? PlanterData[field].Nectar : "None"

ba_PlanterPrompt(choice)
{
    global windowX, windowY, windowWidth, windowHeight
    static prompt_width := 500, prompt_height := 200, top_offset := 75
    static prompt_timeout := 10000, clear_timeout := 15000, stable_frames := 2
    static hover_ms := 150, park_x := 350, park_y := 100

    if !(hwnd := GetRobloxHWND())
        return false

    started := A_TickCount, clicked := false, clear := 0
    while A_TickCount-started < (clicked ? clear_timeout : prompt_timeout) {
        if !GetRobloxClientPos(hwnd)
            return false

        x := windowX + (windowWidth-prompt_width)//2
        y := windowY + windowHeight//2 - top_offset
        screen := Gdip_BitmapFromScreen(x "|" y "|" prompt_width "|" prompt_height)
        found := nm_textPrompt(screen, choice, &dx, &dy)
        visible := found || (clicked && nm_textPrompt(screen, choice = "Yes" ? "No" : "Yes"))
        Gdip_DisposeImage(screen)

        if !clicked && found {
            MouseMove x+dx, y+dy
            Sleep hover_ms
            Click
            MouseMove windowX+park_x, windowY+GetYOffset(hwnd)+park_y
            started := A_TickCount
            clicked := true
        }

        if clicked {
            clear := visible ? 0 : clear+1
            if clear >= stable_frames
                return true
        }

        Sleep PlanterRules.PollMs
    }

    return false
}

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

ba_placePlanter(task)
{
    global windowX, windowY
    static inventory_x := 1, inventory_y := 2

    nm_updateAction("Planters")
    pos := ba_inventoryAt(task.Field, task.Name)

    if !pos
        return "Missing"

    if !GetRobloxClientPos() || ba_interrupted()
        return "Interrupted"
        
    nm_setStatus("Placing", task.Name)
    MouseMove windowX+pos[inventory_x], windowY+pos[inventory_y]
    Click

    if !ba_PlanterPrompt("Yes") {
        nm_setStatus("Error", "Placement not confirmed for " task.Name)
        return "Unconfirmed"
    }

    return ba_placementResult()
}

ba_placementResult()
{
    global OCREngine, windowX, windowY, windowWidth, windowHeight
    static message_frames := 10
    read_ok := false
    loop message_frames {

        if !GetRobloxClientPos() || !OCREngine
            return "Unconfirmed"
            
        width := windowWidth//2, height := windowHeight//2
        screen := Gdip_BitmapFromScreen((windowX+width) "|" (windowY+height) "|" width "|" height)
        result := false
        try result := OCREngine.ReadFromGpBitmap(screen)
        Gdip_DisposeImage(screen)
        if result {
            read_ok := true
            switch 
            {
                case InStr(result.Text, PlanterRules.Slots " Planters"):
                    return "Limit"
                case InStr(result.Text, "already in"):
                    return "Busy"
                case InStr(result.Text, "already have"):
                    return "Missing"
                case InStr(result.Text, "not in a field"):
                    return "Unconfirmed"
            }
        }
        Sleep PlanterRules.PollMs
    }

    return read_ok ? "Placed" : "Unconfirmed"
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

ba_harvestPlanter(slot)
{
    global SC_E, HarvestFullGrown, GatherPlanterLoot, HiveBees
    static mob_fields := Map("Rose", true, "Pine Tree", true, "Pumpkin", true, "Cactus" ,true, "Spider", true)
    static bee_target := 60, wait_per_bee := 1000, max_wait := 20000
    static interact_ms := 100

    nm_updateAction("Planters")
    wait := GatherPlanterLoot && mob_fields.Has(slot.Field) ? Min(max_wait, Max(0, bee_target-HiveBees)*wait_per_bee) : 0

    nm_setShiftLock(0)
    nm_Reset(1, wait)
    nm_setStatus("Traveling", slot.Name " (" slot.Field ")")
    nm_gotoPlanter(slot.Field)

    if !ba_findPlanter(slot) {
        nm_setStatus("Checking", "Phantom Planter: " slot.Name)
        if !ba_returned(slot)
            return false
        ba_clearPlanterSlot(slot.Index)
        return true
    }
    if ba_interrupted()
        return false

    nm_setStatus("Collecting", slot.Name " (" slot.Field ")")
    SendInput "{" SC_E " down}"
    Sleep interact_ms
    SendInput "{" SC_E " up}"

    wait_full := !slot.Forced && HarvestFullGrown

    if !ba_PlanterPrompt(wait_full ? "No" : "Yes") {
        if !ba_returned(slot)
            return false

    } else if wait_full {
        nm_PlanterTimeUpdate(slot.Field)
        return true
    }

    ba_clearPlanterSlot(slot.Index)
    ba_incrementHarvest()
    ba_collectLoot(slot.Field, GatherPlanterLoot)
    return true
}

ba_returned(slot)
{
    ; check if a planter was given back to us p simpllly
    ActivateRoblox()
    return nm_InventorySearch(slot.Name, "up", PlanterRules.InventoryScroll)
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

ba_collectLoot(field, loot)
{
    global BackKey, RightKey, ConvertFullBagHarvest, BackpackPercent, MoveSpeedNum
    static full_bag := 95, drop_delay := 1000, diagonal := 7, loot_width := 9, passes := 5
    static base_speed := 18, sidestep_ms := 1500

    if loot {
        nm_setStatus("Looting", "Planter in " field)
        Sleep drop_delay
        nm_createWalk(nm_Walk(diagonal, BackKey, RightKey))
        KeyWait "F14", PlanterRules.WalkStart
        KeyWait "F14", PlanterRules.WalkTimeout
        nm_endWalk()
        nm_loot(loot_width, passes, "left")
    }

    if BackpackPercent < full_bag || !ConvertFullBagHarvest
        return

    if loot && (field = "Cactus" || field = "Sunflower") {
        Sleep PlanterRules.FrameMs
        nm_Move(Round(sidestep_ms*base_speed/MoveSpeedNum), RightKey)
        Sleep PlanterRules.FrameMs
    }

    nm_walkFrom(field)
    DisconnectCheck()
    nm_findHiveSlot()
}
