@echo off
:: Software License & Product Key Extraction Utility
:: Extracts license keys, product keys, and software details for machine transfers

setlocal EnableDelayedExpansion

cd /d "%~dp0"

cls
echo.
echo ================================================================================
echo           SOFTWARE LICENSE ^& PRODUCT KEY EXTRACTION UTILITY
echo ================================================================================
echo.
echo This utility extracts software licenses and product keys for transfer.
echo.
echo ================================================================================
echo.

:MENU
echo  LICENSE EXTRACTION OPTIONS
echo  --------------------------
echo  [1]  Extract All Licenses and Keys (Comprehensive)
echo  [2]  Windows Product Key Only
echo  [3]  Microsoft Office Keys Only
echo  [4]  Common Software Keys (Adobe, AutoCAD, etc.)
echo  [5]  Installed Software List with Versions
echo  [6]  Export Complete Transfer Document
echo  [7]  Quick Reference Guide
echo.
echo  [Q]  Return to Main Menu
echo.
echo ================================================================================
set /p choice="Select option: "

if /i "%choice%"=="1" goto EXTRACT_ALL
if /i "%choice%"=="2" goto WINDOWS_KEY
if /i "%choice%"=="3" goto OFFICE_KEYS
if /i "%choice%"=="4" goto COMMON_KEYS
if /i "%choice%"=="5" goto SOFTWARE_LIST
if /i "%choice%"=="6" goto EXPORT_DOCUMENT
if /i "%choice%"=="7" goto REFERENCE_GUIDE
if /i "%choice%"=="Q" goto QUIT

echo Invalid selection.
timeout /t 2 >nul
cls
echo.
echo ================================================================================
echo           SOFTWARE LICENSE ^& PRODUCT KEY EXTRACTION UTILITY
echo ================================================================================
echo.
goto MENU

:EXTRACT_ALL
cls
echo.
echo [COMPREHENSIVE LICENSE EXTRACTION]
echo ================================================================================
echo.
echo Scanning system for all license keys and software information...
echo This may take 2-3 minutes...
echo.

echo [1/4] Extracting Windows Product Key...
echo.
powershell -ExecutionPolicy Bypass -Command "& { try { $path = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; $key = (Get-ItemProperty -Path $path).DigitalProductId; if ($key) { function Get-WindowsKey { param([byte[]]$DigitalProductId); $KeyOffset = 52; $isWin8 = [int]($DigitalProductId[$KeyOffset + 14] / 6) -band 1; $DigitalProductId[$KeyOffset + 14] = ($DigitalProductId[$KeyOffset + 14] -band 0xF7) -bor (($isWin8 -band 2) * 4); $i = 24; $Chars = 'BCDFGHJKMPQRTVWXY2346789'; $ProductKey = ''; while ($i -ge 0) { $Cur = 0; $x = 14; while ($x -ge 0) { $Cur = $Cur * 256; $Cur = $DigitalProductId[$x + $KeyOffset] + $Cur; $DigitalProductId[$x + $KeyOffset] = [math]::Floor($Cur / 24); $Cur = $Cur %% 24; $x = $x - 1 }; $i = $i - 1; $ProductKey = $Chars[$Cur] + $ProductKey; if ((($i + 1) %% 5) -eq 0 -and $i -ne -1) { $ProductKey = '-' + $ProductKey } }; return $ProductKey }; $winKey = Get-WindowsKey -DigitalProductId $key; Write-Host 'Windows Product Information:' -ForegroundColor Cyan; Write-Host '  Product Name: ' (Get-ItemProperty -Path $path).ProductName; Write-Host '  Edition: ' (Get-ItemProperty -Path $path).EditionID; Write-Host '  Product Key: ' $winKey -ForegroundColor Green; Write-Host '' } else { Write-Host 'Unable to retrieve Windows product key' -ForegroundColor Red } } catch { Write-Host 'Error: ' $_.Exception.Message -ForegroundColor Red } }"

