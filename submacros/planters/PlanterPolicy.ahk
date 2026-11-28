; Save travel timing, growth observations, and planter decisions.
#Include "PlanterPolicyMath.ahk"
#Include "PlanterTiming.ahk"

PT_RecordTravel(field, seconds) {
    if (!IsNumber(seconds) || seconds < 1 || seconds > 1800)
        return false
    key := StrReplace(field, " ") "_Travel"
    samples := []
    for _, value in StrSplit(IniRead("settings\nm_config.ini", "PlanterTiming", key, ""), "|")
        if (IsNumber(value) && value >= 1 && value <= 1800)
            samples.Push(Number(value))
    samples.Push(Round(seconds, 3))
    while (samples.Length > 3)
        samples.RemoveAt(1)
    record := ""
    for _, value in samples
        record .= (record = "" ? "" : "|") value
    IniWrite record, "settings\nm_config.ini", "PlanterTiming", key
    return true
}

PT_TravelEstimate(field) {
    record := IniRead("settings\nm_config.ini", "PlanterTiming", StrReplace(field, " ") "_Travel", "")
    return PT_TimingEstimate(record)
}

PT_Seconds(field, kind := "Travel") {
    return kind = "Tail" ? 0 : PT_TravelEstimate(field).seconds
}

PT_DispatchLead(field) {
    return PT_TravelDispatch(PT_TravelEstimate(field))
}

PG_FieldKey(field) {
    return StrReplace(field, " ") "_Degradation"
}

