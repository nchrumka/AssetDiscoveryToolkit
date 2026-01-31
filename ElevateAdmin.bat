@echo off
:: Admin Elevation Utility
:: Prompts for and grants admin privileges when needed

setlocal

:: Check if already running as admin
net session >nul 2>&1
if %errorlevel% == 0 (
    echo Already running with Administrator privileges.
    exit /b 0
)

:: Not admin - prompt for elevation
echo.
echo ================================================================================
echo                    ADMINISTRATOR PRIVILEGES REQUIRED
echo ================================================================================
echo.
echo This operation requires Administrator privileges.
echo.
echo You will be prompted to elevate privileges.
echo Click "Yes" on the User Account Control (UAC) prompt.
echo.
pause

:: Attempt to re-launch with admin rights
powershell -Command "Start-Process '%~1' -Verb RunAs -ArgumentList '%~2'"

exit /b 0