echo.
echo [2/4] Extracting Microsoft Office Keys...
echo.
powershell -ExecutionPolicy Bypass -Command "& { $officeKeys = @(); $officePaths = @('HKLM:\SOFTWARE\Microsoft\Office', 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Office'); foreach ($basePath in $officePaths) { if (Test-Path $basePath) { $versions = Get-ChildItem -Path $basePath -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '\d+\.\d+' }; foreach ($version in $versions) { $regPath = Join-Path $version.PSPath 'Registration'; if (Test-Path $regPath) { $products = Get-ChildItem -Path $regPath -ErrorAction SilentlyContinue; foreach ($product in $products) { try { $productName = (Get-ItemProperty -Path $product.PSPath -ErrorAction SilentlyContinue).ProductName; $digitalProductId = (Get-ItemProperty -Path $product.PSPath -ErrorAction SilentlyContinue).DigitalProductId; if ($digitalProductId -and $productName) { function Get-OfficeKey { param([byte[]]$DigitalProductId); $KeyOffset = 52; $Chars = 'BCDFGHJKMPQRTVWXY2346789'; $ProductKey = ''; for ($i = 24; $i -ge 0; $i--) { $Cur = 0; for ($x = 14; $x -ge 0; $x--) { $Cur = $Cur * 256; $Cur = $DigitalProductId[$x + $KeyOffset] + $Cur; $DigitalProductId[$x + $KeyOffset] = [math]::Floor($Cur / 24); $Cur = $Cur %% 24 }; $ProductKey = $Chars[$Cur] + $ProductKey; if ((($i + 1) %% 5) -eq 0 -and $i -ne -1) { $ProductKey = '-' + $ProductKey } }; return $ProductKey }; $officeKey = Get-OfficeKey -DigitalProductId $digitalProductId; $officeKeys += [PSCustomObject]@{ Product = $productName; ProductKey = $officeKey; Version = $version.PSChildName } } } catch {} } } } } }; if ($officeKeys.Count -gt 0) { Write-Host 'Microsoft Office Licenses:' -ForegroundColor Cyan; foreach ($key in $officeKeys) { Write-Host '  Product: ' $key.Product; Write-Host '  Product Key: ' $key.ProductKey -ForegroundColor Green; Write-Host '' } } else { Write-Host 'No Office keys found (may be Office 365/subscription)' -ForegroundColor Yellow; Write-Host '' } }"

echo.
echo [3/4] Scanning for Other Software Keys...
echo.
powershell -ExecutionPolicy Bypass -Command "& { $foundKeys = @(); $softwareRegistry = @{ 'Adobe Products' = @('HKLM:\SOFTWARE\Adobe', 'HKLM:\SOFTWARE\Wow6432Node\Adobe'); 'Autodesk Products' = @('HKLM:\SOFTWARE\Autodesk', 'HKLM:\SOFTWARE\Wow6432Node\Autodesk') }; foreach ($software in $softwareRegistry.Keys) { foreach ($path in $softwareRegistry[$software]) { if (Test-Path $path) { $items = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue; foreach ($item in $items) { $props = Get-ItemProperty -Path $item.PSPath -ErrorAction SilentlyContinue; $keyProps = $props.PSObject.Properties | Where-Object { $_.Name -match 'Serial|License|Key|Product.*Key' -and $_.Value -match '[A-Z0-9]{5,}' }; foreach ($prop in $keyProps) { $foundKeys += [PSCustomObject]@{ Software = $software; Key = $prop.Value } } } } } }; if ($foundKeys.Count -gt 0) { Write-Host 'Additional Software Keys:' -ForegroundColor Cyan; $foundKeys | Select-Object -Unique | ForEach-Object { Write-Host '  ' $_.Software ': ' $_.Key -ForegroundColor Green } } else { Write-Host 'No additional software keys found' -ForegroundColor Yellow }; Write-Host '' }"

echo.
echo [4/4] Generating Software List...
echo.
powershell -ExecutionPolicy Bypass -Command "& { $software = @(); $regPaths = @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'); foreach ($path in $regPaths) { $apps = Get-ItemProperty $path -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName }; $software += $apps }; $software = $software | Sort-Object DisplayName -Unique; Write-Host ('Total Applications: ' + $software.Count) -ForegroundColor Cyan; Write-Host '' }"

echo.
echo ================================================================================
echo [COMPLETE] License extraction finished
echo ================================================================================
echo.
echo TIP: Use option [6] to export all this information to a file!
echo.
pause
goto MENU

:WINDOWS_KEY
cls
echo.
echo [WINDOWS PRODUCT KEY]
echo ================================================================================
echo.

