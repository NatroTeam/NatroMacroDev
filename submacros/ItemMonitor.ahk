#Requires AutoHotkey v2.0
#SingleInstance Force

#Include "%A_ScriptDir%\..\lib"
#Include "Gdip_All.ahk"
#Include "Gdip_ImageSearch.ahk"
#Include "JSON.ahk"
#Include "Roblox.ahk"
#Include "DurationFromSeconds.ahk"
#Include "nowUnix.ahk"
#Include "Auxilliary.ahk"

(bitmaps := Map()).CaseSense := 0
pToken := Gdip_Startup()
#Include "..\nm_image_assets\offset\bitmaps.ahk"
#Include "..\nm_image_assets\itemmonitor\bitmaps.ahk"

SetWorkingDir A_ScriptDir "\.."
CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
SendMode "Event"

versionID := "0.4"
w := 4000, h := 1100
QueryTotal := 0
CollectedItems := Map()
LastDetectionTime := Map()
LastDetectedValue := Map()
ItemTimeline := Map()

if !A_Args.Length > 0
{
    Msgbox "This script is meant to be run by Natro Macro!"
    ExitApp()
}
else
    NatroVersionID := A_Args[1]

; obtain os
os_version := "cant detect os"
for objItem in ComObjGet("winmgmts:").ExecQuery("SELECT * FROM Win32_OperatingSystem")
	os_version := Trim(StrReplace(StrReplace(StrReplace(StrReplace(objItem.Caption, "Microsoft"), "Майкрософт"), "مايكروسوفت"), "微软"))

displayLanguage := GetPreferredDisplayLanguage()

; declare region dimensions for graphing
const_regions := Map("ItemMonitor", {x: 3000, y: 600, h: 450, w: 950, title: "ItemMonitor v" versionID}, "This Hour", {x: 3000, y: 50, h: 500, w: 950, title: "This Hour"}, "Items Gained", {x: 50, y: 50, h: 1000, w: 2900, title: "Items Gained"})
graph_regions := Map("Timeline", {x: 150, y: 890, w: 2770, h: 120})

pBM := Gdip_CreateBitmap(w, h)
G := Gdip_GraphicsFromImage(pBM)
Gdip_GraphicsClear(G, 0xff121212)
Gdip_SetSmoothingMode(G, 4)
Gdip_SetInterpolationMode(G, 7)
pBrush := Gdip_BrushCreateSolid(0xff121212), Gdip_FillRoundedRectangle(G, pBrush, -1, -1, w+1, h+1, 60), Gdip_DeleteBrush(pBrush)

; [1] Draw regions

pConstPen := Gdip_CreatePen(0xff282628, 5), pConstBrush := Gdip_BrushCreateSolid(0xff201e20)
pGraphBrush := Gdip_BrushCreateSolid(0x20201e20), pGraphPen := Gdip_CreatePen(0x40c0c0f0, 5)

for k, v in const_regions
{
    Gdip_DrawRoundedRectangle(G, pConstPen, v.x, v.y, v.w, v.h, 20)
    Gdip_FillRoundedRectangle(G, pConstBrush, v.x, v.y, v.w, v.h, 20)
    Gdip_TextToGraphics(G, v.title, "s40 Bold cffffffff x" v.x " y" (v.y + 5) " w" v.w " Center", "Segoe UI", , )
}

for k, v in graph_regions
{
    Gdip_FillRoundedRectangle(G, pGraphBrush, v.x, v.y, v.w, v.h, 20)
    Gdip_DrawRoundedRectangle(G, pGraphPen, v.x, v.y, v.w, v.h, 20)
}

Gdip_DeletePen(pConstPen), Gdip_DeletePen(pGraphPen)
Gdip_DeleteBrush(pConstBrush), Gdip_DeleteBrush(pGraphBrush)

GetPreferredDisplayLanguage()
{
    languageCount := bufferChars := 0
    if !DllCall("Kernel32\GetUserPreferredUILanguages", "UInt", 0, "UIntP", &languageCount, "Ptr", 0, "UIntP", &bufferChars) || bufferChars < 2
        return 
    languages := Buffer(bufferChars * 2, 0)
    if !DllCall("Kernel32\GetUserPreferredUILanguages", "UInt", 0, "UIntP", &languageCount, "Ptr", languages.Ptr, "UIntP", &bufferChars)
        return 
    return StrGet(languages) ; first preferred installed display language
}

