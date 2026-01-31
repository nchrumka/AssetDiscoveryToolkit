@echo off
setlocal EnableDelayedExpansion

:: Asset Discovery Toolkit - Main Launcher
:: Version 1.0.0
:: Michigan Medicine HITS - Device Lifecycle Management

:: Set working directory to script location
cd /d "%~dp0"

:: Display professional header
cls
echo.
echo ================================================================================
echo                     ASSET DISCOVERY TOOLKIT (ADT)
echo             Michigan Medicine HITS - Device Lifecycle Management
echo ================================================================================
echo                              Version 1.0.0
echo ================================================================================
echo.

:: Check PowerShell availability
powershell -Command "exit" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] PowerShell not found. This toolkit requires PowerShell 5.1 or higher.
    echo         PowerShell is included with Windows 10/11.
    pause
    exit /b 1
)

:: Check admin status
net session >nul 2>&1
if %errorlevel% == 0 (
    set "ADMIN_STATUS=[ADMINISTRATOR]"
    set "ADMIN_COLOR=0A"
) else (
    set "ADMIN_STATUS=[STANDARD USER]"
    set "ADMIN_COLOR=0E"
)

:: Main Menu Loop
:MENU
cls
echo.
echo ================================================================================
echo                     ASSET DISCOVERY TOOLKIT (ADT)
echo             Michigan Medicine HITS - Device Lifecycle Management
echo ================================================================================
echo  Current Session: %ADMIN_STATUS%
echo  Working Directory: %CD%
echo ================================================================================
echo.
echo  CORE COLLECTION MODULES
echo  -----------------------
echo  [1]  System Information         - Hardware, BIOS, OS details
echo  [2]  Network Information        - IP, MAC, DNS, WiFi profiles
echo  [3]  Software Inventory         - Applications, licenses, updates
echo  [4]  Security Information       - BitLocker, certificates, TPM
echo  [5]  User Information           - Accounts, profiles, groups
echo.
echo  ADVANCED OPERATIONS
echo  -------------------
echo  [6]  Remote System Collector    - Gather data from remote machines
echo  [7]  Comprehensive Scan         - Run all modules (full system audit)
echo  [8]  Custom Module Runner       - Execute specific module
echo  [9]  BitLocker Key Retrieval    - Get recovery keys for drive transfers
echo  [B]  Software License Extract   - Get product keys for transfers
echo.
echo  UTILITIES
echo  ---------
echo  [10] View Recent Output         - Display last collection results
echo  [11] Open Output Folder         - Browse collected data
echo  [12] Clean Output/Logs          - Clear data for fresh start
echo  [13] Configuration Settings     - Modify toolkit settings
echo  [14] Module Management          - Install/update modules
echo.
echo  DOCUMENTATION
echo  -------------
echo  [H]  Help / Usage Guide         - Detailed documentation
echo  [A]  About This Toolkit         - Version and system info
echo.
echo  [Q]  Quit
echo.
echo ================================================================================
set /p choice="Enter selection: "

:: Process menu selection
if /i "%choice%"=="1" goto SYSTEM_INFO
if /i "%choice%"=="2" goto NETWORK_INFO
if /i "%choice%"=="3" goto SOFTWARE_INFO
if /i "%choice%"=="4" goto SECURITY_INFO
if /i "%choice%"=="5" goto USER_INFO
if /i "%choice%"=="6" goto REMOTE_COLLECTOR
if /i "%choice%"=="7" goto COMPREHENSIVE_SCAN
if /i "%choice%"=="8" goto CUSTOM_MODULE
if /i "%choice%"=="9" goto BITLOCKER_KEYS
if /i "%choice%"=="B" goto SOFTWARE_LICENSES
if /i "%choice%"=="10" goto VIEW_OUTPUT
if /i "%choice%"=="11" goto OPEN_OUTPUT
if /i "%choice%"=="12" goto CLEAN_UTILITY
if /i "%choice%"=="13" goto SETTINGS
if /i "%choice%"=="14" goto MODULE_MGMT
if /i "%choice%"=="H" goto HELP
if /i "%choice%"=="A" goto ABOUT
if /i "%choice%"=="Q" goto QUIT