powershell -ExecutionPolicy Bypass -Command "& { try { $path = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; $key = (Get-ItemProperty -Path $path).DigitalProductId; if ($key) { function Get-WindowsKey { param([byte[]]$DigitalProductId); $KeyOffset = 52; $isWin8 = [int]($DigitalProductId[$KeyOffset + 14] / 6) -band 1; $DigitalProductId[$KeyOffset + 14] = ($DigitalProductId[$KeyOffset + 14] -band 0xF7) -bor (($isWin8 -band 2) * 4); $i = 24; $Chars = 'BCDFGHJKMPQRTVWXY2346789'; $ProductKey = ''; while ($i -ge 0) { $Cur = 0; $x = 14; while ($x -ge 0) { $Cur = $Cur * 256; $Cur = $DigitalProductId[$x + $KeyOffset] + $Cur; $DigitalProductId[$x + $KeyOffset] = [math]::Floor($Cur / 24); $Cur = $Cur %% 24; $x = $x - 1 }; $i = $i - 1; $ProductKey = $Chars[$Cur] + $ProductKey; if ((($i + 1) %% 5) -eq 0 -and $i -ne -1) { $ProductKey = '-' + $ProductKey } }; return $ProductKey }; $winKey = Get-WindowsKey -DigitalProductId $key; Write-Host ''; Write-Host 'Windows Product Information:' -ForegroundColor Cyan; Write-Host '  Product Name: ' (Get-ItemProperty -Path $path).ProductName; Write-Host '  Edition: ' (Get-ItemProperty -Path $path).EditionID; Write-Host '  Build: ' (Get-ItemProperty -Path $path).CurrentBuild; Write-Host '  Product Key: ' $winKey -ForegroundColor Green; Write-Host '  Product ID: ' (Get-ItemProperty -Path $path).ProductId; Write-Host ''; Write-Host 'Activation Status:'; $activation = Get-CimInstance -ClassName SoftwareLicensingProduct | Where-Object { $_.PartialProductKey }; if ($activation) { Write-Host '  Status: ' $activation.LicenseStatus; Write-Host '  Description: ' $activation.Description } } else { Write-Host 'Unable to retrieve Windows product key' -ForegroundColor Red } } catch { Write-Host 'Error retrieving Windows key: ' $_.Exception.Message -ForegroundColor Red } }"

echo.
pause
goto MENU

:OFFICE_KEYS
cls
echo.
echo [MICROSOFT OFFICE PRODUCT KEYS]
echo ================================================================================
echo.

powershell -ExecutionPolicy Bypass -Command "& { Write-Host 'Scanning for Microsoft Office installations...' -ForegroundColor Cyan; Write-Host ''; $officeKeys = @(); $officePaths = @('HKLM:\SOFTWARE\Microsoft\Office', 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Office'); foreach ($basePath in $officePaths) { if (Test-Path $basePath) { $versions = Get-ChildItem -Path $basePath -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '\d+\.\d+' }; foreach ($version in $versions) { $regPath = Join-Path $version.PSPath 'Registration'; if (Test-Path $regPath) { $products = Get-ChildItem -Path $regPath -ErrorAction SilentlyContinue; foreach ($product in $products) { try { $productName = (Get-ItemProperty -Path $product.PSPath -ErrorAction SilentlyContinue).ProductName; $digitalProductId = (Get-ItemProperty -Path $product.PSPath -ErrorAction SilentlyContinue).DigitalProductId; if ($digitalProductId -and $productName) { function Get-OfficeKey { param([byte[]]$DigitalProductId); $KeyOffset = 52; $Chars = 'BCDFGHJKMPQRTVWXY2346789'; $ProductKey = ''; for ($i = 24; $i -ge 0; $i--) { $Cur = 0; for ($x = 14; $x -ge 0; $x--) { $Cur = $Cur * 256; $Cur = $DigitalProductId[$x + $KeyOffset] + $Cur; $DigitalProductId[$x + $KeyOffset] = [math]::Floor($Cur / 24); $Cur = $Cur %% 24 }; $ProductKey = $Chars[$Cur] + $ProductKey; if ((($i + 1) %% 5) -eq 0 -and $i -ne -1) { $ProductKey = '-' + $ProductKey } }; return $ProductKey }; $officeKey = Get-OfficeKey -DigitalProductId $digitalProductId; $officeKeys += [PSCustomObject]@{ Product = $productName; ProductKey = $officeKey; Version = $version.PSChildName } } } catch {} } } } } }; if ($officeKeys.Count -gt 0) { Write-Host 'Microsoft Office Licenses Found:' -ForegroundColor Green; Write-Host ''; foreach ($key in $officeKeys) { Write-Host '  Product: ' $key.Product -ForegroundColor Cyan; Write-Host '  Version: ' $key.Version; Write-Host '  Product Key: ' $key.ProductKey -ForegroundColor Green; Write-Host '' } } else { Write-Host 'No Microsoft Office product keys found in registry' -ForegroundColor Yellow; Write-Host ''; Write-Host 'Note: Office 365/Microsoft 365 uses account-based licensing' -ForegroundColor Gray; Write-Host 'Check your Microsoft account at account.microsoft.com' -ForegroundColor Gray } }"