PG_FieldLevel(field, now) {
    return PG_DecayedLevel(IniRead("settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field), ""), now)
}

PG_FieldPlanted(field, now) {
    level := PG_FieldLevel(field, now)
    IniWrite Round(level, 4) "|" Round(now) "|busy|0", "settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field)
    return level
}

PG_FieldHarvested(field, now) {
    PG_FieldTick(field, now, PG_SessionContinuous(GetRobloxHWND()) || PG_OfflineVoucher())
    record := IniRead("settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field), "")
    level := PG_HarvestLevel(PG_DecayedLevel(record, now), PG_AccruedOf(record))
    IniWrite Round(level, 4) "|" Round(now) "|empty|0", "settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field)
    return level
}

PG_FieldCleared(field, now) {
    IniWrite Round(PG_FieldLevel(field, now), 4) "|" Round(now) "|empty|0", "settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field)
}

PG_OfflineVoucher() {
    return IniRead("settings\nm_config.ini", "Planters", "PlanterOfflineVoucher", 0) = 1
}

PG_SessionContinuous(hwnd) {
    previous := IniRead("settings\nm_config.ini", "PlanterDegradation", "SessionHandle", 0)
    IniWrite hwnd, "settings\nm_config.ini", "PlanterDegradation", "SessionHandle"
    return hwnd && previous = hwnd
}

PG_FieldTick(field, now, continuous := false) {
    record := IniRead("settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field), "")
    parts := StrSplit(record, "|")
    if (parts.Length < 3 || parts[3] != "busy" || !IsNumber(parts[1]) || !IsNumber(parts[2]))
        return
    gap := Max(0, now-Number(parts[2]))
    accrued := PG_AccruedOf(record)+(continuous ? gap : Min(gap, 150))
    IniWrite parts[1] "|" Round(now) "|busy|" Round(accrued), "settings\nm_config.ini", "PlanterDegradation", PG_FieldKey(field)
}

PG_TickFields() {
    if !(hwnd := GetRobloxHWND()) {
        IniWrite 0, "settings\nm_config.ini", "PlanterDegradation", "SessionHandle"
        return
    }
    continuous := PG_SessionContinuous(hwnd) || PG_OfflineVoucher()
    now := nowUnix(), seen := Map()
    Loop 3 {
        field := IniRead("settings\nm_config.ini", "Planters", "PlanterField" A_Index, "None")
        if (field = "None" || field = "" || seen.Has(field))
            continue
        seen[field] := 1
        PG_FieldTick(field, now, continuous)
    }
}

PG_SaveModel(slot, stats, field) {
    IniWrite stats[1] "|" field "|" stats[2] "|" stats[3] "|" stats[4],
        "settings\nm_config.ini", "Planters", "PlanterModel" slot
}

PG_EffectiveStats(slot, name, field) {
    stats := ba_GetPlanterStats(name, field)
    parts := StrSplit(IniRead("settings\nm_config.ini", "Planters", "PlanterModel" slot, ""), "|")
    if (parts.Length = 5 && name = "PlanterOfPlenty" && stats[3] = 2.25
        && parts[4] = 1.5 && parts[5] = 10.67)
        return stats
    if (parts.Length = 5 && parts[1] = name && parts[2] = field
        && IsNumber(parts[3]) && IsNumber(parts[4]) && IsNumber(parts[5])
        && parts[3] > 0 && parts[4] > 0 && parts[5] > 0)
        return [name, Number(parts[3]), Number(parts[4]), Number(parts[5])]
    return ba_GetPlanterStats(name, field)
}

PG_AdaptiveStats(stats, field) {
    return PG_AdaptiveModel(stats, field).stats
}

PG_AdaptiveModel(stats, field) {
    now := nowUnix()
    record := IniRead("settings\nm_config.ini", "PlanterCalibration", stats[1] "_" StrReplace(field, " "), "")
    model := PG_CalibratedModel(stats, record, now)
    phi := PG_Degradation(PG_FieldLevel(field, now))
    model.stats := [model.stats[1], model.stats[2], model.stats[3]*phi, model.stats[4]/phi]
    return model
}

PG_Observe(slot, name, field, progress, at) {
    if (progress <= 0 || progress >= 0.98)
        return false
    key := "PlanterObservation" slot
    previous := StrSplit(IniRead("settings\nm_config.ini", "Planters", key, ""), "|")
    sample := name "|" field "|" at "|" progress
    if (previous.Length != 4 || previous[1] != name || previous[2] != field
        || !IsNumber(previous[3]) || !IsNumber(previous[4])) {
        IniWrite sample, "settings\nm_config.ini", "Planters", key
        return false
    }
    elapsed := at-previous[3], change := progress-previous[4]
    if (elapsed < 300 || change < 0.05) {
        if (elapsed < 0 || change < -0.03)
            IniWrite sample, "settings\nm_config.ini", "Planters", key
        return false
    }
    IniWrite sample, "settings\nm_config.ini", "Planters", key
    stats := ba_GetPlanterStats(name, field)
    factor := stats[4]*3600*change/elapsed/PG_Degradation(PG_FieldLevel(field, at))
    if (factor < 0.5 || factor > 2)
        return false
    key := name "_" StrReplace(field, " ")
    record := IniRead("settings\nm_config.ini", "PlanterCalibration", key, "")
    learned := StrSplit(record, "|")
    model := PG_CalibratedModel(stats, record, at, 1)
    mean := model.stats[3]/stats[3], count := model.trusted ? Number(learned[2]) : 0
    mean := count ? 0.75*mean+0.25*factor : factor
    IniWrite mean "|" Min(100, count+1) "|" at "|" stats[4], "settings\nm_config.ini", "PlanterCalibration", key
    return true
}

PG_Intent(slot, name, field, phase := unset, full := false) {
    key := "PlanterIntent" slot
    if IsSet(phase) {
        IniWrite name "|" field "|" phase "|" (full ? 1 : 0), "settings\nm_config.ini", "Planters", key
        return {phase: phase, full: full}
    }
    parts := StrSplit(IniRead("settings\nm_config.ini", "Planters", key, ""), "|")
    return parts.Length = 4 && parts[1] = name && parts[2] = field
        ? {phase: parts[3], full: parts[4] = "1"} : {phase: "Build", full: true}
}

PT_Log(kind, slot, field, identity, predicted, observed, detail) {
    try {
        path := "settings\planter-observations.tsv"
        if (FileExist(path) && FileGetSize(path) > 1048576)
            FileMove path, path ".previous", true
        FileAppend nowUnix() "`t" kind "`t" slot "`t" field "`t" identity "`t" predicted "`t" observed "`t" detail "`n", path, "UTF-8"
    } catch {
        return false
    }
    return true
}
