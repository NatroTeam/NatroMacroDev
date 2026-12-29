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

ba_planter() {
    global PlanterSS1, PlanterSS2, PlanterSS3

    if PlanterMode != PlanterRules.Automatic || ba_interrupted()
        return

    for slot in ba_getSlots()
        ba_saveSlot(slot.Index, {MPlanterHold: false, MPlanterSmoking: false})

    if PlanterSS1 || PlanterSS2 || PlanterSS3
        nm_planterSS()

    queue := ba_queueHarvests(ba_getSlots())
    if !ba_harvestReady(queue) || ba_interrupted()
        return

    levels := ba_GetNectarPercent()
    if levels
        ba_fillSlots(levels)
}

ba_getSlots() {
    global
    local slots := []

    loop PlanterRules.Slots {
        slots.Push({Index: A_Index, Name: PlanterName%A_Index%, Field: PlanterField%A_Index%, Nectar: PlanterNectar%A_Index%,
            Due: PlanterHarvestTime%A_Index%, Estimate: PlanterEstPercent%A_Index%, Forced: PlanterHarvestNow%A_Index%})
    }

    return slots
}

ba_clearPlanterSlot(index) {
    ba_saveSlot(index, {PlanterName: "None", PlanterField: "None", PlanterNectar: "None",
        PlanterHarvestTime: PlanterRules.EmptyTime, PlanterEstPercent: 0, PlanterHarvestNow: false,
        PlanterGlitter: 0, PlanterGlitterC: false, PlanterHarvestFull: "", MPlanterHold: false, MPlanterSmoking: false})
}

ba_savePlacedPlanter(index, task) {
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
        PlanterHarvestTime: due, PlanterEstPercent: estimate, PlanterHarvestNow: false,
        PlanterHarvestFull: "", PlanterGlitterC: false, PlanterGlitter: 0, MPlanterHold: false, MPlanterSmoking: false})

    if PlanterMode = PlanterRules.Automatic {
        key := "Last" task.Nectar "Field"
        %key% := task.Field
        IniWrite task.Field, PlanterRules.AutoConfig, "Planters", key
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

ba_queueHarvests(slots) {
    queue := [], now := nowUnix()
    for slot in slots {
        if slot.Name = "None" || !PlanterData.Has(slot.Field)
            continue
        if slot.Forced || slot.Due <= now
            queue.Push(slot)
    }
    return queue
}

ba_harvestReady(queue) {
    for slot in queue {
        loop PlanterRules.HarvestAttempts {
            if ba_interrupted()
                return false

            if ba_harvestPlanter(slot, &unread)
                break

            if ba_interrupted()
                return false

            if unread && OCREngine { ; Keep the planter and check again next time.
                nm_setStatus("Error", "Unable to read inventory! Kept " slot.Name " in " slot.Field)
                break
            }

            if A_Index = PlanterRules.HarvestAttempts {
                ba_clearPlanterSlot(slot.Index)
                nm_setStatus("Error", "Cleared " slot.Name " in " slot.Field " after " A_Index " unconfirmed harvest attempts")
            }
        }
    }
    return true
}

ba_FieldPlanterInUseCheck(slots) {
    blocked := Map(), blocked.CaseSense := false

    for slot in slots {
        if slot.Name = "None"
            continue

        blocked[slot.Field] := blocked[slot.Name] := true
    }
    return blocked
}

ba_fillSlots(levels) {
    global MaxAllowedPlanters
    static skipped := Map()

    slots := ba_getSlots(), blocked := ba_FieldPlanterInUseCheck(slots), free := []

    for slot in slots
        if slot.Name = "None"
            free.Push(slot.Index)

    available := Min(MaxAllowedPlanters, PlanterRules.Slots) - (slots.Length-free.Length)

    if available <= 0
        return

    pending := [], unconfirmed := 0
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

        if result = "Interrupted" || result = "Limit" || (result = "Unconfirmed" && ++unconfirmed >= PlanterRules.Slots)
            return

        if result != "Missing"
            blocked[task.Field] := true
        if result != "Busy"
            blocked[task.Name] := true
        pending := []
    }
}

ba_plan(levels, slots, blocked, limit, skipped := Map()) {
    if HarvestFullGrown || !AutomaticHarvestInterval
        return ba_planCycle(levels, slots, blocked, limit, skipped)

    ; Compare the same priorities at each interval. Longer cycles win exact ties to save trips.
    best := [], best_loss := []
    for hours in PlanterRules.AutoHours {
        cycle := Round(hours*PlanterRules.Hour)
        tasks := ba_planCycle(levels, slots, blocked, limit, skipped, cycle, best_loss)
        if tasks.Length
            best := tasks
    }

    return best
}

