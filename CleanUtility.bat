@echo off
:: Asset Discovery Toolkit - Clean Output Utility
:: Safely clears output folders and logs for a fresh start

setlocal EnableDelayedExpansion

cd /d "%~dp0"

cls
echo.
echo ================================================================================
echo                  ASSET DISCOVERY TOOLKIT - CLEAN UTILITY
echo ================================================================================
echo.
echo This utility will help you clear collected data for a fresh start.
echo.
echo ================================================================================
echo.

:MENU
echo  CLEAN OPTIONS
echo  -------------
echo  [1]  Clear Output Folders Only (JSON, CSV, XML, HTML Reports)
echo  [2]  Clear Logs Only
echo  [3]  Clear Everything (Outputs + Logs)
echo  [4]  Show Disk Space Used
echo  [5]  Backup Before Clean
echo.
echo  [Q]  Cancel / Quit
echo.
echo ================================================================================
set /p choice="Select option: "

if /i "%choice%"=="1" goto CLEAR_OUTPUT
if /i "%choice%"=="2" goto CLEAR_LOGS
if /i "%choice%"=="3" goto CLEAR_ALL
if /i "%choice%"=="4" goto SHOW_SPACE
if /i "%choice%"=="5" goto BACKUP
if /i "%choice%"=="Q" goto QUIT

echo Invalid selection. Please try again.
timeout /t 2 >nul
cls
echo.
echo ================================================================================
echo                  ASSET DISCOVERY TOOLKIT - CLEAN UTILITY
echo ================================================================================
echo.
goto MENU

:CLEAR_OUTPUT
cls
echo.
echo [CLEAR OUTPUT FOLDERS]
echo ================================================================================
echo.
echo This will DELETE all files in:
echo   - output\json\
echo   - output\csv\
echo   - output\xml\
echo   - output\reports\
echo.

if exist "%~dp0output" (
    echo Current files:
    echo.
    dir "%~dp0output\json\*.json" 2>nul | find "File(s)"
    dir "%~dp0output\csv\*.csv" 2>nul | find "File(s)"
    dir "%~dp0output\xml\*.xml" 2>nul | find "File(s)"
    dir "%~dp0output\reports\*.html" 2>nul | find "File(s)"
    echo.
) else (
    echo Output folder does not exist yet.
    echo.
    pause
    goto MENU
)

echo ================================================================================
set /p confirm="Are you sure you want to delete all output files? (Y/N): "
if /i not "%confirm%"=="Y" (
    echo.
    echo Cancelled. No files deleted.
    timeout /t 2 >nul
    goto MENU
)

echo.
echo Clearing output folders...
echo.

if exist "%~dp0output\json\*.json" (
    del /Q "%~dp0output\json\*.json" 2>nul
    echo [OK] Cleared JSON files
) else (
    echo [SKIP] No JSON files to clear
)

if exist "%~dp0output\csv\*.csv" (
    del /Q "%~dp0output\csv\*.csv" 2>nul
    echo [OK] Cleared CSV files
) else (
    echo [SKIP] No CSV files to clear
)

if exist "%~dp0output\xml\*.xml" (
    del /Q "%~dp0output\xml\*.xml" 2>nul
    echo [OK] Cleared XML files
) else (
    echo [SKIP] No XML files to clear
)

if exist "%~dp0output\reports\*.html" (
    del /Q "%~dp0output\reports\*.html" 2>nul
    echo [OK] Cleared HTML reports
) else (
    echo [SKIP] No HTML reports to clear
)

echo.
echo ================================================================================
echo [SUCCESS] Output folders cleared!
echo ================================================================================
echo.
pause
goto MENU

:CLEAR_LOGS
cls
echo.
echo [CLEAR LOG FILES]
echo ================================================================================
echo.
echo This will DELETE all log files in:
echo   - logs\
echo.

if exist "%~dp0logs\*.log" (
    echo Current log files:
    echo.
    dir "%~dp0logs\*.log" 2>nul | find "File(s)"
    echo.
) else (
    echo No log files found.
    echo.
    pause
    goto MENU
)

echo ================================================================================
set /p confirm="Are you sure you want to delete all log files? (Y/N): "
if /i not "%confirm%"=="Y" (
    echo.
    echo Cancelled. No files deleted.
    timeout /t 2 >nul
    goto MENU
)

echo.
echo Clearing log files...
echo.

del /Q "%~dp0logs\*.log" 2>nul
echo [OK] All log files cleared

echo.
echo ================================================================================
echo [SUCCESS] Log files cleared!
echo ================================================================================
echo.
pause
goto MENU

:CLEAR_ALL
cls
echo.
echo [CLEAR EVERYTHING]
echo ================================================================================
echo.
echo WARNING: This will DELETE ALL data:
echo   - All output files (JSON, CSV, XML, HTML)
echo   - All log files
echo.

if exist "%~dp0output" (
    echo Output files to delete:
    dir "%~dp0output\json\*.json" 2>nul | find "File(s)"
    dir "%~dp0output\csv\*.csv" 2>nul | find "File(s)"
    dir "%~dp0output\xml\*.xml" 2>nul | find "File(s)"
    dir "%~dp0output\reports\*.html" 2>nul | find "File(s)"
)