SendItemReport(reportHourKey)
{
    global pBM, G, versionID, const_regions, graph_regions, Graphing, NatroVersionID, CollectedItems, QueryTotal, StartTime, SessionStartTime, os_version, displayLanguage, w, h, ItemTimeline, item_map
    pBMReport := Gdip_CloneBitmap(pBM), GReport := Gdip_GraphicsFromImage(pBMReport), Gdip_SetSmoothingMode(GReport, 4), Gdip_SetInterpolationMode(GReport, 7)
    region := graph_regions["Timeline"], maxValue := 0, maxTimelineValue := 0
    FilterDetections() ; remove errorneous values

    pPen := Gdip_CreatePen(0x40c0c0f0, 2)
    Loop 61
        i := A_Index - 1, x := region.x + (region.w * i / 60), (Mod(i, 10) = 0) ? (Gdip_DrawLine(GReport, pPen, x, region.y, x, region.y + region.h), Gdip_DrawLine(GReport, pPen, x, region.y + region.h, x, region.y + region.h + 45), Gdip_TextToGraphics(GReport, FormatTime(DateAdd(A_Now, (i - 60) * 60, "Seconds"), "HH:mm"), "s20 Center Bold cffFFFFFF x" (x - 40) " y" (region.y + region.h + 50) " w80", "Segoe UI")) : Gdip_DrawLine(GReport, pPen, x, region.y + region.h, x, region.y + region.h + 25)
    Gdip_DrawLine(GReport, pPen, region.x, region.y + region.h / 2, region.x + region.w, region.y + region.h / 2), Gdip_DeletePen(pPen)

    if (CollectedItems.Count > 0)
    {
        filteredItems := Map()
        for itemName, quantity in CollectedItems
            if (itemName != "Honey" && itemName != "Treat")
                filteredItems[itemName] := quantity
        maxValue := filteredItems.Count > 0 ? maxX(filteredItems) : 0
        
        pPen := Gdip_CreatePen(0x40c0c0f0, 2)
        Gdip_TextToGraphics(GReport, FormatNumber(maxValue), "s18 Right Bold cffFFFFFF x" (region.x - 105) " y" (region.y - 10) " w90", "Segoe UI")
        Gdip_TextToGraphics(GReport, FormatNumber(maxValue // 2), "s18 Right Bold cffFFFFFF x" (region.x - 105) " y" (region.y + region.h / 2 - 10) " w90", "Segoe UI")
        Gdip_TextToGraphics(GReport, "0", "s18 Right Bold cffFFFFFF x" (region.x - 70) " y" (region.y + region.h - 10) " w60", "Segoe UI"), Gdip_DeletePen(pPen)
    }

    maxTimelineValue := ItemTimeline.Count > 0 ? maxX(ItemTimeline) : 0

    if (maxTimelineValue > 0)
    {
        barWidth := region.w / 60
        Loop 60
        {
            minute := A_Index - 1, count := ItemTimeline.Has(minute) ? ItemTimeline[minute] : 0
            if count > 0
                x := region.x + (barWidth * minute), barHeight := (region.h * count / maxTimelineValue), y := region.y + region.h - barHeight, pBrush := Gdip_BrushCreateSolid(0xFF00FF00), Gdip_FillRectangle(GReport, pBrush, x + 2, y, barWidth - 4, barHeight), Gdip_DeleteBrush(pBrush), pPen := Gdip_CreatePen(0xFF00AA00, 1), Gdip_DrawRectangle(GReport, pPen, x + 2, y, barWidth - 4, barHeight), Gdip_DeletePen(pPen)
        }
    }

    region := const_regions["This Hour"], pBrush := Gdip_BrushCreateSolid(0xff201e20), Gdip_FillRoundedRectangle(GReport, pBrush, region.x + 5, region.y + 60, region.w - 10, region.h - 65, 15), Gdip_DeleteBrush(pBrush)

    if (CollectedItems.Count > 0)
    {
        sortedItems := []
        for itemName, quantity in CollectedItems
        {
            if (itemName != "Honey" && itemName != "Treat")
                sortedItems.Push({name: itemName, qty: quantity})
        }
        
        QuickSort(sortedItems, "qty")

        colors := Map(1, 0xFFFFD700, 2, 0xFFC0C0C0, 3, 0xFFCD7F32), cardWidth := 280, cardHeight := 360, spacing := 20, totalWidth := (cardWidth * 3) + (spacing * 2), startX := region.x + (region.w - totalWidth) / 2, startY := region.y + 80
        order := [1, 2, 3]

        Loop Min(3, sortedItems.Length)
        {
            rank := A_Index, displayPos := order[rank], item := sortedItems[rank], cardX := startX + (displayPos - 1) * (cardWidth + spacing)
            pBrush := Gdip_BrushCreateSolid(0xff2a2a2a), Gdip_FillRoundedRectangle(GReport, pBrush, cardX, startY, cardWidth, cardHeight, 15), Gdip_DeleteBrush(pBrush)
            pPen := Gdip_CreatePen(colors[rank], 3), Gdip_DrawRoundedRectangle(GReport, pPen, cardX, startY, cardWidth, cardHeight, 15), Gdip_DeletePen(pPen)
            iconSize := 100, iconX := cardX + (cardWidth - iconSize) / 2, iconY := startY + 40
            Gdip_DrawImage(GReport, item_map[item.name].pBMToGraph, iconX, iconY, iconSize, iconSize)
            
            nameSize := 26, nameMaxWidth := cardWidth - 20
            Loop {
                pos := Gdip_TextToGraphics(GReport, item.name, "s" nameSize " Bold c00ffffff x0 y0", "Segoe UI")
                textWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
                if (textWidth <= nameMaxWidth || nameSize <= 14)
                    break
                nameSize -= 2
            }
            Gdip_TextToGraphics(GReport, item.name, "s" nameSize " Center Bold cffFFFFFF x" cardX " y" (startY + 150) " w" cardWidth, "Segoe UI")
            Gdip_TextToGraphics(GReport, "+" FormatNumber(item.qty), "s32 Center Bold cff00ff00 x" cardX " y" (startY + 190) " w" cardWidth, "Segoe UI")
            Gdip_TextToGraphics(GReport, "#" rank, "s60 Center Bold cff" SubStr(Format("{:08X}", colors[rank]), 3) " x" cardX " y" (startY + 240) " w" cardWidth, "Segoe UI")
        }
    }

    region := const_regions["ItemMonitor"], pBrush := Gdip_BrushCreateSolid(0xff201e20), Gdip_FillRoundedRectangle(GReport, pBrush, region.x + 5, region.y + 60, region.w - 10, region.h - 65, 15), Gdip_DeleteBrush(pBrush)
    lineHeight := 50, startY := region.y + 70, reportBoundary := reportHourKey "0000"
    hourSeconds := DateDiff(reportBoundary, StartTime, "Seconds")
    sessionSeconds := DateDiff(reportBoundary, SessionStartTime, "Seconds")
    eggData := (Random(1, 100) = 1) ? EasterEgg() : ""

    yPos := startY
    pos := Gdip_TextToGraphics(GReport, "By prodbyichigo & Myurius", "s32 Bold c00ffffff x0 y0", "Segoe UI"), totalWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1), startX := region.x + (region.w - totalWidth) / 2
    pos := Gdip_TextToGraphics(GReport, "By ", "s32 Left Bold cffC0C0C0 x" startX " y" yPos, "Segoe UI"), currentX := SubStr(pos, 1, InStr(pos, "|", , , 1)-1) + SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)

    pos := Gdip_TextToGraphics(GReport, "prodbyichigo ", "s32 Bold c00ffffff x0 y0", "Segoe UI"), ichigoWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
    pBrush := Gdip_CreateLinearGrBrushFromRect(currentX, yPos, ichigoWidth, 32, 0x00000000, 0x00000000, 0), Gdip_SetLinearGrBrushPresetBlend(pBrush, [0.0, 1], [0xff6f00ff, 0xff4f5bff]), pPen := Gdip_CreatePenFromBrush(pBrush, 1)
    Gdip_DrawOrientedString(GReport, "prodbyichigo ", "Segoe UI", 32, 1, currentX, yPos, ichigoWidth, 32, 0, pBrush, pPen), Gdip_DeletePen(pPen), Gdip_DeleteBrush(pBrush), currentX += ichigoWidth

    Gdip_TextToGraphics(GReport, "&", "s32 Left Bold cffC0C0C0 x" currentX " y" yPos, "Segoe UI"), pos := Gdip_TextToGraphics(GReport, " & ", "s32 Bold c00ffffff x0 y0", "Segoe UI"), ampWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1), currentX += ampWidth
    
    pos := Gdip_TextToGraphics(GReport, "Myurius", "s32 Bold c00ffffff x0 y0", "Segoe UI"), myuriusWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
    pBrush := Gdip_CreateLinearGrBrushFromRect(currentX - 8, yPos, myuriusWidth, 32, 0x00000000, 0x00000000, 0), Gdip_SetLinearGrBrushPresetBlend(pBrush, [0.0, 1], [0xff9900ff, 0xff6600ff]), pPen := Gdip_CreatePenFromBrush(pBrush, 1)
    Gdip_DrawOrientedString(GReport, "Myurius", "Segoe UI", 32, 1, currentX - 8, yPos, myuriusWidth, 32, 0, pBrush, pPen), Gdip_DeletePen(pPen), Gdip_DeleteBrush(pBrush)

    yPos += lineHeight
    localeType := displayLanguage != "" ? "Str" : "Ptr", localeName := displayLanguage != "" ? displayLanguage : 0
    formatStr := Buffer(512, 0), DllCall("GetLocaleInfoEx", localeType, localeName, "UInt", 0x20, "Ptr", formatStr.Ptr, "Int", 256)
    dateStr := Buffer(1024, 0), DllCall("GetDateFormatEx", localeType, localeName, "UInt", 0, "Ptr", 0, "Str", StrReplace(StrReplace(StrReplace(StrReplace(StrGet(formatStr), ", dddd"), "dddd, "), " dddd"), "dddd "), "Ptr", dateStr.Ptr, "Int", 512, "Ptr", 0)
    dateSpan := FormatTime(DateAdd(reportBoundary, -1, "Hours"), "HH:mm") " - " FormatTime(reportBoundary, "HH:mm") " • " StrGet(dateStr)
    lines := [dateSpan, "Queries Per Sec: " (hourSeconds > 0 ? Format("{:.2f}", QueryTotal / hourSeconds) : "0"), "Session Time: " DurationFromSeconds(sessionSeconds), os_version, eggData ? eggData.text : "Language Detected: " (displayLanguage != "" ? displayLanguage : "N/A")]
    for i, t in lines
    {
        if (i = 5 && eggData)
        {
            fontSize := 32, maxWidth := region.w - 40
            loop
            {
                pos := Gdip_TextToGraphics(GReport, t, "s" fontSize " Center Bold c00ffffff x0 y0", "Segoe UI")
                textWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
                if (textWidth <= maxWidth || fontSize <= 16)
                    break
                fontSize -= 2
            }
            textX := region.x + (region.w - textWidth) / 2
            pBrush := Gdip_CreateLinearGrBrushFromRect(textX, yPos + (i - 1) * lineHeight, textWidth, fontSize, 0x00000000, 0x00000000, 0)
            Gdip_SetLinearGrBrushPresetBlend(pBrush, [0.0, 1], eggData.colors)
            pPen := Gdip_CreatePenFromBrush(pBrush, 1)
            Gdip_DrawOrientedString(GReport, t, "Segoe UI", fontSize, 1, textX, yPos + (i - 1) * lineHeight, textWidth, fontSize, 0, pBrush, pPen)
            Gdip_DeletePen(pPen), Gdip_DeleteBrush(pBrush)
        }
        else
            Gdip_TextToGraphics(GReport, t, "s32 Center Bold " (i = 1 ? "cffffda3d" : i = 4 ? "cff00d4ff" : "cffC0C0C0") " x" (region.x + 20) " y" (yPos + (i - 1) * lineHeight) " w" (region.w - 40), "Segoe UI")
    }

    logoY := yPos + (lines.Length * lineHeight), logoSize := 40, gap := 1
    pos := Gdip_TextToGraphics(GReport, "discord.gg/natromacro", "s32 Bold c00ffffff x0 y0", "Segoe UI"), linkWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
    pos := Gdip_TextToGraphics(GReport, "Natro v" NatroVersionID, "s32 Bold c00ffffff x0 y0", "Segoe UI"), verWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
    totalWidth := linkWidth + gap + logoSize + gap + verWidth, startX := region.x + (region.w - totalWidth) / 2
    Gdip_TextToGraphics(GReport, "discord.gg/natromacro", "s32 Left Bold Underline cff3366cc x" startX " y" (logoY + (logoSize-32)/2), "Segoe UI")
    Gdip_DrawImage(GReport, Graphing["pBMNatroLogo"], startX + linkWidth + gap, logoY + 5, logoSize, logoSize)
    Gdip_TextToGraphics(GReport, "Natro v" NatroVersionID, "s32 Left Bold cffb47bd1 x" (startX + linkWidth + gap + logoSize + gap) " y" (logoY + (logoSize-32)/2), "Segoe UI")

    region := const_regions["Items Gained"], cardWidth := 200, cardHeight := 220, cardPadding := 30, cardsPerRow := Floor((region.w - cardPadding * 2) / (cardWidth + cardPadding)), cardStartX := region.x + cardPadding, cardStartY := region.y + 80, col := 0, row := 0

    groupedItems := Map("Currency", [], "Material", [], "Consumable", [], "God", [])
    for itemName, quantity in CollectedItems
        category := item_map[itemName].ItemType, groupedItems[category].Push({name: itemName, qty: quantity})

    for category, items in groupedItems
        QuickSort(items, "qty")

    sortedItems := []
    for category in ["Currency", "Material", "Consumable", "God"]
        for item in groupedItems[category]
            sortedItems.Push(item)

    for item in sortedItems
    {
        cardX := cardStartX + col * (cardWidth + cardPadding), cardY := cardStartY + row * (cardHeight + cardPadding)
        pPen := Gdip_CreatePen(0xff282628, 3), Gdip_DrawRoundedRectangle(GReport, pPen, cardX, cardY, cardWidth, cardHeight, 15), Gdip_DeletePen(pPen)
        pBrush := Gdip_BrushCreateSolid(0xff323232), Gdip_FillRoundedRectangle(GReport, pBrush, cardX, cardY, cardWidth, cardHeight, 15), Gdip_DeleteBrush(pBrush)
        imageSize := 100, imageX := cardX + (cardWidth - imageSize) / 2, imageY := cardY + 50
        Gdip_DrawImage(GReport, item_map[item.name].pBMToGraph, imageX, imageY, imageSize, imageSize)
        
        nameSize := 24, nameMaxWidth := cardWidth - 20
        Loop {
            pos := Gdip_TextToGraphics(GReport, item.name, "s" nameSize " Bold c00ffffff x0 y0", "Segoe UI")
            textWidth := SubStr(pos, InStr(pos, "|", , , 2)+1, InStr(pos, "|", , , 3)-InStr(pos, "|", , , 2)-1)
            if (textWidth <= nameMaxWidth || nameSize <= 12)
                break
            nameSize -= 2
        }
        Gdip_TextToGraphics(GReport, item.name, "s" nameSize " Bold cffC0C0C0 x" cardX " y" (cardY + 10) " w" cardWidth " Center", "Segoe UI")
        Gdip_TextToGraphics(GReport, "+" FormatNumber(item.qty), "s32 Bold cff36cb36 x" cardX " y" (cardY + 150) " w" cardWidth " Center", "Segoe UI")
        col++, (col >= cardsPerRow) ? (col := 0, row++) : 0
    }

    webhook := IniRead("settings\nm_config.ini", "Status", "webhook")
    bottoken := IniRead("settings\nm_config.ini", "Status", "bottoken")
    discordMode := IniRead("settings\nm_config.ini", "Status", "discordMode")
    ReportChannelID := IniRead("settings\nm_config.ini", "Status", "ReportChannelID")
    if (StrLen(ReportChannelID) < 17)
        ReportChannelID := IniRead("settings\nm_config.ini", "Status", "MainChannelID")

    try
    {
        chars := "0|1|2|3|4|5|6|7|8|9|a|b|c|d|e|f|g|h|i|j|k|l|m|n|o|p|q|r|s|t|u|v|w|x|y|z"
        chars := Sort(chars, "D| Random")
        boundary := SubStr(StrReplace(chars, "|"), 1, 12)
        hData := DllCall("GlobalAlloc", "UInt", 0x2, "UPtr", 0, "Ptr")
        DllCall("ole32\CreateStreamOnHGlobal", "Ptr", hData, "Int", 0, "PtrP", &pStream:=0, "UInt")

        str :=
        (
        '
        ------------------------------' boundary '
        Content-Disposition: form-data; name="payload_json"
        Content-Type: application/json

        {
            "embeds": [{
                "title": "**[' SubStr(reportHourKey, 9, 2) ':00:00] Item Report**",
                "color": "14052794",
                "image": {"url": "attachment://file.png"}
            }]
        }
        ------------------------------' boundary '
        Content-Disposition: form-data; name="files[0]"; filename="file.png"
        Content-Type: image/png

        '
        )

        utf8 := Buffer(length := StrPut(str, "UTF-8") - 1), StrPut(str, utf8, length, "UTF-8")
        DllCall("shlwapi\IStream_Write", "Ptr", pStream, "Ptr", utf8.Ptr, "UInt", length, "UInt")

        pFileStream := Gdip_SaveBitmapToStream(pBMReport)
        DllCall("shlwapi\IStream_Size", "Ptr", pFileStream, "UInt64P", &size:=0, "UInt")
        DllCall("shlwapi\IStream_Reset", "Ptr", pFileStream, "UInt")
        DllCall("shlwapi\IStream_Copy", "Ptr", pFileStream, "Ptr", pStream, "UInt", size, "UInt")
        ObjRelease(pFileStream)

        str :=
        (
        '

        ------------------------------' boundary '--
        '
        )

        utf8 := Buffer(length := StrPut(str, "UTF-8") - 1), StrPut(str, utf8, length, "UTF-8")
        DllCall("shlwapi\IStream_Write", "Ptr", pStream, "Ptr", utf8.Ptr, "UInt", length, "UInt")
        ObjRelease(pStream)

        pData := DllCall("GlobalLock", "Ptr", hData, "Ptr")
        size := DllCall("GlobalSize", "Ptr", pData, "UPtr")

        retData := ComObjArray(0x11, size)
        pvData := NumGet(ComObjValue(retData), 8 + A_PtrSize, "Ptr")
        DllCall("RtlMoveMemory", "Ptr", pvData, "Ptr", pData, "Ptr", size)

        DllCall("GlobalUnlock", "Ptr", hData)
        DllCall("GlobalFree", "Ptr", hData, "Ptr")
        contentType := "multipart/form-data; boundary=----------------------------" boundary

        wr := ComObject("WinHttp.WinHttpRequest.5.1")
        wr.Option[9] := 2720
        wr.Open("POST", (discordMode = 0) ? webhook : ("https://discord.com/api/v10/channels/" ReportChannelID "/messages"), 0)
        if (discordMode = 1)
            wr.SetRequestHeader("User-Agent", "DiscordBot (AHK, " A_AhkVersion ")"), wr.SetRequestHeader("Authorization", "Bot " bottoken)
        wr.SetRequestHeader("Content-Type", contentType)
        wr.SetTimeouts(0, 60000, 120000, 30000)
        wr.Send(retData)
    }

    Gdip_DeleteGraphics(GReport), Gdip_DisposeImage(pBMReport)
}