ba_planCycle(levels, slots, blocked, limit, skipped, cycle := 0, best_loss?) {
    global
    local types := Map(), needs := [], now := nowUnix(), cap := PlanterRules.Cap, unit := PlanterRules.SecondsPerPercent
    local name, rank, slot, need, field, data, key, item, seconds, estimate, horizon, fixed, missed, span, tied := true, boundary, loss := []
    local task, events, event, elapsed, level, options, group, groups, mask, used, states, next_states, state, option
    local best_deficit, credit, tasks, reserve, repeats, best, index, sipping, previous, count

    if limit <= 0
        return []

    ; Stage 1 - Set the time used to compare plans. Fixed intervals sync to the earliest upcoming harvest.
    ; Auto looks one minimum cycle past harvest so nectar must last until the next refill.
    fixed := !HarvestFullGrown && !AutomaticHarvestInterval

    if fixed && (!IsNumber(HarvestInterval) || HarvestInterval <= 0)
        return []
        
    horizon := fixed ? Round(HarvestInterval*PlanterRules.Hour) : 0

    if cycle > 0 
        horizon := cycle + PlanterRules.CoverageSeconds

    if fixed {
        for slot in slots
            if slot.Name != "None" && !slot.Forced && slot.Due > now
                horizon := Min(horizon, slot.Due-now)
    }

    ; Stage 2 
    ; Give each available planter type one bit so overlapping choices are easy to reject.
    for index, name in planternames
        if %name%Check && !blocked.Has(name)
            types[name] := 1 << (index-1)

    ; Stage 3 
    ; Work through nectar priorities, accounting for pending harvests before estimating new yields.
    loop nectarnames.Length {
        rank := A_Index
        name := n%rank%priority

        if name = "None"
            break

        if !levels.Has(name)
            continue

        need := {Minimum: n%rank%minPercent, Current: levels[name],
            Last: Last%name%Field, Events: [], Choices: []}
        for slot in slots {
            if slot.Name = "None" || slot.Nectar != name
                continue
            need.Events.Push({Seconds: Max(0, slot.Due-now), Estimate: slot.Estimate})
        }

        ; Sipping restricts this nectar to the gather field even when that field is not enabled which i think is the intended behaviour.
        sipping := GatherFieldSipping && !GotoPlanterField && name = ba_fieldNectar(CurrentField)
        for field, data in PlanterData {
            if data.Nectar != name || blocked.Has(field) || (sipping && field != CurrentField)
                continue
            key := StrReplace(field, " ")
            if !sipping && !%key%FieldCheck
                continue
            for item in data.Types {

                if !types.Has(item.Name)
                    continue

                seconds := fixed ? Min(horizon, item.GrowTime) : item.GrowTime

                if cycle > 0
                    seconds := Min(cycle, item.GrowTime)

                estimate := Min(cap, seconds * item.Rate / unit)
                horizon := Max(horizon, seconds)
                need.Choices.Push({Name: item.Name, Field: field, Nectar: name, Bit: types[item.Name],
                    Seconds: seconds, GrowTime: item.GrowTime, Rate: item.Rate, Estimate: estimate, Repeat: field = need.Last})
            }
        }

        ; Stage 4
        ; Count missed placements while this nectar is available and has no pending harvest
        ; Waiting earns a tie break after one round per, even when the minimum is already met
        if !need.Choices.Length || need.Events.Length {
            if skipped.Has(name)
                skipped.Delete(name)
            if !need.Choices.Length
                continue
        }

        need.Credit := 0
        if !need.Events.Length {
            skipped[name] := skipped.Get(name, 0)
            need.Credit := Max(0, skipped[name] - rank*MaxAllowedPlanters + 1)
        }
        needs.Push(need)
    }

    boundary := {Seconds: horizon, Estimate: 0}
    states := Map(0, {Tasks: [], Credit: 0, Reserve: 0, Repeats: 0})
    for rank, need in needs {
        ; Stage 5
        ; Build combinations for this nectar. Only extend groups made before the current
        ; field was added because two planters cant share a field.
        groups := [{Tasks: [], Mask: 0, Repeats: 0}]
        previous := ""
        for task in need.Choices {
            if task.Field != previous {
                count := groups.Length
                previous := task.Field
            }

            loop count {
                group := groups[A_Index]

                if group.Mask & task.Bit || group.Tasks.Length >= limit
                    continue

                tasks := group.Tasks.Clone()
                tasks.Push(task)
                groups.Push({Tasks: tasks, Mask: group.Mask | task.Bit, Repeats: group.Repeats+task.Repeat})
            }
        }

        ; Stage 6 
        ; Replay harvests in time order, applying decay between them and capping each yield.
        ; Keep the best field sets for each set of planters.
        options := Map()
        for group in groups {
            events := need.Events.Clone()
            events.Push(group.Tasks*)
            events.Push(boundary)
            level := need.Current, elapsed := 0, missed := 0

            while events.Length {
                index := 1

                for key, event in events
                    if event.Seconds < events[index].Seconds
                        index := key

                event := events.RemoveAt(index)

                if event.Seconds > horizon
                    break

                span := event.Seconds-elapsed
                if cycle > 0 && need.Minimum > 0
                    missed += Max(0, span-Max(0, level-need.Minimum)*unit)
                level := Min(cap, Max(0, level-span/unit)+event.Estimate)
                elapsed := event.Seconds
            }

            group.Deficit := Max(0, need.Minimum-level)
            ; Normalize downtime to seconds per day. The ending deficit is tiebreaker.
            if cycle > 0
                group.Deficit += Round(missed/horizon*PlanterRules.DaySeconds)*(cap+1)

            ; Squaring the gap to the cap penalizes large shortfalls more heavily.
            group.Reserve := (cap-level)**2
            best := options.Get(group.Mask, false)

            if !best || group.Deficit < best.Deficit || (group.Deficit = best.Deficit &&
                (group.Repeats < best.Repeats || (group.Repeats = best.Repeats && group.Reserve < best.Reserve)))
                options[group.Mask] := group
        }

        ; Stage 7
        ; Combine compatible choices across nectars, keeping only
        ; plans with the smallest deficit at this priority to prevent lower
        ; prios from overriding it.
        best_deficit := cycle > 0 ? (PlanterRules.DaySeconds+1)*(cap+1) : cap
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
                ; count wait for each nectar
                credit := state.Credit + (mask ? need.Credit : 0)
                reserve := state.Reserve+option.Reserve
                repeats := state.Repeats+option.Repeats
                best := next_states.Get(key, false)

                if best && (credit < best.Credit || (credit = best.Credit &&
                    (repeats > best.Repeats || (repeats = best.Repeats && reserve >= best.Reserve))))
                    continue
                    
                tasks := state.Tasks.Clone()
                tasks.Push(option.Tasks*)
                next_states[key] := {Tasks: tasks, Credit: credit, Reserve: reserve, Repeats: repeats}
            }
        }

        if cycle > 0 {
            ; A worse result at the first differing priority cannot be rescued by later ones.
            if tied && best_loss.Length {
                if best_deficit > best_loss[rank]
                    return []
                tied := best_deficit = best_loss[rank]
            }
            loss.Push(best_deficit)
        }
        states := next_states
    }

    if cycle > 0 {
        if tied && best_loss.Length
            return []
        best_loss.Length := 0
        best_loss.Push(loss*)
    }

    ; Stage 8 
    ; All surviving plans tie on every minimum. Prefer filled slots, then overdue
    ; nectars, fewer repeated fields and finally smaller gaps to the cap.
    best := false
    for mask, state in states {
        if !best || state.Tasks.Length > best.Tasks.Length {
            best := state
            continue
        }
        if state.Tasks.Length < best.Tasks.Length
            continue

        if state.Credit > best.Credit || (state.Credit = best.Credit &&
            (state.Repeats < best.Repeats || (state.Repeats = best.Repeats && state.Reserve < best.Reserve)))
            best := state
    }
    
    return best.Tasks
}

