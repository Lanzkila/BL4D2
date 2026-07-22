@echo off
setlocal enabledelayedexpansion
title L4D2 Master Tool (Smart Filter + Unpack + Drag & Drop Builder)
color 0a

:: =========================================================
:: 1. SET PATH RASMI & FOLDER DESTINASI
:: =========================================================
set "SPCOMP_PATH=D:\Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\sourcemod\scripting\spcomp.exe"
set "VPK_PATH=D:\Steam\steamapps\common\Left 4 Dead 2\bin\vpk.exe"

set "COMPILED_DIR=D:\Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\sourcemod\scripting\compiled"
set "ADDONS_DIR=D:\Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons"

:: Auto-create folder 'compiled' jika belum wujud
if not exist "%COMPILED_DIR%" mkdir "%COMPILED_DIR%"

:: =========================================================
:: 2. INTEGRASI DRAG & DROP SYSTEM (MULTIPLE FILES SUPPORT)
:: =========================================================

if "%~1" neq "" (
    :: A. JIKA DRAG FOLDER (Satu Folder Sahaja) -> Pack ke VPK & Pindah ke addons
    if exist "%~1\" (
        echo ====================================
        echo     PACKING FOLDER TO VPK
        echo ====================================
        echo Folder: %~nx1
        echo Output: %ADDONS_DIR%
        echo ------------------------------------

        "%VPK_PATH%" "%~1"

        if exist "%~dp1%~n1.vpk" (
            move /y "%~dp1%~n1.vpk" "%ADDONS_DIR%\" >nul
            echo [BERJAYA] %~n1.vpk dah dihantar ke folder 'addons'!
        ) else (
            echo [GAGAL] VPK tak berjaya dibina.
        )
        goto END
    )

    :: B. JIKA DRAG FAIL .VPK (MENYOKONG MULTIPLE FILES)
    if /i "%~x1"==".vpk" (
        echo ====================================
        echo     UNPACKING MULTIPLE VPK FILES
        echo ====================================
        echo.
        
        :: Loop semua fail VPK yang didrag serentak
        for %%F in (%*) do (
            if /i "%%~xF"==".vpk" (
                echo [PROSES] Extracting: %%~nxF...
                "%VPK_PATH%" "%%~fF"
                
                if exist "%%~dpF%%~nF\" (
                    echo  └─ [BERJAYA] Folder '%%~nF' diekstrak!
                ) else (
                    echo  └─ [GAGAL] Ekstrak %%~nxF tidak berjaya.
                )
                echo ------------------------------------
            )
        )
        goto END
    )

    :: C. JIKA DRAG FAIL .SP (MENYOKONG MULTIPLE FILES)
    if /i "%~x1"==".sp" (
        echo ====================================
        echo     COMPILING MULTIPLE SOURCEPAWN (.sp)
        echo ====================================
        echo Output: %COMPILED_DIR%
        echo ------------------------------------

        :: Loop semua fail SP yang didrag serentak
        for %%F in (%*) do (
            if /i "%%~xF"==".sp" (
                echo [PROSES] Compiling: %%~nxF...
                "%SPCOMP_PATH%" "%%~fF" -o"%COMPILED_DIR%\%%~nF.smx"

                if !errorlevel! equ 0 (
                    echo  └─ [BERJAYA] %%~nF.smx dihantar ke 'compiled'!
                ) else (
                    echo  └─ [GAGAL] Ada error pada koding %%~nxF.
                )
                echo ------------------------------------
            )
        )
        goto END
    )

    echo [ERROR] Item yang didrag bukan fail .sp, .vpk, atau Folder!
    goto END
)

:: =========================================================
:: 3. MODUS MERGE VPK (KIRIN SMART FILTER v2.2)
::    (Berjalan secara automatik jika tiada barang didrag)
:: =========================================================
echo ===========================================
echo     KIRIN SMART FILTER v2.2 (FIXED CYCLIC)
echo ===========================================

:: 3.1. TENTUKAN NAMA (Cari gambar dulu)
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

:: 3.2. CARI VPK.EXE
set "vpk_path="
if exist "%VPK_PATH%" (
    set "vpk_path="%VPK_PATH%""
) else if exist "D:\SteamLibrary\steamapps\common\left 4 dead 2\bin\vpk.exe" (
    set "vpk_path="D:\SteamLibrary\steamapps\common\left 4 dead 2\bin\vpk.exe""
) else (
    for /f "delims=" %%a in ('dir /s /b "D:\vpk.exe" 2^>nul') do (
        echo %%a | findstr /i "left 4 dead 2\bin" >nul
        if !errorlevel! == 0 (set "vpk_path="%%a"" & goto :found)
    )
)

:found
if not defined vpk_path (echo [ERROR] vpk.exe tidak ketemu! & pause & exit /b)

:: 3.3. PROSES MERGE (Guna Build Folder untuk elak Cyclic Copy)
set "build_dir=Kirin_Build_Temp"
if exist "!build_dir!" rd /s /q "!build_dir!"
mkdir "!build_dir!"

for %%f in (*.vpk) do (
    echo [MERGE] Sedang memproses: %%f
    %vpk_path% "%%f" >nul
    set "tempF=%%~nf"
    
    if exist "!tempF!" (
        xcopy /e /y /q "!tempF!\*" "!build_dir!\" >nul
        rd /s /q "!tempF!"
    )
)

:: 3.4. PROSES PACK & CLEANUP
if exist "!build_dir!" (
    if exist "!FinalName!" rd /s /q "!FinalName!"
    
    ren "!build_dir!" "!FinalName!"
    
    echo [PACK] Membuat VPK: !FinalName!.vpk
    %vpk_path% "!FinalName!"
    
    echo.
    echo ===========================================
    echo     BERHASIL! Nama VPK sekarang: !FinalName!.vpk
    echo ===========================================
)

:END
echo.
pause