DetectItems()
{
    global CollectedItems, item_map, LastDetectionTime, LastDetectedValue, QueryTotal, ItemTimeline, StartTime
    static QuickDetectionWindow := 6000

    pBMFullHaystack := CreateHaystack()
    pBMHaystack := IsolateHaystack(pBMFullHaystack)
    if (pBMHaystack != pBMFullHaystack)
        Gdip_DisposeImage(pBMFullHaystack)
    QueryTotal++

    matchedItem := ""
    for itemName, itemData in item_map
    {
        itemBitmap := itemData.pBMHaystack
        if (itemBitmap && Gdip_ImageSearch(pBMHaystack, itemBitmap))
        {
            matchedItem := itemName
            break
        }
    }

    if !matchedItem
    {
        Gdip_DisposeImage(pBMHaystack)
        return
    }

    pBMDigits := IsolateDigits(pBMHaystack, itemBitmap)
    Gdip_DisposeImage(pBMHaystack)
    if !pBMDigits
        return

    detectedValue := DetectDigits(pBMDigits)
    Gdip_DisposeImage(pBMDigits)

    currentTime := A_TickCount
    if (LastDetectionTime.Has(matchedItem) && currentTime - LastDetectionTime[matchedItem] < QuickDetectionWindow)
        amount := Max(0, detectedValue - LastDetectedValue[matchedItem])
    else
        amount := detectedValue

    if (amount > 0)
    {
        CollectedItems[matchedItem] := (CollectedItems.Has(matchedItem) ? CollectedItems[matchedItem] : 0) + amount
        minuteSlot := DateDiff(A_Now, StartTime, "Seconds") // 60
        ItemTimeline[minuteSlot] := (ItemTimeline.Has(minuteSlot) ? ItemTimeline[minuteSlot] : 0) + amount
    }

    LastDetectionTime[matchedItem] := currentTime
    LastDetectedValue[matchedItem] := detectedValue
}