echo.
pause
goto MENU

:COMMON_KEYS
cls
echo.
echo [COMMON SOFTWARE LICENSE KEYS]
echo ================================================================================
echo.

powershell -ExecutionPolicy Bypass -Command "& { Write-Host 'Scanning for common software license keys...' -ForegroundColor Cyan; Write-Host ''; $foundKeys = @(); $softwareRegistry = @{ 'Adobe Products' = @('HKLM:\SOFTWARE\Adobe', 'HKLM:\SOFTWARE\Wow6432Node\Adobe'); 'Autodesk Products' = @('HKLM:\SOFTWARE\Autodesk', 'HKLM:\SOFTWARE\Wow6432Node\Autodesk'); 'Corel Products' = @('HKLM:\SOFTWARE\Corel', 'HKLM:\SOFTWARE\Wow6432Node\Corel'); 'VMware' = @('HKLM:\SOFTWARE\VMware, Inc.'); 'Tableau' = @('HKLM:\SOFTWARE\Tableau'); 'MATLAB' = @('HKLM:\SOFTWARE\MathWorks'); 'SolidWorks' = @('HKLM:\SOFTWARE\SolidWorks'); 'Visual Studio' = @('HKLM:\SOFTWARE\Microsoft\VisualStudio') }; foreach ($software in $softwareRegistry.Keys) { foreach ($path in $softwareRegistry[$software]) { if (Test-Path $path) { $items = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue; foreach ($item in $items) { $props = Get-ItemProperty -Path $item.PSPath -ErrorAction SilentlyContinue; $keyProps = $props.PSObject.Properties | Where-Object { $_.Name -match 'Serial|License|Key|Product.*Key|Registration' -and $_.Value -match '[A-Z0-9]{5,}' }; foreach ($prop in $keyProps) { $foundKeys += [PSCustomObject]@{ Software = $software; Property = $prop.Name; Value = $prop.Value; Path = $item.Name } } } } } }; if ($foundKeys.Count -gt 0) { Write-Host 'License Keys Found:' -ForegroundColor Green; Write-Host ''; $foundKeys | Sort-Object Software | ForEach-Object { Write-Host '  Software: ' $_.Software -ForegroundColor Cyan; Write-Host '  Property: ' $_.Property; Write-Host '  Key/Value: ' $_.Value -ForegroundColor Green; Write-Host '  Location: ' $_.Path -ForegroundColor Gray; Write-Host '' } } else { Write-Host 'No additional software license keys found in common locations' -ForegroundColor Yellow } }"

echo.
pause
goto MENU

:SOFTWARE_LIST
cls
echo.
echo [INSTALLED SOFTWARE WITH VERSIONS]
echo ================================================================================
echo.

powershell -ExecutionPolicy Bypass -Command "& { Write-Host 'Generating comprehensive software list...' -ForegroundColor Cyan; Write-Host ''; $software = @(); $regPaths = @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'); foreach ($path in $regPaths) { $apps = Get-ItemProperty $path -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName }; $software += $apps | Select-Object DisplayName, DisplayVersion, Publisher, InstallDate, InstallLocation, UninstallString }; $software = $software | Sort-Object DisplayName -Unique; Write-Host ('Total Applications Found: ' + $software.Count) -ForegroundColor Green; Write-Host ''; Write-Host 'APPLICATION LIST:' -ForegroundColor Cyan; Write-Host ('=' * 80); $software | Format-Table -Property DisplayName, DisplayVersion, Publisher -AutoSize | Out-String -Width 120 }"

