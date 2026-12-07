Gdip_FuzzyImageSearch(
    pBMHaystack,
    pBMNeedle,
    &FoundX,
    &FoundY,
    Similarity := 0.72,
    OuterX1 := 0,
    OuterY1 := 0,
    OuterX2 := 0,
    OuterY2 := 0,
    &Score := 0,
    DllPath := "",
    &ElapsedMs := 0
) {
    static DefaultDllPath := ""
    static LoadedDlls := Map()
    static PerformanceFrequency := 0
    static QueryCounterAddress := 0

    FoundX := -1
    FoundY := -1
    Score := 0.0
    ElapsedMs := 0.0

    if !DefaultDllPath {
        SplitPath(A_LineFile, , &WrapperDir)
        DefaultDllPath := WrapperDir "\GdipFuzzySearch.dll"
    }

    if DllPath = ""
        DllPath := DefaultDllPath

    if !FileExist(DllPath)
        throw Error("GdipFuzzySearch.dll was not found.", -1, DllPath)

    if !QueryCounterAddress {
        Kernel32Module := DllCall(
            "Kernel32\GetModuleHandleW",
            "Str", "kernel32.dll",
            "Ptr"
        )
        QueryCounterAddress := DllCall(
            "Kernel32\GetProcAddress",
            "Ptr", Kernel32Module,
            "AStr", "QueryPerformanceCounter",
            "Ptr"
        )
        if !QueryCounterAddress
            throw OSError(A_LastError, -1, "QueryPerformanceCounter")

        if !DllCall(
            "Kernel32\QueryPerformanceFrequency",
            "Int64*", &PerformanceFrequency,
            "Int"
        )
            throw OSError(A_LastError, -1, "QueryPerformanceFrequency")
    }

    if !LoadedDlls.Has(DllPath) {
        ModuleHandle := DllCall(
            "Kernel32\LoadLibraryW",
            "Str", DllPath,
            "Ptr"
        )
        if !ModuleHandle
            throw OSError(A_LastError, -1, DllPath)

        SearchAddress := DllCall(
            "Kernel32\GetProcAddress",
            "Ptr", ModuleHandle,
            "AStr", "Gdip_FuzzyImageSearch",
            "Ptr"
        )
        if !SearchAddress {
            SavedError := A_LastError
            DllCall("Kernel32\FreeLibrary", "Ptr", ModuleHandle)
            throw OSError(SavedError, -1, "Gdip_FuzzyImageSearch")
        }

        InitializeAddress := DllCall(
            "Kernel32\GetProcAddress",
            "Ptr", ModuleHandle,
            "AStr", "FuzzyImageSearchInitialize",
            "Ptr"
        )
        if (
            !InitializeAddress
            || !DllCall(InitializeAddress, "CDecl Int")
        ) {
            SavedError := A_LastError
            DllCall("Kernel32\FreeLibrary", "Ptr", ModuleHandle)
            throw OSError(SavedError, -1, "FuzzyImageSearchInitialize")
        }

        LoadedDlls[DllPath] := {
            Module: ModuleHandle,
            Search: SearchAddress
        }
    }

    LoadedDll := LoadedDlls[DllPath]
    DllCall(QueryCounterAddress, "Int64*", &StartCounter := 0, "Int")
    Result := DllCall(
        LoadedDll.Search,
        "Ptr", pBMHaystack,
        "Ptr", pBMNeedle,
        "Double", Similarity,
        "Int", OuterX1,
        "Int", OuterY1,
        "Int", OuterX2,
        "Int", OuterY2,
        "Int*", &FoundX,
        "Int*", &FoundY,
        "Double*", &Score,
        "CDecl Int"
    )
    DllCall(QueryCounterAddress, "Int64*", &EndCounter := 0, "Int")

    ElapsedMs :=
        (EndCounter - StartCounter) * 1000.0 / PerformanceFrequency
    return Result
}
