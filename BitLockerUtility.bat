@echo off
:: BitLocker Recovery Key Utility
:: Retrieves BitLocker recovery keys for drive transfers and authorization

setlocal EnableDelayedExpansion

:: Check for admin privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ================================================================================
    echo                    ADMINISTRATOR PRIVILEGES REQUIRED
    echo ================================================================================
    echo.
    echo BitLocker recovery keys require Administrator privileges.
    echo Requesting elevation via User Account Control (UAC)...
    echo.
    
    :: Automatically re-launch with admin rights
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)
)

cd /d "%~dp0"

cls
echo.
echo ================================================================================
echo              BITLOCKER RECOVERY KEY RETRIEVAL UTILITY
echo ================================================================================
echo.
echo This utility extracts BitLocker recovery keys for drive transfers.
echo.
echo ================================================================================
echo.

:MENU
echo  BITLOCKER KEY OPTIONS
echo  ---------------------
echo  [1]  Show All BitLocker Keys (On-Screen)
echo  [2]  Export Keys to Secure File
echo  [3]  Show Keys for Specific Drive
echo  [4]  Check BitLocker Status
echo  [5]  Instructions for Drive Transfer
echo.
echo  [Q]  Return to Main Menu
echo.
echo ================================================================================
set /p choice="Select option: "

if /i "%choice%"=="1" goto SHOW_ALL_KEYS
if /i "%choice%"=="2" goto EXPORT_KEYS
if /i "%choice%"=="3" goto SPECIFIC_DRIVE
if /i "%choice%"=="4" goto CHECK_STATUS
if /i "%choice%"=="5" goto INSTRUCTIONS
if /i "%choice%"=="Q" goto QUIT

echo Invalid selection.
timeout /t 2 >nul
cls
echo.
echo ================================================================================
echo              BITLOCKER RECOVERY KEY RETRIEVAL UTILITY
echo ================================================================================
echo.
goto MENU

:SHOW_ALL_KEYS
cls
echo.
echo [BITLOCKER RECOVERY KEYS - ALL DRIVES]
echo ================================================================================
echo.
echo Retrieving BitLocker information...
echo.

powershell -ExecutionPolicy Bypass -Command "& { $drives = Get-BitLockerVolume; if ($drives) { foreach ($drive in $drives) { Write-Host ''; Write-Host 'Drive:' $drive.MountPoint -ForegroundColor Cyan; Write-Host 'Volume Status:' $drive.VolumeStatus; Write-Host 'Encryption:' $drive.EncryptionPercentage'%%'; Write-Host 'Protection Status:' $drive.ProtectionStatus; Write-Host ''; if ($drive.KeyProtector) { $recoveryKeys = $drive.KeyProtector | Where-Object { $_.KeyProtectorType -eq 'RecoveryPassword' }; if ($recoveryKeys) { Write-Host 'RECOVERY KEYS:' -ForegroundColor Yellow; foreach ($key in $recoveryKeys) { Write-Host '  Key ID:' $key.KeyProtectorId -ForegroundColor Gray; Write-Host '  Recovery Password:' $key.RecoveryPassword -ForegroundColor Green; Write-Host ''; } } else { Write-Host 'No recovery passwords found for this drive' -ForegroundColor Red; } } else { Write-Host 'No key protectors found' -ForegroundColor Red; } Write-Host '================================================================================'; } } else { Write-Host 'No BitLocker volumes found on this system' -ForegroundColor Red; } }"

echo.
echo ================================================================================
echo.
echo IMPORTANT: Keep these recovery keys secure!
echo - Store in password manager or secure location
echo - Do NOT share via email or unsecured channels
echo - You will need these to unlock drives on new machines
echo.
pause
goto MENU

:EXPORT_KEYS
cls
echo.
echo [EXPORT BITLOCKER KEYS TO FILE]
echo ================================================================================
echo.

set output_file=%~dp0BitLockerKeys_%COMPUTERNAME%_%date:~-4%%date:~-10,2%%date:~-7,2%.txt
set output_file=%output_file: =0%

echo Keys will be saved to:
echo   %output_file%
echo.
echo WARNING: This file will contain sensitive recovery keys!
echo          Store it securely and delete after transferring to secure storage.
echo.
set /p confirm="Proceed with export? (Y/N): "

if /i not "%confirm%"=="Y" (
    echo Cancelled.
    timeout /t 2 >nul
    goto MENU
)

echo.
echo Exporting BitLocker keys...
echo.