echo.
set /p export_csv="Export to CSV file? (Y/N): "
if /i "%export_csv%"=="Y" (
    set csv_file=%~dp0SoftwareList_%COMPUTERNAME%_%date:~-4%%date:~-10,2%%date:~-7,2%.csv
    set csv_file=!csv_file: =0!
    powershell -ExecutionPolicy Bypass -Command "& { $software = @(); $regPaths = @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'); foreach ($path in $regPaths) { $apps = Get-ItemProperty $path -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName }; $software += $apps | Select-Object DisplayName, DisplayVersion, Publisher, InstallDate, InstallLocation }; $software = $software | Sort-Object DisplayName -Unique; $software | Export-Csv -Path '!csv_file!' -NoTypeInformation -Encoding UTF8; Write-Host 'Exported to: !csv_file!' -ForegroundColor Green }"
    echo.
)

pause
goto MENU

:EXPORT_DOCUMENT
cls
echo.
echo [EXPORT COMPLETE TRANSFER DOCUMENT]
echo ================================================================================
echo.

set output_file=%~dp0SoftwareLicenses_%COMPUTERNAME%_%date:~-4%%date:~-10,2%%date:~-7,2%.txt
set output_file=%output_file: =0%

echo Creating comprehensive license transfer document...
echo Output file: %output_file%
echo.

