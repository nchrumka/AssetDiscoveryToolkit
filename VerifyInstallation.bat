@echo off
:: Asset Discovery Toolkit - Verification & Test Script
:: Verifies all components are present and functional

setlocal EnableDelayedExpansion

echo.
echo ================================================================================
echo              ASSET DISCOVERY TOOLKIT - VERIFICATION SCRIPT
echo ================================================================================
echo.
echo This script verifies that all toolkit components are properly installed.
echo.

set ERROR_COUNT=0

echo [STEP 1] Checking Directory Structure
echo --------------------------------------------------------------------------------
echo.

set REQUIRED_DIRS=modules config output logs docs templates
for %%D in (%REQUIRED_DIRS%) do (
    if exist "%%D" (
        echo [OK] Directory found: %%D
    ) else (
        echo [ERROR] Missing directory: %%D
        set /a ERROR_COUNT+=1
    )
)

echo.
echo [STEP 2] Checking Core Files
echo --------------------------------------------------------------------------------
echo.

set CORE_FILES=AssetToolkit.bat README.md USAGE_GUIDE.md LICENSE.md PackageDistribution.ps1
for %%F in (%CORE_FILES%) do (
    if exist "%%F" (
        echo [OK] File found: %%F
    ) else (
        echo [ERROR] Missing file: %%F
        set /a ERROR_COUNT+=1
    )
)

echo.
echo [STEP 3] Checking Modules
echo --------------------------------------------------------------------------------
echo.

set MODULES=SystemInfo.ps1 NetworkInfo.ps1 SoftwareInfo.ps1 SecurityInfo.ps1 UserInfo.ps1 RemoteCollector.ps1 _ModuleTemplate.ps1
for %%M in (%MODULES%) do (
    if exist "modules\%%M" (
        echo [OK] Module found: %%M
    ) else (
        echo [ERROR] Missing module: %%M
        set /a ERROR_COUNT+=1
    )
)

echo.
echo [STEP 4] Checking Configuration
echo --------------------------------------------------------------------------------
echo.

if exist "config\settings.json" (
    echo [OK] Configuration file found
) else (
    echo [ERROR] Missing config\settings.json
    set /a ERROR_COUNT+=1
)

echo.
echo [STEP 5] Testing PowerShell Availability
echo --------------------------------------------------------------------------------
echo.

powershell -Command "Write-Host '[OK] PowerShell is available'; Write-Host '[OK] Version:' $PSVersionTable.PSVersion.ToString()" 2>nul
if errorlevel 1 (
    echo [ERROR] PowerShell not found or not functioning
    set /a ERROR_COUNT+=1
)

echo.
echo [STEP 6] Testing Module Syntax
echo --------------------------------------------------------------------------------
echo.

powershell -ExecutionPolicy Bypass -Command "Get-ChildItem .\modules\*.ps1 -Exclude _*.ps1 | ForEach-Object { $errors = $null; $null = [System.Management.Automation.PSParser]::Tokenize((Get-Content $_.FullName -Raw), [ref]$errors); if ($errors) { Write-Host '[ERROR] Syntax errors in:' $_.Name -ForegroundColor Red } else { Write-Host '[OK] Valid syntax:' $_.Name -ForegroundColor Green } }"

echo.
echo [STEP 7] Checking Write Permissions
echo --------------------------------------------------------------------------------
echo.

echo Test > output\test_write.tmp 2>nul
if exist "output\test_write.tmp" (
    echo [OK] Write permissions confirmed
    del output\test_write.tmp 2>nul
) else (
    echo [WARNING] Cannot write to output directory
    set /a ERROR_COUNT+=1
)

echo.
echo [STEP 8] Performing Test Collection
echo --------------------------------------------------------------------------------
echo.

echo Running System Information module in test mode...
powershell -ExecutionPolicy Bypass -Command "try { .\modules\SystemInfo.ps1 -Silent -ErrorAction Stop; Write-Host '[OK] Test collection successful' -ForegroundColor Green } catch { Write-Host '[ERROR] Test collection failed:' $_.Exception.Message -ForegroundColor Red }" 2>nul

echo.
echo ================================================================================
echo                          VERIFICATION COMPLETE
echo ================================================================================
echo.

if %ERROR_COUNT%==0 (
    echo [SUCCESS] All checks passed! Toolkit is ready to use.
    echo.
    echo Next steps:
    echo   1. Launch AssetToolkit.bat to use the main interface
    echo   2. Review README.md for overview
    echo   3. Check USAGE_GUIDE.md for detailed instructions
    echo   4. See docs\QUICK_REFERENCE.md for common tasks
) else (
    echo [WARNING] Found %ERROR_COUNT% issue(s) during verification.
    echo.
    echo Please resolve the errors above before using the toolkit.
    echo If files are missing, ensure you extracted the complete package.
)

echo.
echo ================================================================================
echo.
echo Toolkit Information:
echo   Version: 1.0.0
echo   Location: %CD%
echo   Documentation: See README.md and USAGE_GUIDE.md
echo.
echo ================================================================================
echo.

pause