powershell -ExecutionPolicy Bypass -Command "& { $output = '%output_file%'; 'BITLOCKER RECOVERY KEYS' | Out-File -FilePath $output -Encoding UTF8; 'Computer: %COMPUTERNAME%' | Out-File -FilePath $output -Append -Encoding UTF8; 'Export Date: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | Out-File -FilePath $output -Append -Encoding UTF8; '=' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; $drives = Get-BitLockerVolume; if ($drives) { foreach ($drive in $drives) { '' | Out-File -FilePath $output -Append -Encoding UTF8; 'DRIVE: ' + $drive.MountPoint | Out-File -FilePath $output -Append -Encoding UTF8; '-' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; 'Volume Status: ' + $drive.VolumeStatus | Out-File -FilePath $output -Append -Encoding UTF8; 'Encryption: ' + $drive.EncryptionPercentage + '%%' | Out-File -FilePath $output -Append -Encoding UTF8; 'Protection Status: ' + $drive.ProtectionStatus | Out-File -FilePath $output -Append -Encoding UTF8; 'Encryption Method: ' + $drive.EncryptionMethod | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; if ($drive.KeyProtector) { $recoveryKeys = $drive.KeyProtector | Where-Object { $_.KeyProtectorType -eq 'RecoveryPassword' }; if ($recoveryKeys) { 'RECOVERY KEYS:' | Out-File -FilePath $output -Append -Encoding UTF8; foreach ($key in $recoveryKeys) { '  Key ID: ' + $key.KeyProtectorId | Out-File -FilePath $output -Append -Encoding UTF8; '  Recovery Password: ' + $key.RecoveryPassword | Out-File -FilePath $output -Append -Encoding UTF8; '' | Out-File -FilePath $output -Append -Encoding UTF8; } } else { '  No recovery passwords configured' | Out-File -FilePath $output -Append -Encoding UTF8; } } else { '  No key protectors found' | Out-File -FilePath $output -Append -Encoding UTF8; } '=' * 80 | Out-File -FilePath $output -Append -Encoding UTF8; } } else { 'No BitLocker volumes found on this system' | Out-File -FilePath $output -Append -Encoding UTF8; } '' | Out-File -FilePath $output -Append -Encoding UTF8; 'SECURITY NOTICE:' | Out-File -FilePath $output -Append -Encoding UTF8; '- Store this file in a secure location (password manager, encrypted drive)' | Out-File -FilePath $output -Append -Encoding UTF8; '- Do NOT email or share via unsecured channels' | Out-File -FilePath $output -Append -Encoding UTF8; '- Delete this file after securely storing the keys elsewhere' | Out-File -FilePath $output -Append -Encoding UTF8; Write-Host '[SUCCESS] Keys exported successfully' -ForegroundColor Green; }"

echo.
echo ================================================================================
echo [SUCCESS] BitLocker keys exported!
echo ================================================================================
echo.
echo File location: %output_file%
echo.
set /p open_file="Open file now? (Y/N): "

if /i "%open_file%"=="Y" (
    notepad "%output_file%"
)

echo.
echo IMPORTANT NEXT STEPS:
echo 1. Copy this file to secure storage (password manager, encrypted drive)
echo 2. Verify you can access the keys from secure storage
echo 3. DELETE this file from the USB drive
echo.
pause
goto MENU

:SPECIFIC_DRIVE
cls
echo.
echo [BITLOCKER KEYS - SPECIFIC DRIVE]
echo ================================================================================
echo.
echo Available drives:
echo.

powershell -ExecutionPolicy Bypass -Command "Get-BitLockerVolume | ForEach-Object { Write-Host $_.MountPoint }"

echo.
set /p drive_letter="Enter drive letter (e.g., C:): "

if "%drive_letter%"=="" goto MENU

echo.
echo Retrieving BitLocker information for %drive_letter%...
echo.

powershell -ExecutionPolicy Bypass -Command "& { $drive = Get-BitLockerVolume -MountPoint '%drive_letter%'; if ($drive) { Write-Host ''; Write-Host 'Drive:' $drive.MountPoint -ForegroundColor Cyan; Write-Host 'Volume Status:' $drive.VolumeStatus; Write-Host 'Encryption:' $drive.EncryptionPercentage'%%'; Write-Host 'Protection Status:' $drive.ProtectionStatus; Write-Host 'Encryption Method:' $drive.EncryptionMethod; Write-Host ''; if ($drive.KeyProtector) { $recoveryKeys = $drive.KeyProtector | Where-Object { $_.KeyProtectorType -eq 'RecoveryPassword' }; if ($recoveryKeys) { Write-Host 'RECOVERY KEYS:' -ForegroundColor Yellow; foreach ($key in $recoveryKeys) { Write-Host '  Key ID:' $key.KeyProtectorId -ForegroundColor Gray; Write-Host '  Recovery Password:' $key.RecoveryPassword -ForegroundColor Green; Write-Host ''; } } else { Write-Host 'No recovery passwords configured for this drive' -ForegroundColor Red; } } else { Write-Host 'No key protectors found' -ForegroundColor Red; } } else { Write-Host 'Drive not found or not BitLocker protected' -ForegroundColor Red; } }"