CreateHaystack()
{
    global windowX, windowWidth, windowY, windowHeight
    GetRobloxClientPos()
    
    chdc := CreateCompatibleDC(), hbm := CreateDIBSection(349, 49, chdc), obm := SelectObject(chdc, hbm), hhdc := GetDC()
    BitBlt(chdc, 0, 0, 349, 49, hhdc, windowX + windowWidth - 349, windowY + windowHeight - 49), ReleaseDC(hhdc)
    pBitmap := Gdip_CreateBitmapFromHBITMAP(hbm), SelectObject(chdc, obm)
    DeleteObject(hbm), DeleteDC(hhdc), DeleteDC(chdc)
    
    return pBitmap
}

IsolateHaystack(pBMHaystack)
{
    global Stream

    if (!Gdip_ImageSearch(pBMHaystack, Stream["ItemBanner"]))
        return pBMHaystack

    ; use two differnt search direcitons to crop the haystack and get just the banner by getting top leftmost and bottomrightmost as a clone
    Gdip_ImageSearch(pBMHaystack, Stream["ItemBanner"], &Output, , , , , , , 2), Gdip_ImageSearch(pBMHaystack, Stream["ItemBanner"], &Output2, , , , , , , 4), CoordDelim := StrSplit(Output, ','), CoordDelim2 := StrSplit(Output2, ',')

    return Gdip_CloneBitmapArea(pBMHaystack, CoordDelim[1], CoordDelim2[2], CoordDelim2[1] - CoordDelim[1], CoordDelim[2] - CoordDelim2[2])
}