echo Invalid selection. Please try again.
timeout /t 2 >nul
goto MENU

:SYSTEM_INFO
cls
echo.
echo [SYSTEM INFORMATION COLLECTOR]
echo ================================================================================

:: Verify module exists
if not exist "%~dp0modules\SystemInfo.ps1" (
    echo [ERROR] Module not found: %~dp0modules\SystemInfo.ps1
    echo Please ensure all toolkit files are present.
    pause
    goto MENU
)

powershell -ExecutionPolicy Bypass -File "%~dp0modules\SystemInfo.ps1"
echo.
echo ================================================================================
echo Collection complete. Results saved to output folder.
pause
goto MENU

:NETWORK_INFO
cls
echo.
echo [NETWORK INFORMATION COLLECTOR]
echo ================================================================================

if not exist "%~dp0modules\NetworkInfo.ps1" (
    echo [ERROR] Module not found: %~dp0modules\NetworkInfo.ps1
    pause
    goto MENU
)

powershell -ExecutionPolicy Bypass -File "%~dp0modules\NetworkInfo.ps1"
echo.
echo ================================================================================
echo Collection complete. Results saved to output folder.
pause
goto MENU

:SOFTWARE_INFO
cls
echo.
echo [SOFTWARE INVENTORY COLLECTOR]
echo ================================================================================

if not exist "%~dp0modules\SoftwareInfo.ps1" (
    echo [ERROR] Module not found: %~dp0modules\SoftwareInfo.ps1
    pause
    goto MENU
)

powershell -ExecutionPolicy Bypass -File "%~dp0modules\SoftwareInfo.ps1"
echo.
echo ================================================================================
echo Collection complete. Results saved to output folder.
pause
goto MENU

:SECURITY_INFO
cls
echo.
echo [SECURITY INFORMATION COLLECTOR]
echo ================================================================================
if "%ADMIN_STATUS%"=="[STANDARD USER]" (
    echo [INFO] Some security features require Administrator privileges.
    echo        BitLocker keys and certain certificates require admin access.
    echo.
    echo Would you like to run this module with Administrator privileges?
    echo.
    set /p elevate="Run as Administrator? (Y/N/C=Cancel): "
    
    if /i "!elevate!"=="Y" (
        echo.
        echo Requesting elevation...
        powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
        exit /b 0
    )
    if /i "!elevate!"=="C" goto MENU
    echo.
    echo Continuing without admin privileges...
    echo (BitLocker keys will not be accessible)
    echo.
    timeout /t 3 >nul
)

if not exist "%~dp0modules\SecurityInfo.ps1" (
    echo [ERROR] Module not found: %~dp0modules\SecurityInfo.ps1
    pause
    goto MENU
)

powershell -ExecutionPolicy Bypass -File "%~dp0modules\SecurityInfo.ps1"
echo.
echo ================================================================================
echo Collection complete. Results saved to output folder.
pause
goto MENU

:USER_INFO
cls
echo.
echo [USER INFORMATION COLLECTOR]
echo ================================================================================

if not exist "%~dp0modules\UserInfo.ps1" (
    echo [ERROR] Module not found: %~dp0modules\UserInfo.ps1
    pause
    goto MENU
)

powershell -ExecutionPolicy Bypass -File "%~dp0modules\UserInfo.ps1"
echo.
echo ================================================================================
echo Collection complete. Results saved to output folder.
pause
goto MENU

:REMOTE_COLLECTOR
cls
echo.
echo [REMOTE SYSTEM COLLECTOR]
echo ================================================================================
echo This module allows you to collect information from remote computers.
echo You will need appropriate credentials and network access.
echo.

if not exist "%~dp0modules\RemoteCollector.ps1" (
    echo [ERROR] Module not found: %~dp0modules\RemoteCollector.ps1
    pause
    goto MENU
)

powershell -ExecutionPolicy Bypass -File "%~dp0modules\RemoteCollector.ps1"
echo.
echo ================================================================================
pause
goto MENU

