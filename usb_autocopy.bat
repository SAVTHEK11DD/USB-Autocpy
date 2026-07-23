@echo off
setlocal enabledelayedexpansion

:: ============================================
:: USB Auto-Copy Script
:: ============================================

:: --- CONFIG ---
set "DEST=C:\USB_Backup"
set "LOGFILE=%DEST%\copy_log.txt"

if not exist "%DEST%" mkdir "%DEST%"

for /f "usebackq" %%T in (`wmic os get LocalDateTime ^| findstr "^[0-9]"`) do set "LDT=%%T"
set "STAMP=%LDT:~0,8%_%LDT:~8,6%"

echo ----------------------------------------` >> "%LOGFILE%"
echo Run started: %STAMP% >> "%LOGFILE%"

for %%D in (D E F G H I J K L M N O P) do (
    if exist "%%D:\" (
        wmic logicaldisk where "DeviceID='%%D:'" get DriveType /value | findstr "DriveType=2" >nul
        if !errorlevel! == 0 (
            echo Found USB drive %%D: >> "%LOGFILE%"
            set "TARGET=%DEST%\%%D_%STAMP%"
            robocopy "%%D:\." "!TARGET!" /E /XJ /R:2 /W:5 /LOG+:"%LOGFILE%"
            echo Copied %%D: to !TARGET! >> "%LOGFILE%"
        )
    )
)

echo Run finished: %STAMP% >> "%LOGFILE%"
endlocal