powershell -ExecutionPolicy Bypass -Command "& { $output = '%output_file%'; 'SOFTWARE LICENSE TRANSFER DOCUMENT' | Out-File -FilePath $output -Encoding UTF8; '=' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; 'Computer: %COMPUTERNAME%' | Out-File -FilePath $output -Append -Encoding UTF8; 'Export Date: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | Out-File -FilePath $output -Append -Encoding UTF8; 'Generated by: Asset Discovery Toolkit' | Out-File -FilePath $output -Append -Encoding UTF8; '=' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; 'SECTION 1: WINDOWS LICENSE' | Out-File -FilePath $output -Append -Encoding UTF8; '-' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; try { $path = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; $key = (Get-ItemProperty -Path $path).DigitalProductId; if ($key) { function Get-WindowsKey { param([byte[]]$DigitalProductId); $KeyOffset = 52; $isWin8 = [int]($DigitalProductId[$KeyOffset + 14] / 6) -band 1; $DigitalProductId[$KeyOffset + 14] = ($DigitalProductId[$KeyOffset + 14] -band 0xF7) -bor (($isWin8 -band 2) * 4); $i = 24; $Chars = 'BCDFGHJKMPQRTVWXY2346789'; $ProductKey = ''; while ($i -ge 0) { $Cur = 0; $x = 14; while ($x -ge 0) { $Cur = $Cur * 256; $Cur = $DigitalProductId[$x + $KeyOffset] + $Cur; $DigitalProductId[$x + $KeyOffset] = [math]::Floor($Cur / 24); $Cur = $Cur %% 24; $x = $x - 1 }; $i = $i - 1; $ProductKey = $Chars[$Cur] + $ProductKey; if ((($i + 1) %% 5) -eq 0 -and $i -ne -1) { $ProductKey = '-' + $ProductKey } }; return $ProductKey }; $winKey = Get-WindowsKey -DigitalProductId $key; 'Product Name: ' + (Get-ItemProperty -Path $path).ProductName | Out-File -FilePath $output -Append -Encoding UTF8; 'Edition: ' + (Get-ItemProperty -Path $path).EditionID | Out-File -FilePath $output -Append -Encoding UTF8; 'Build: ' + (Get-ItemProperty -Path $path).CurrentBuild | Out-File -FilePath $output -Append -Encoding UTF8; 'Product Key: ' + $winKey | Out-File -FilePath $output -Append -Encoding UTF8; 'Product ID: ' + (Get-ItemProperty -Path $path).ProductId | Out-File -FilePath $output -Append -Encoding UTF8 } } catch { 'Error retrieving Windows key' | Out-File -FilePath $output -Append -Encoding UTF8 }; '' | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; 'SECTION 2: MICROSOFT OFFICE LICENSES' | Out-File -FilePath $output -Append -Encoding UTF8; '-' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; $officeKeys = @(); $officePaths = @('HKLM:\SOFTWARE\Microsoft\Office', 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Office'); foreach ($basePath in $officePaths) { if (Test-Path $basePath) { $versions = Get-ChildItem -Path $basePath -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '\d+\.\d+' }; foreach ($version in $versions) { $regPath = Join-Path $version.PSPath 'Registration'; if (Test-Path $regPath) { $products = Get-ChildItem -Path $regPath -ErrorAction SilentlyContinue; foreach ($product in $products) { try { $productName = (Get-ItemProperty -Path $product.PSPath -ErrorAction SilentlyContinue).ProductName; $digitalProductId = (Get-ItemProperty -Path $product.PSPath -ErrorAction SilentlyContinue).DigitalProductId; if ($digitalProductId -and $productName) { function Get-OfficeKey { param([byte[]]$DigitalProductId); $KeyOffset = 52; $Chars = 'BCDFGHJKMPQRTVWXY2346789'; $ProductKey = ''; for ($i = 24; $i -ge 0; $i--) { $Cur = 0; for ($x = 14; $x -ge 0; $x--) { $Cur = $Cur * 256; $Cur = $DigitalProductId[$x + $KeyOffset] + $Cur; $DigitalProductId[$x + $KeyOffset] = [math]::Floor($Cur / 24); $Cur = $Cur %% 24 }; $ProductKey = $Chars[$Cur] + $ProductKey; if ((($i + 1) %% 5) -eq 0 -and $i -ne -1) { $ProductKey = '-' + $ProductKey } }; return $ProductKey }; $officeKey = Get-OfficeKey -DigitalProductId $digitalProductId; $officeKeys += [PSCustomObject]@{ Product = $productName; ProductKey = $officeKey; Version = $version.PSChildName } } } catch {} } } } } }; if ($officeKeys.Count -gt 0) { foreach ($key in $officeKeys) { 'Product: ' + $key.Product | Out-File -FilePath $output -Append -Encoding UTF8; 'Version: ' + $key.Version | Out-File -FilePath $output -Append -Encoding UTF8; 'Product Key: ' + $key.ProductKey | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8 } } else { 'No Microsoft Office product keys found' | Out-File -FilePath $output -Append -Encoding UTF8; 'Note: Office 365/Microsoft 365 uses account-based licensing' | Out-File -FilePath $output -Append -Encoding UTF8 }; '' | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; 'SECTION 3: INSTALLED SOFTWARE LIST' | Out-File -FilePath $output -Append -Encoding UTF8; '-' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; $software = @(); $regPaths = @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'); foreach ($path in $regPaths) { $apps = Get-ItemProperty $path -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName }; $software += $apps | Select-Object DisplayName, DisplayVersion, Publisher, InstallDate }; $software = $software | Sort-Object DisplayName -Unique; ('Total Applications: ' + $software.Count) | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; foreach ($app in $software) { $app.DisplayName + ' - Version: ' + $app.DisplayVersion + ' - Publisher: ' + $app.Publisher | Out-File -FilePath $output -Append -Encoding UTF8 }; '' | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; 'SECTION 4: TRANSFER NOTES' | Out-File -FilePath $output -Append -Encoding UTF8; '-' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; 'IMPORTANT REMINDERS:' | Out-File -FilePath $output -Append -Encoding UTF8; '- Windows: Deactivate on old machine before activating on new machine' | Out-File -FilePath $output -Append -Encoding UTF8; '- Office: Uninstall from old machine before installing on new' | Out-File -FilePath $output -Append -Encoding UTF8; '- Check license terms - some licenses are non-transferable' | Out-File -FilePath $output -Append -Encoding UTF8; '- Subscription software (Adobe CC, Office 365) - sign in with account' | Out-File -FilePath $output -Append -Encoding UTF8; '- Store this document securely - contains sensitive license keys' | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; '=' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; Write-Host '[SUCCESS] Transfer document created' -ForegroundColor Green }"

echo.
echo ================================================================================
echo [SUCCESS] Complete transfer document created!
echo ================================================================================
echo.
echo File: %output_file%
echo.
set /p open_now="Open document now? (Y/N): "

if /i "%open_now%"=="Y" (
    notepad "%output_file%"
)