:COMPREHENSIVE_SCAN
cls
echo.
echo [COMPREHENSIVE SYSTEM AUDIT]
echo ================================================================================
echo This will run ALL collection modules and generate a complete system profile.
echo Estimated time: 2-5 minutes depending on system.
echo.

if "%ADMIN_STATUS%"=="[STANDARD USER]" (
    echo [INFO] For complete results including BitLocker keys and full security audit,
    echo        Administrator privileges are recommended.
    echo.
    set /p admin_choice="Run as Administrator? (Y/N): "
    
    if /i "!admin_choice!"=="Y" (
        echo.
        echo Requesting elevation...
        powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
        exit /b 0
    )
    echo.
    echo Continuing with standard user privileges...
    echo (Some security features will not be available)
    echo.
    timeout /t 2 >nul
)

echo.
set /p confirm="Proceed with comprehensive scan? (Y/N): "
if /i not "%confirm%"=="Y" goto MENU

echo.
echo Running comprehensive scan...
echo.

echo [1/5] Collecting system information...
if exist "%~dp0modules\SystemInfo.ps1" (
    powershell -ExecutionPolicy Bypass -File "%~dp0modules\SystemInfo.ps1" -Silent
) else (
    echo [SKIP] SystemInfo.ps1 not found
)

echo [2/5] Collecting network information...
if exist "%~dp0modules\NetworkInfo.ps1" (
    powershell -ExecutionPolicy Bypass -File "%~dp0modules\NetworkInfo.ps1" -Silent
) else (
    echo [SKIP] NetworkInfo.ps1 not found
)

echo [3/5] Collecting software inventory...
if exist "%~dp0modules\SoftwareInfo.ps1" (
    powershell -ExecutionPolicy Bypass -File "%~dp0modules\SoftwareInfo.ps1" -Silent
) else (
    echo [SKIP] SoftwareInfo.ps1 not found
)

echo [4/5] Collecting security information...
if exist "%~dp0modules\SecurityInfo.ps1" (
    powershell -ExecutionPolicy Bypass -File "%~dp0modules\SecurityInfo.ps1" -Silent
) else (
    echo [SKIP] SecurityInfo.ps1 not found
)

echo [5/5] Collecting user information...
if exist "%~dp0modules\UserInfo.ps1" (
    powershell -ExecutionPolicy Bypass -File "%~dp0modules\UserInfo.ps1" -Silent
) else (
    echo [SKIP] UserInfo.ps1 not found
)

echo.
echo ================================================================================
echo Comprehensive scan complete! All results saved to output folder.
echo HTML report generated: output\reports\comprehensive-scan-%COMPUTERNAME%.html
pause
goto MENU

:CUSTOM_MODULE
cls
echo.
echo [CUSTOM MODULE RUNNER]
echo ================================================================================
echo Available modules in %~dp0modules:
echo.
dir /b "%~dp0modules\*.ps1" 2>nul
echo.
echo ================================================================================
set /p modname="Enter module filename (or press Enter to cancel): "
if "%modname%"=="" goto MENU

if not exist "%~dp0modules\%modname%" (
    echo.
    echo [ERROR] Module not found: %modname%
    pause
    goto MENU
)

echo.
echo Executing module: %modname%
echo.
powershell -ExecutionPolicy Bypass -File "%~dp0modules\%modname%"
echo.
echo ================================================================================
pause
goto MENU

:BITLOCKER_KEYS
cls
echo.
echo [BITLOCKER RECOVERY KEY RETRIEVAL]
echo ================================================================================
echo.
if exist "%~dp0BitLockerUtility.bat" (
    call "%~dp0BitLockerUtility.bat"
) else (
    echo [ERROR] BitLockerUtility.bat not found
    echo Expected location: %~dp0BitLockerUtility.bat
    echo.
    pause
)
goto MENU