echo.
pause
goto MENU

:CHECK_STATUS
cls
echo.
echo [BITLOCKER STATUS - ALL DRIVES]
echo ================================================================================
echo.

powershell -ExecutionPolicy Bypass -Command "& { $drives = Get-BitLockerVolume; if ($drives) { Write-Host ''; $drives | Format-Table -Property MountPoint, VolumeStatus, EncryptionPercentage, ProtectionStatus -AutoSize; Write-Host ''; Write-Host 'Legend:' -ForegroundColor Cyan; Write-Host '  FullyEncrypted = Drive is protected'; Write-Host '  FullyDecrypted = Drive is NOT protected'; Write-Host '  EncryptionInProgress = Currently encrypting'; Write-Host ''; } else { Write-Host 'No BitLocker volumes found' -ForegroundColor Red; } }"

echo.
pause
goto MENU

:INSTRUCTIONS
cls
echo.
echo [DRIVE TRANSFER INSTRUCTIONS]
echo ================================================================================
echo.
echo HOW TO TRANSFER A BITLOCKER-ENCRYPTED DRIVE TO ANOTHER MACHINE
echo ================================================================================
echo.
echo SCENARIO 1: Moving Drive to New Computer
echo -----------------------------------------
echo.
echo 1. BEFORE REMOVING DRIVE:
echo    - Run this utility and export BitLocker keys (Option 2)
echo    - Store keys in secure location (password manager recommended)
echo    - Note the drive letter and computer name
echo.
echo 2. PHYSICAL TRANSFER:
echo    - Shut down source computer completely
echo    - Remove drive and install in target computer
echo    - Boot target computer
echo.
echo 3. ON TARGET COMPUTER:
echo    - Drive will appear but be locked (inaccessible)
echo    - You will be prompted for BitLocker recovery key
echo    - Enter the 48-digit recovery key from your export
echo    - Format: XXXXXX-XXXXXX-XXXXXX-XXXXXX-XXXXXX-XXXXXX-XXXXXX-XXXXXX
echo.
echo 4. UNLOCK THE DRIVE:
echo    Option A - Via Prompt:
echo      - When Windows prompts, enter recovery key
echo      - Check "Automatically unlock this drive" for future
echo.
echo    Option B - Via Command Line (as Administrator):
echo      manage-bde -unlock E: -RecoveryPassword XXXXXX-XXXXXX-...
echo.
echo    Option C - Via GUI:
echo      - Right-click drive in Explorer
echo      - Select "Unlock Drive"
echo      - Enter recovery key
echo.
echo ================================================================================
echo.
echo SCENARIO 2: Replacing Computer (Keeping Drive)
echo -----------------------------------------------
echo.
echo 1. Before wiping old computer:
echo    - Export BitLocker keys from this utility
echo    - Suspend BitLocker protection:
echo      manage-bde -protectors -disable C: -RebootCount 0
echo.
echo 2. After installing drive in new computer:
echo    - Follow steps from Scenario 1, step 3-4
echo.
echo ================================================================================
echo.
echo SCENARIO 3: USB Drive Transfer
echo -------------------------------
echo.
echo 1. Unlock USB drive on source computer normally
echo.
echo 2. Export BitLocker keys for the USB drive
echo.
echo 3. On target computer:
echo    - Plug in USB drive
echo    - Enter recovery key when prompted
echo    - Check "Automatically unlock" if this is a trusted computer
echo.
echo ================================================================================
echo.
echo IMPORTANT NOTES:
echo ----------------
echo.
echo - Recovery keys are 48 digits in 8 groups of 6
echo - Keys are case-insensitive
echo - Dashes are required when entering manually
echo - Keep keys secure - anyone with the key can unlock the drive
echo - After successful unlock, Windows will remember the drive
echo - For permanent access, consider re-encrypting with new key on target
echo.
echo COMMAND REFERENCE:
echo ------------------
echo.
echo Check BitLocker status:
echo   manage-bde -status
echo.
echo Unlock drive with recovery key:
echo   manage-bde -unlock E: -RecoveryPassword 123456-...
echo.
echo View recovery key for drive:
echo   manage-bde -protectors -get C:
echo.
echo Suspend BitLocker (allows drive to boot unlocked once):
echo   manage-bde -protectors -disable C: -RebootCount 1
echo.
echo ================================================================================
pause
goto MENU

:QUIT
exit /b 0