IsolateDigits(pBMHaystack, pBitmapMatch)
{
    global Enumeration
    
    plusPos := ""
    itemPos := ""
    
    if (!Gdip_ImageSearch(pBMHaystack, Enumeration["+"], &plusPos, , , , , , , 6) || !plusPos)
        return 0
    
    if (!Gdip_ImageSearch(pBMHaystack, pBitmapMatch, &itemPos) || !itemPos)
        return 0
    
    plusCoords := StrSplit(plusPos, ",")
    itemCoords := StrSplit(itemPos, ",")
    
    if (plusCoords.Length < 2 || itemCoords.Length < 2)
        return 0
    
    Gdip_GetImageDimensions(Enumeration["+"], &plusW, &plusH)
    Gdip_GetImageDimensions(pBMHaystack, &w, &h)
    
    digitX := Integer(plusCoords[1]) + plusW
    digitWidth := Integer(itemCoords[1]) - digitX
    
    if (digitWidth <= 0 || digitX < 0 || digitX >= w)
        return 0
    
    return Gdip_CloneBitmapArea(pBMHaystack, digitX, 0, digitWidth, h)
}

DetectDigits(pBMHaystackIsolated)
{
    global Enumeration
    
    Gdip_GetImageDimensions(pBMHaystackIsolated, &w, &h)
    
    (digits := Map()).Default := ""
    
    loop 10
    {
        n := 10 - A_Index
        if ((n = 1) || (n = 3))
            continue
        
        Gdip_ImageSearch(pBMHaystackIsolated, Enumeration["Digits"][n], &list := "", 0, 0, w, h, 1, , 6, 5, , "`n")
        Loop Parse list, "`n"
            if (A_Index & 1)
                digits[Integer(A_LoopField)] := n
    }

    for n in [1, 3]
    {
        Gdip_ImageSearch(pBMHaystackIsolated, Enumeration["Digits"][n], &list := "", 0, 0, w, h, 1, , 6, 5, , "`n")
        loop Parse list, "`n"
        {
            if (A_Index & 1)
            {
                x := Integer(A_LoopField)
                if (((n = 1) && (digits[x - 5] = 4)) || ((n = 3) && (digits[x - 1] = 8)))
                    continue
                digits[x] := n
            }
        }
    }

    num := ""
    for x, y in digits
        num .= y
    
    return num ? Integer(num) : 0
}