:SOFTWARE_LICENSES
cls
echo.
echo [SOFTWARE LICENSE ^& PRODUCT KEY EXTRACTION]
echo ================================================================================
echo.
if exist "%~dp0SoftwareLicenseUtility.bat" (
    call "%~dp0SoftwareLicenseUtility.bat"
) else (
    echo [ERROR] SoftwareLicenseUtility.bat not found
    echo Expected location: %~dp0SoftwareLicenseUtility.bat
    echo.
    pause
)
goto MENU

:VIEW_OUTPUT
cls
echo.
echo [RECENT OUTPUT VIEWER]
echo ================================================================================
echo Most recent collections:
echo.
dir /b /o-d "%~dp0output\json\*.json" 2>nul | findstr /n "^" | findstr "^[1-5]:"
echo.
echo ================================================================================
set /p viewfile="Enter number to view (or press Enter to cancel): "
if "%viewfile%"=="" goto MENU

echo.
echo Content preview:
echo.
for /f "skip=%viewfile% delims=" %%f in ('dir /b /o-d "%~dp0output\json\*.json" 2^>nul') do (
    type "%~dp0output\json\%%f" | more
    goto VIEW_DONE
)

:VIEW_DONE
echo.
pause
goto MENU

:OPEN_OUTPUT
start "" "%~dp0output"
goto MENU

:CLEAN_UTILITY
cls
echo.
echo [CLEAN OUTPUT/LOGS UTILITY]
echo ================================================================================
echo.
if exist "%~dp0CleanUtility.bat" (
    call "%~dp0CleanUtility.bat"
) else (
    echo [ERROR] CleanUtility.bat not found
    echo Expected location: %~dp0CleanUtility.bat
    echo.
    pause
)
goto MENU

:SETTINGS
cls
echo.
echo [CONFIGURATION SETTINGS]
echo ================================================================================
echo Opening configuration file in default editor...
echo.
echo File: %~dp0config\settings.json
echo.
if exist "%~dp0config\settings.json" (
    notepad "%~dp0config\settings.json"
) else (
    echo Configuration file not found. Creating default configuration...
    if not exist "%~dp0config" mkdir "%~dp0config"
    powershell -ExecutionPolicy Bypass -Command "& {'{\"outputFormats\": [\"JSON\", \"CSV\", \"HTML\"], \"defaultOutputPath\": \"output\", \"logLevel\": \"INFO\", \"autoTimestamp\": true}' | Out-File -FilePath '%~dp0config\settings.json' -Encoding UTF8}"
    notepad "%~dp0config\settings.json"
)
pause
goto MENU

:MODULE_MGMT
cls
echo.
echo [MODULE MANAGEMENT]
echo ================================================================================
echo Installed modules:
echo.
dir /b ".\modules\*.ps1" 2>nul
echo.
echo ================================================================================
echo.
echo Module management options will be expanded in future versions.
echo Current version: 1.0.0
echo.
pause
goto MENU

:HELP
cls
type README.md 2>nul || echo README.md not found. Please ensure all toolkit files are present.
echo.
pause
goto MENU

:ABOUT
cls
echo.
echo ================================================================================
echo                     ASSET DISCOVERY TOOLKIT (ADT)
echo ================================================================================
echo.
echo  Version:        1.0.0
echo  Release Date:   January 2026
echo  Organization:   Michigan Medicine HITS
echo  Department:     Device Lifecycle Management
echo.
echo  Purpose:        Professional IT asset management and lifecycle operations
echo  License:        Internal use - Michigan Medicine
echo.
echo  System Information:
echo  -------------------
echo  Computer Name:  %COMPUTERNAME%
echo  User:           %USERNAME%
echo  OS Version:     
ver
echo  PowerShell:     
powershell -Command "$PSVersionTable.PSVersion.ToString()"
echo  Session Type:   %ADMIN_STATUS%
echo.
echo ================================================================================
pause
goto MENU

:QUIT
cls
echo.
echo ================================================================================
echo Thank you for using Asset Discovery Toolkit
echo ================================================================================
echo.
echo All collection data has been saved to: %~dp0output
echo Logs available in: %~dp0logs
echo.
echo Have a great day!
echo.
timeout /t 3
exit /b 0