ba_GetNectarPercent(nectar := "") {
    global windowX, windowY, windowWidth, windowHeight
    static bar_height := 38, rgb_mask := 0xFFFFFF, pixel_bytes := 4
    static bar_top := 30, strip_width := 861, strip_height := 121, read_only := 1
    static colors := Map(0x7E9EB3, "Comforting"
    , 0x937DB3, "Motivating"
    , 0xB398A7, "Satisfying"
    , 0x78B375, "Refreshing"
    , 0xB35951, "Invigorating")

    if !(hwnd := GetRobloxHWND()) || !GetRobloxClientPos(hwnd)
        return false

    top := GetYOffset(hwnd) + bar_top
    width := Min(strip_width, windowWidth), height := Min(strip_height, windowHeight-top)
    pBMHaystack := Gdip_BitmapFromScreen(windowX "|" (windowY+top) "|" width "|" height)

    Gdip_LockBits(pBMHaystack, 0, 0, width, height, &stride, &scan, &data, read_only)

    levels := Map()
    for color, name in colors
        levels[name] := 0

    col := 0, ptr := scan, previous := -1, run := 0
    loop width * height {
        if Mod(A_Index - 1, height) = 0 {
            ptr := scan + col * pixel_bytes
            previous := -1, run := 0
            col += 1
        }
        color := NumGet(ptr, "UInt") & rgb_mask
        ptr += stride
        run := color = previous ? run + 1 : 1
        previous := color

        if colors.Has(color) {
            name := colors[color]
            levels[name] := Max(levels[name], Min(run, bar_height))
        }
    }

    Gdip_UnlockBits(pBMHaystack, &data)
    Gdip_DisposeImage(pBMHaystack)

    for name, pixels in levels
        levels[name] := pixels * PlanterRules.Cap / bar_height

    return nectar = "" ? levels : levels.Get(nectar, 0)
}

