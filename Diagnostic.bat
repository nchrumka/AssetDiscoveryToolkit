@echo off
:: Quick Diagnostic - Asset Discovery Toolkit
:: This script helps diagnose common setup issues

echo.
echo ================================================================================
echo              ASSET DISCOVERY TOOLKIT - DIAGNOSTIC
echo ================================================================================
echo.

set SCRIPT_DIR=%~dp0
echo Script Location: %SCRIPT_DIR%
echo.

echo [Checking Directory Structure]
echo -------------------------------------------------------------------------

if exist "%SCRIPT_DIR%modules" (
    echo [OK] modules folder found
) else (
    echo [ERROR] modules folder NOT FOUND
    echo         Expected: %SCRIPT_DIR%modules
)

if exist "%SCRIPT_DIR%config" (
    echo [OK] config folder found
) else (
    echo [ERROR] config folder NOT FOUND
)

if exist "%SCRIPT_DIR%output" (
    echo [OK] output folder found
) else (
    echo [INFO] output folder not found (will be created automatically)
)

if exist "%SCRIPT_DIR%logs" (
    echo [OK] logs folder found
) else (
    echo [INFO] logs folder not found (will be created automatically)
)

echo.
echo [Checking Core Modules]
echo -------------------------------------------------------------------------

set MODULE_COUNT=0

if exist "%SCRIPT_DIR%modules\SystemInfo.ps1" (
    echo [OK] SystemInfo.ps1
    set /a MODULE_COUNT+=1
) else (
    echo [ERROR] SystemInfo.ps1 NOT FOUND
)

if exist "%SCRIPT_DIR%modules\NetworkInfo.ps1" (
    echo [OK] NetworkInfo.ps1
    set /a MODULE_COUNT+=1
) else (
    echo [ERROR] NetworkInfo.ps1 NOT FOUND
)

if exist "%SCRIPT_DIR%modules\SoftwareInfo.ps1" (
    echo [OK] SoftwareInfo.ps1
    set /a MODULE_COUNT+=1
) else (
    echo [ERROR] SoftwareInfo.ps1 NOT FOUND
)

if exist "%SCRIPT_DIR%modules\SecurityInfo.ps1" (
    echo [OK] SecurityInfo.ps1
    set /a MODULE_COUNT+=1
) else (
    echo [ERROR] SecurityInfo.ps1 NOT FOUND
)

if exist "%SCRIPT_DIR%modules\UserInfo.ps1" (
    echo [OK] UserInfo.ps1
    set /a MODULE_COUNT+=1
) else (
    echo [ERROR] UserInfo.ps1 NOT FOUND
)

if exist "%SCRIPT_DIR%modules\RemoteCollector.ps1" (
    echo [OK] RemoteCollector.ps1
    set /a MODULE_COUNT+=1
) else (
    echo [ERROR] RemoteCollector.ps1 NOT FOUND
)

echo.
echo Modules Found: %MODULE_COUNT% of 6

echo.
echo [Testing PowerShell]
echo -------------------------------------------------------------------------

powershell -Command "Write-Host '[OK] PowerShell is available'" 2>nul
if errorlevel 1 (
    echo [ERROR] PowerShell not working
    echo         This toolkit requires PowerShell
) else (
    powershell -Command "Write-Host 'PowerShell Version: ' -NoNewline; Write-Host $PSVersionTable.PSVersion.ToString()"
)

echo.
echo [Creating Test Directories]
echo -------------------------------------------------------------------------

if not exist "%SCRIPT_DIR%output" (
    mkdir "%SCRIPT_DIR%output" 2>nul
    if exist "%SCRIPT_DIR%output" (
        echo [OK] Created output folder
    ) else (
        echo [ERROR] Could not create output folder
    )
)

if not exist "%SCRIPT_DIR%logs" (
    mkdir "%SCRIPT_DIR%logs" 2>nul
    if exist "%SCRIPT_DIR%logs" (
        echo [OK] Created logs folder
    ) else (
        echo [ERROR] Could not create logs folder
    )
)

if not exist "%SCRIPT_DIR%output\json" mkdir "%SCRIPT_DIR%output\json" 2>nul
if not exist "%SCRIPT_DIR%output\csv" mkdir "%SCRIPT_DIR%output\csv" 2>nul
if not exist "%SCRIPT_DIR%output\xml" mkdir "%SCRIPT_DIR%output\xml" 2>nul
if not exist "%SCRIPT_DIR%output\reports" mkdir "%SCRIPT_DIR%output\reports" 2>nul

echo [OK] All output subdirectories created

echo.
echo [Write Permission Test]
echo -------------------------------------------------------------------------

echo test > "%SCRIPT_DIR%output\test.tmp" 2>nul
if exist "%SCRIPT_DIR%output\test.tmp" (
    echo [OK] Write permissions confirmed
    del "%SCRIPT_DIR%output\test.tmp" 2>nul
) else (
    echo [ERROR] Cannot write to output folder
    echo         Check USB/folder permissions
)

echo.
echo ================================================================================
echo                          DIAGNOSTIC COMPLETE
echo ================================================================================
echo.

if %MODULE_COUNT% EQU 6 (
    echo [SUCCESS] All modules found - toolkit is ready!
    echo.
    echo Next step: Run AssetToolkit.bat
) else (
    echo [WARNING] Some modules are missing
    echo.
    echo Please ensure you extracted the complete toolkit folder.
    echo Missing modules will prevent certain features from working.
)

echo.
echo Press any key to continue...
pause >nul