if exist "%~dp0logs\*.log" (
    echo.
    echo Log files to delete:
    dir "%~dp0logs\*.log" 2>nul | find "File(s)"
)

echo.
echo ================================================================================
set /p confirm="Are you ABSOLUTELY sure? This cannot be undone! (Y/N): "
if /i not "%confirm%"=="Y" (
    echo.
    echo Cancelled. No files deleted.
    timeout /t 2 >nul
    goto MENU
)

echo.
echo Clearing all data...
echo.

:: Clear outputs
if exist "%~dp0output\json\*.json" del /Q "%~dp0output\json\*.json" 2>nul
if exist "%~dp0output\csv\*.csv" del /Q "%~dp0output\csv\*.csv" 2>nul
if exist "%~dp0output\xml\*.xml" del /Q "%~dp0output\xml\*.xml" 2>nul
if exist "%~dp0output\reports\*.html" del /Q "%~dp0output\reports\*.html" 2>nul
echo [OK] Output files cleared

:: Clear logs
if exist "%~dp0logs\*.log" del /Q "%~dp0logs\*.log" 2>nul
echo [OK] Log files cleared

:: Clear remote outputs if they exist
if exist "%~dp0output\remote" (
    rmdir /S /Q "%~dp0output\remote" 2>nul
    echo [OK] Remote collection data cleared
)

echo.
echo ================================================================================
echo [SUCCESS] All data cleared! Fresh start ready.
echo ================================================================================
echo.
pause
goto MENU

:SHOW_SPACE
cls
echo.
echo [DISK SPACE USAGE]
echo ================================================================================
echo.

if exist "%~dp0output" (
    echo Output Folder Usage:
    echo -------------------
    
    for /f "tokens=3" %%a in ('dir "%~dp0output\json" /s /-c 2^>nul ^| find "bytes"') do set json_size=%%a
    for /f "tokens=3" %%a in ('dir "%~dp0output\csv" /s /-c 2^>nul ^| find "bytes"') do set csv_size=%%a
    for /f "tokens=3" %%a in ('dir "%~dp0output\xml" /s /-c 2^>nul ^| find "bytes"') do set xml_size=%%a
    for /f "tokens=3" %%a in ('dir "%~dp0output\reports" /s /-c 2^>nul ^| find "bytes"') do set html_size=%%a
    
    echo JSON files:     !json_size! bytes
    echo CSV files:      !csv_size! bytes
    echo XML files:      !xml_size! bytes
    echo HTML reports:   !html_size! bytes
    echo.
    
    echo File Counts:
    echo ------------
    dir "%~dp0output\json\*.json" 2>nul | find "File(s)"
    dir "%~dp0output\csv\*.csv" 2>nul | find "File(s)"
    dir "%~dp0output\xml\*.xml" 2>nul | find "File(s)"
    dir "%~dp0output\reports\*.html" 2>nul | find "File(s)"
) else (
    echo Output folder does not exist yet.
)

echo.

if exist "%~dp0logs" (
    echo Log Files Usage:
    echo ---------------
    dir "%~dp0logs\*.log" 2>nul | find "File(s)"
) else (
    echo No log files yet.
)

echo.
echo ================================================================================
pause
goto MENU

:BACKUP
cls
echo.
echo [BACKUP BEFORE CLEAN]
echo ================================================================================
echo.
echo This will create a backup of all output and log files.
echo.

set backup_name=Backup_%COMPUTERNAME%_%date:~-4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set backup_name=%backup_name: =0%
set backup_path=%~dp0backups\%backup_name%

echo Backup will be created at:
echo   %backup_path%
echo.

set /p confirm="Create backup? (Y/N): "
if /i not "%confirm%"=="Y" (
    echo Cancelled.
    timeout /t 2 >nul
    goto MENU
)

echo.
echo Creating backup...
echo.

if not exist "%~dp0backups" mkdir "%~dp0backups"
mkdir "%backup_path%"

:: Copy outputs
if exist "%~dp0output" (
    xcopy "%~dp0output" "%backup_path%\output" /E /I /Q /Y >nul 2>&1
    echo [OK] Output files backed up
)

:: Copy logs
if exist "%~dp0logs" (
    xcopy "%~dp0logs" "%backup_path%\logs" /E /I /Q /Y >nul 2>&1
    echo [OK] Log files backed up
)

echo.
echo ================================================================================
echo [SUCCESS] Backup created: %backup_name%
echo ================================================================================
echo.
echo Location: %backup_path%
echo.
set /p clean_now="Clean output folders now? (Y/N): "

if /i "%clean_now%"=="Y" goto CLEAR_ALL

pause
goto MENU

:QUIT
cls
echo.
echo ================================================================================
echo                        CLEAN UTILITY - EXITING
echo ================================================================================
echo.
echo No changes were made.
echo.
timeout /t 2
exit /b 0
