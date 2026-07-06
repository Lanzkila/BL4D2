@echo off
setlocal enabledelayedexpansion

echo ===========================================
echo   KIRIN SMART FILTER v2.2 (FIXED CYCLIC)
echo ===========================================

:: 1. TENTUKAN NAMA (Cari gambar dulu)
set "RawName="

for %%g in (*.jpg *.png) do (
    if not defined RawName (
        set "RawName=%%~ng"
        echo [DETECT] Nama diambil dari Gambar: !RawName!
    )
)

if not defined RawName (
    for %%v in (*.vpk) do (
        if not defined RawName (
            set "RawName=%%~nv"
            echo [DETECT] Nama diambil dari VPK: !RawName!
        )
    )
)

if not defined RawName (
    set "FinalName=Kirin_Custom_Mod"
) else (
    set "FinalName=!RawName!"
    set "list=(FRANCIS) (BILL) (ZOEY) (LOUIS) (NICK) (ROCHELLE) (COACH) (ELLIS)"
    for %%a in (!list!) do (
        set "FinalName=!FinalName: %%a=!"
        set "FinalName=!FinalName:%%a=!"
    )
    for /l %%a in (1,1,10) do (
        if "!FinalName:~-1!"==" " set "FinalName=!FinalName:~0,-1!"
    )
)

echo [CLEAN] Nama Mod Akhir: !FinalName!

:: 2. CARI VPK.EXE
set "vpk_path="
if exist "D:\Steam\steamapps\common\left 4 dead 2\bin\vpk.exe" (
    set "vpk_path="D:\Steam\steamapps\common\left 4 dead 2\bin\vpk.exe""
) else if exist "D:\SteamLibrary\steamapps\common\left 4 dead 2\bin\vpk.exe" (
    set "vpk_path="D:\SteamLibrary\steamapps\common\left 4 dead 2\bin\vpk.exe""
) else (
    for /f "delims=" %%a in ('dir /s /b "D:\vpk.exe" 2^>nul') do (
        echo %%a | findstr /i "left 4 dead 2\bin" >nul
        if !errorlevel! == 0 (set "vpk_path="%%a"" & goto :found)
    )
)

:found
if not defined vpk_path (echo [ERROR] vpk.exe tidak ketemu! & pause & exit)

:: 3. PROSES MERGE (Guna Build Folder untuk elak Cyclic Copy)
set "build_dir=Kirin_Build_Temp"
if exist "!build_dir!" rd /s /q "!build_dir!"
mkdir "!build_dir!"

for %%f in (*.vpk) do (
    echo [MERGE] Sedang memproses: %%f
    %vpk_path% "%%f" >nul
    set "tempF=%%~nf"
    
    :: Logic: Pindah isi folder hasil extract ke folder Build
    if exist "!tempF!" (
        :: Jika nama folder extract sama dengan folder build, xcopy takkan pening
        xcopy /e /y /q "!tempF!\*" "!build_dir!\" >nul
        rd /s /q "!tempF!"
    )
)

:: 4. PROSES PACK & CLEANUP
if exist "!build_dir!" (
    :: Kalau folder destinasi asal wujud, buang dulu supaya tak bertindih
    if exist "!FinalName!" rd /s /q "!FinalName!"
    
    :: Tukar nama folder build ke nama final
    ren "!build_dir!" "!FinalName!"
    
    echo [PACK] Membuat VPK: !FinalName!.vpk
    %vpk_path% "!FinalName!"
    
    echo.
    echo ===========================================
    echo   BERHASIL! Nama VPK sekarang: !FinalName!.vpk
    echo ===========================================
)

pause