EasterEgg()
{
    ; This is my small commemoration thingy 
    ; I've had fun with the escapism in natro
    ; i love you all ❤️
    ; EasterEgg system using rarities 
    ; Natro and BSS' best references.
    ; I wonder if anyone'll ever see astral. 

    static rarities := Map(
        "Common",    {weight: 100, colors: [0xffffffff, 0xffA0A0A8]},
        "Uncommon",  {weight: 50,  colors: [0xff5CDB5C, 0xff3B873B]},
        "Rare",      {weight: 25,  colors: [0xff4A9EFF, 0xff2B5F99]},
        "Epic",      {weight: 10,  colors: [0xffB24BFF, 0xff6B2D99]},
        "Legendary", {weight: 8,   colors: [0xffFFD700, 0xffFF8C00]},
        "Mythic",    {weight: 3,   colors: [0xffFF1493, 0xff8B008B]},
        "Astral",    {weight: 1,   colors: [0xff91E8FF, 0xffF4A9FF]}
    )
    ; UTF-8 messages are XORed with DecodeEasterEgg's key, then Base64-encoded.
    static easterEggs := [
        ["mzh6pA20fIE=", "Mythic"],
        ["mhRE4H6TfNkO0Cx49BuVAqYeTKU=", "Common"],
        ["nhlTpD+dM/5Nzyhn+FWCULoeCug3hGfbCJ0=", "Common"],
        ["hxBe9jHQYNhNwDtj+l7FSr4US/Ynyg==", "Uncommon"],
        ["vAZf9ivQZNYegiFp414=", "Rare"],
        ["nhhG6H6dfNkI2xZh/k6LBKgYRKQbplblTcUseLFagR2gHxU=", "Epic"],
        ["hB5c4X6ZfZceyyVp/1iAXudfCsswnGqXHtIsbfobkhisHwrtKtB6xE3WIGH0G5Ef6QJL/X6Te9IOySRt5V7L", "Epic"],
        ["/kYdqGnHJJY=", "Epic"],
        ["nRlP9jvQesRNw2k8vwvVQPlBGrRuwTaXDsooYvJexQmmBA3oMtBg0giCPWT4SMUdrAJZ5TmV", "Astral"],
        ["rRhZ5zGCd5kKxWZi8E+XH6QQSfYx0D6JTZN7OakC10D5Qhi2b8glg1mXcTw=", "Legendary"],
        ["iyNjyhnQUfYu6WlP2Xq2Neg=", "Legendary"],
        ["vR5a7D+cM84C12lNw37FHaYVT/Y/hHrYAw==", "Legendary"],
        ["gFFN5SiVM8MFx2lj5lWAAukQCuw/nnfEBcMiab8=", "Legendary"],
        ["oDV+8TuKQpdFjWA2sVWKUKgBWuE/nDOaTfIsfvxaixWnBQ==", "Mythic"],
        ["hB5OpD+SZsQInWlb+VTFEbsUCv0xhTPQAswnbbFPgBylTgrQNpUz2gLGOjM=", "Mythic"],
        ["hR5Z8H6dapdck3Es9VqcUL4eWOAylTPEGdAsbfobrFChHlrhfpF/203NLyzoVJBQpR5Z4X6ZZ5cZzSY=", "Mythic"],
        ["gFZHpC2VcMUI1iV1sVyECekTX/B+nnzVAsYwLOZSiRzpAk/hfoR73h4=", "Legendary"],
        ["sB5f9n6WYdIIgj1++FqJUKYXCuo/hGHYTc8ob+NUxRioAgrhJoB6xQjGZyK/", "Common"],
        ["pBREpCyFetlNxz9p40KRGKAfTaRxmg==", "Uncommon"],
        ["kB5fpCmVYdJNwChi/16BUK8DRel+vnLDH81pQfBYlx/nUXjhP4N82VeCKWzxWw==", "Rare"],
        ["jhhc4X6ddpcY0Glp/FqMHA==", "Uncommon"],
        ["gFZG6H6fZdIf1iF+/kzFB6EeT/I7gjOUXIIgf7FakVC7GE3sKtB92BqM", "Rare"],
        ["6x5E4X6Ee94DxWl78EjFBacFWPE73DPdGNE9LP5VgFI=", "Epic"],
        ["miEK9juRf9sUgj5t4huEUJ4YUOUslD+XBdchMw==", "Legendary"],
        ["uxBC7H7BI8NNw2lo8ELFHaAJT+B+mHrBCA==", "Legendary"],
        ["qB9T6zCVM9IB0Sws/VSTFekBX+kum3rZTdIgaQ==", "Legendary"],
        ["vhlL8H6ZdZcEzDp49FqBUKYXCuU6nXrZQMEhbeUbjATpBkv3fpZh0gzJMCHyU4QE", "Mythic"],
        ["uQNF5i3QdNIZgjlp5VqJUL4QROB+hHvSA4I9bvk=", "Epic"],
        ["hDQKwhK1S/4j5WlByBuxP5lRG6QJtVb8IftpQNMbtiCGJQ==", "Epic"],
        ["hjxtpBCxR+UighpE2GmxUIgjeM0ItVc=", "Mythic"],
        ["jjR+1hezW4ZfkX05", "Mythic"],
        ["pAgK6T+TYdhN1Shg+kjFErwFCuAxlWDZStZpePBXjg==", "Rare"],
        ["gAIKyj+EYdhN7yhv41TFQfpaFQ==", "Rare"],
        ["pxBe8SyVM9oMwTtjvxXL", "Legendary"],
        ["oxxL6w==", "Legendary"],
        ["gRhe8DeedJcfzSpnsVmKBL0eR6Q3g32QGYIoLOZegBusH06kLJVnxQjDPS0=", "Legendary"],
        ["oR5dpD2RfZcMgiRt8kmKUK4UXqQugnbQA8MneA==", "Rare"],
        ["iDlhpDeDM8QCgjl++FaMBKAHT6QtgDPfDMZpeP4biBGiFArwNpUz2wTAO23jUoAD", "Epic"],
        ["qwNF4DeVM8QY0D9l516BUKUYQeF+yDPfAtc7fw==", "Legendary"], ;myu after i was unbanned from no appeal and then got no appealed
        ["kB4K8zaRZ5Aegj1k9BuHH71RWvY7lnrPTcA=", "Mythic"], ;my first message ever to natro macro
        ["kB5fpDOVZ5cAx2lt5RuEUL8UWP1+h3beH8ZpePhWgFCgHwrpJ9B/3gvHZw==", "Astral"] ;sums up who i was and why i was a demon. 16 bans. what a record.
    ]

    static totalWeight := 0
    if !totalWeight
        for egg in easterEggs
            totalWeight += rarities[egg[2]].weight

    roll := Random(1, totalWeight)
    cumulativeWeight := 0
    for egg in easterEggs
    {
        rarity := rarities[egg[2]]
        cumulativeWeight += rarity.weight
        if (roll <= cumulativeWeight)
            return {text: DecodeEasterEgg(egg[1]), colors: rarity.colors}
    }
}