ba_harvestPlanter(slot, &unread) {
    global SC_E, HarvestFullGrown, GatherPlanterLoot, HiveBees
    static mob_fields := Map("Rose", true, "Pine Tree", true, "Pumpkin", true, "Cactus" ,true, "Spider", true)
    static bee_target := 60, wait_per_bee := 1000, max_wait := 20000, interact_ms := 100

    unread := false
    nm_updateAction("Planters")
    wait := GatherPlanterLoot && mob_fields.Has(slot.Field) ? Min(max_wait, Max(0, bee_target-HiveBees)*wait_per_bee) : 0

    nm_setShiftLock(false)
    nm_Reset(1, wait)
    nm_setStatus("Traveling", slot.Name " (" slot.Field ")")
    nm_gotoPlanter(slot.Field)

    if !ba_findPlanter(slot) {
        nm_setStatus("Checking", "Phantom Planter: " slot.Name)
        if !ba_returned(slot, &unread)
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

    loop 50 {
        Sleep PlanterRules.PollMs
        if ba_planterEButton(false)
            break
        if A_Index = 50
            return false
    }

    wait_full := !slot.Forced && HarvestFullGrown
    if !ba_PlanterPrompt(wait_full ? "No" : "Yes", &clicked, PlanterRules.HarvestPromptMs) {
        ; a lost connection or an unread prompt hides the E button too, so check that the planter is back.
        ; paper and ticket get used up so they dont return/
        used := slot.Name = "PaperPlanter" || slot.Name = "TicketPlanter"
        if clicked || !ba_planterEButton(false) || (!used && !ba_returned(slot, &unread))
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

; check to see if we got the planter back.
ba_returned(slot, &unread) {
    ActivateRoblox()
    return nm_InventorySearch(slot.Name, "up", PlanterRules.InventoryScroll, , , , &unread)
}


ba_collectLoot(field, loot) {
    global ConvertFullBagHarvest, BackpackPercent
    static full_bag := 95, drop_delay := 1000
    static loot_path := "
    (
    nm_Walk(7, BackKey, RightKey)
    loop 5 {
        nm_Walk(9, FwdKey)
        nm_Walk(1.5, LeftKey)
        nm_Walk(9, BackKey)
        nm_Walk(1.5, LeftKey)
    }
    )"
    static sidestep_path := "nm_Walk(6.75, RightKey)"

    if loot {
        nm_setStatus("Looting", "Planter in " field)
        Sleep drop_delay
        nm_createPath(loot_path)
        KeyWait "F14", PlanterRules.WalkStart
        KeyWait "F14", PlanterRules.WalkTimeout
        nm_endWalk()
    }

    if BackpackPercent < full_bag || !ConvertFullBagHarvest
        return

    if loot && (field = "Cactus" || field = "Sunflower") {
        nm_createPath(sidestep_path)
        KeyWait "F14", PlanterRules.WalkStart
        KeyWait "F14", PlanterRules.WalkTimeout
        nm_endWalk()
    }

    nm_walkFrom(field)
    DisconnectCheck()
    nm_findHiveSlot()
}