echo.
echo IMPORTANT: Store this file securely!
echo - Contains sensitive product keys
echo - Use for machine transfer documentation
echo - Keep in password manager or encrypted storage
echo.
pause
goto MENU

:REFERENCE_GUIDE
cls
echo.
echo [LICENSE TRANSFER REFERENCE GUIDE]
echo ================================================================================
echo.
type << EOF
GUIDE TO TRANSFERRING SOFTWARE LICENSES
================================================================================

1. WINDOWS LICENSE
------------------
Types:
- Retail: Fully transferable to new machine
- OEM: Tied to original hardware (non-transferable)
- Volume: Check organization license agreement

Transfer Process:
1. Before removing old machine from service:
   - Extract product key using this utility
   - Deactivate: Settings ^> Update ^& Security ^> Activation ^> Change key

2. On new machine:
   - Install Windows
   - Enter product key during installation or after
   - Activate: Settings ^> Update ^& Security ^> Activation

Command to activate:
   slmgr /ipk XXXXX-XXXXX-XXXXX-XXXXX-XXXXX
   slmgr /ato

================================================================================

2. MICROSOFT OFFICE LICENSE
----------------------------
Types:
- Perpetual (2019, 2021): Transferable
- Office 365/Microsoft 365: Account-based (easy transfer)

Transfer Process:
Perpetual License:
1. Old machine: Uninstall Office completely
2. Extract product key using this utility
3. New machine: Install Office and enter key
4. Activate online or by phone

Office 365:
1. Old machine: Sign out of account
2. New machine: Sign in with Microsoft account
3. Download and install from portal

================================================================================

3. ADOBE CREATIVE CLOUD
------------------------
Transfer Process:
1. Old machine: Sign out of Adobe account
2. Deactivate: Help ^> Sign Out
3. New machine: Sign in and download apps
4. Each account allows 2 active installations

For older perpetual licenses (CS6, etc):
1. Extract serial number from registry
2. Deactivate old installation
3. Install on new machine with serial

================================================================================

4. AUTODESK PRODUCTS
---------------------
Transfer Process:
1. Find product key and serial number
2. Uninstall from old machine
3. Sign in to Autodesk account
4. Download installer from account portal
5. Install with same serial number

Note: May need to contact Autodesk to transfer license

================================================================================

5. GENERAL SOFTWARE TRANSFER CHECKLIST
---------------------------------------
Before Transfer:
[ ] Extract all product keys using this utility
[ ] Document software versions
[ ] Save any custom settings/configurations
[ ] Export data/project files
[ ] Check license type (retail/OEM/volume)
[ ] Verify license is transferable
[ ] Deactivate software on old machine

During Transfer:
[ ] Install software on new machine
[ ] Enter product keys
[ ] Activate online
[ ] Restore settings/configurations
[ ] Import data/project files
[ ] Test functionality

After Transfer:
[ ] Verify all software activated
[ ] Delete product keys from insecure locations
[ ] Update asset management system
[ ] Document new machine configuration

================================================================================

6. LICENSE TYPES EXPLAINED
---------------------------
Retail License:
- Purchased from store or online
- Fully transferable
- Can move between machines
- May have activation limit

OEM License:
- Came with computer purchase
- Tied to original hardware
- Generally non-transferable
- Check manufacturer terms

Volume License:
- Organization/business purchase
- Terms vary by agreement
- Check with IT department
- May require license server

Subscription License:
- Office 365, Adobe CC, etc.
- Account-based
- Easy to transfer
- Sign out/sign in process

================================================================================

7. TROUBLESHOOTING ACTIVATION
------------------------------
"Product key already in use":
- Ensure old machine is deactivated
- Wait 24-48 hours for Microsoft servers to update
- Use phone activation if online fails

"Product key invalid":
- Verify key was typed correctly
- Check if key matches Windows edition
- Ensure key hasn't been revoked

Cannot deactivate old machine:
- Remove from Microsoft account online
- Use phone activation on new machine
- Explain situation to support

================================================================================

8. IMPORTANT NOTES
------------------
- Always deactivate before removing old hardware
- Keep product keys in secure storage
- Check license agreements for transfer restrictions
- Some enterprise software requires IT approval
- Document all transfers for audit purposes
- Test activation before disposing of old machine

================================================================================

For more help, use the specific extraction options in this utility.

EOF

echo.
pause
goto MENU

:QUIT
exit /b 0