FilterDetections()
{
    global CollectedItems, ItemTimeline
    if (CollectedItems.Count > 0)
    {
        v := [], t := 0
        for i, q in CollectedItems
            (i != "Honey") ? (v.Push(q), t += q) : 0
        if (v.Length > 0)
        {
            QuickSort(v), m := v[Max(1, v.Length // 2)], a := t / v.Length, th := Max(m * 15, a * 8, 150), d := []
            for i, q in CollectedItems
                (i != "Honey" && q > th) ? d.Push(i) : 0
            for i in d
                CollectedItems.Delete(i)
        }
    }
    if (ItemTimeline.Count > 0)
    {
        v := [], t := 0
        for i, c in ItemTimeline
            v.Push(c), t += c
        if (v.Length > 0)
        {
            QuickSort(v), m := v[Max(1, v.Length // 2)], a := t / v.Length, th := Max(m * 10, a * 5, 100), d := []
            for i, c in ItemTimeline
                (c > th) ? d.Push(i) : 0
            for i in d
                ItemTimeline.Delete(i)
        }
    }
}

DecodeEasterEgg(encoded)
{
    static key := [0xC9, 0x71, 0x2A, 0x84, 0x5E, 0xF0, 0x13, 0xB7, 0x6D, 0xA2, 0x49, 0x0C, 0x91, 0x3B, 0xE5, 0x70]
    if !DllCall("Crypt32\CryptStringToBinaryW", "WStr", encoded, "UInt", 0, "UInt", 1, "Ptr", 0, "UIntP", &byteCount := 0, "Ptr", 0, "Ptr", 0)
        throw Error("Invalid Easter egg data")
    bytes := Buffer(byteCount + 1, 0)
    if !DllCall("Crypt32\CryptStringToBinaryW", "WStr", encoded, "UInt", 0, "UInt", 1, "Ptr", bytes.Ptr, "UIntP", &byteCount, "Ptr", 0, "Ptr", 0)
        throw Error("Invalid Easter egg data")
    loop byteCount
        NumPut("UChar", NumGet(bytes, A_Index - 1, "UChar") ^ key[Mod(A_Index - 1, key.Length) + 1], bytes, A_Index - 1)
    return StrGet(bytes, "UTF-8")
}

; ▰▰▰▰▰
; MAIN LOOP
; ▰▰▰▰▰
; startup finished, set start time
SessionStartTime := StartTime := A_Now

lastReportHour := SubStr(A_Now, 1, 10)

; indefinite loop of detection and reporting
loop
{
	currentHour := SubStr(A_Now, 1, 10)
	if (currentHour != lastReportHour)
	{
		lastReportHour := currentHour
		SendItemReport(currentHour)
		CollectedItems.Clear()
		ItemTimeline.Clear()
		QueryTotal := 0
		StartTime := A_Now
	}
	DetectItems()
}

