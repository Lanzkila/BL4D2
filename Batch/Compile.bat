@echo off
title L4D2 Builder

:: 1. SET LALUAN (PATH)
set "SPCOMP=D:\Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\sourcemod\scripting\spcomp.exe"
set "VPK=D:\Steam\steamapps\common\Left 4 Dead 2\bin\vpk.exe"

set "OUT_SMX=D:\Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\sourcemod\scripting\compiled"
set "OUT_VPK=D:\Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons"

:: Auto buat folder 'compiled' kalau belum ada
if not exist "%OUT_SMX%" mkdir "%OUT_SMX%"

if "%~1"=="" (
    echo [ALERT] Sila Drag ^& Drop fail .sp ATAU Folder ke sini!
    pause
    exit /b
)

:: 2. JIKA ITEM IALAH FOLDER -> BINA VPK
if exist "%~1\" (
    echo [VPK] Process Folder: %~nx1 ...
    
    :: Jalankan vpk.exe pada folder tersebut
    "%VPK%" "%~1"
    
    :: Pindahkan fail .vpk yang terhasil ke folder addons
    if exist "%~dp1%~n1.vpk" (
        move /y "%~dp1%~n1.vpk" "%OUT_VPK%\" >nul
        echo [BERJAYA] %~n1.vpk dah dihantar ke folder 'addons'!
    ) else (
        echo [GAGAL] VPK tak berjaya dibina.
    )
    goto DONE
)

:: 3. JIKA ITEM IALAH FAIL .SP -> COMPILE SMX
if /i "%~x1"==".sp" (
    echo [SPCOMP] Process File: %~nx1 ...
    
    :: Jalankan spcomp.exe dan simpan terus ke folder compiled
    "%SPCOMP%" "%~1" -o"%OUT_SMX%\%~n1.smx"
    
    if %errorlevel% equ 0 (
        echo [BERJAYA] %~n1.smx dah dihantar ke folder 'compiled'!
    ) else (
        echo [GAGAL] Ada error pada koding script.
    )
    goto DONE
)

echo [ERROR] Benda yang kau drag bukan fail .sp dan bukan Folder!

:DONE
echo.
pause
