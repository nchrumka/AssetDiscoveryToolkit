# Asset Discovery Toolkit - Troubleshooting Guide

## Common Issues and Solutions

### 1. "The argument to the -File parameter does not exist"

**Symptoms:**
- Error message: "The argument '.\modules\SystemInfo.ps1' to the -File parameter does not exist"
- Modules not running when selected from menu

**Causes:**
- Incomplete extraction of toolkit files
- Toolkit files not in the correct location
- Running from the wrong directory

**Solutions:**

**Solution A: Run Diagnostic**
```
1. Double-click: Diagnostic.bat
2. Review the output
3. Check which modules are missing
4. Re-extract the complete toolkit if needed
```

**Solution B: Verify File Structure**
The toolkit folder should look like this:
```
AssetDiscoveryToolkit/
├── AssetToolkit.bat          ← Main launcher
├── Diagnostic.bat            ← Diagnostic tool
├── modules/                  ← Must have this folder
│   ├── SystemInfo.ps1
│   ├── NetworkInfo.ps1
│   ├── SoftwareInfo.ps1
│   ├── SecurityInfo.ps1
│   ├── UserInfo.ps1
│   └── RemoteCollector.ps1
├── config/
└── output/
```

**Solution C: Re-extract Toolkit**
```
1. Delete the current AssetDiscoveryToolkit folder
2. Re-extract from the ZIP file
3. Ensure "Extract All" includes ALL subfolders
4. Run Diagnostic.bat to verify
```

**Solution D: Check Extraction Method**
If using Windows built-in extraction:
```
1. Right-click the ZIP file
2. Select "Extract All..."
3. Choose destination
4. IMPORTANT: Check "Show extracted files when complete"
5. Navigate to AssetDiscoveryToolkit folder
6. Verify modules folder exists
```

---

### 2. PowerShell Execution Policy Errors

**Symptoms:**
- "Execution of scripts is disabled on this system"
- Scripts won't run

**Solution:**
The toolkit uses `-ExecutionPolicy Bypass` which should work on all systems. If you still get errors:

```powershell
# Check current policy
Get-ExecutionPolicy

# If needed, run as Administrator:
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

---

### 3. "Access Denied" Errors

**Symptoms:**
- Cannot retrieve BitLocker keys
- Some security features don't work
- Certificate errors

**Solution:**
Run as Administrator:
```
1. Right-click AssetToolkit.bat
2. Select "Run as administrator"
3. Click "Yes" on UAC prompt
```

---

### 4. No Output Files Generated

**Symptoms:**
- Module runs but no files created
- Output folder empty

**Solutions:**

**Check Permissions:**
```
1. Run Diagnostic.bat
2. Look for "Write Permission Test" section
3. If failed, check USB drive or folder permissions
```

**Check Disk Space:**
```
1. Ensure at least 100MB free space
2. If on USB, try a different USB drive
3. Or change output location in config
```

**Check Logs:**
```
1. Navigate to logs\ folder
2. Open most recent log file
3. Look for ERROR messages
4. Log files named: [Module]-[Date].log
```

---

### 5. Modules Not Appearing in Menu

**Symptoms:**
- Custom Module Runner shows no modules
- Menu options don't work

**Solution:**
```
1. Run Diagnostic.bat
2. Check module count (should be 6)
3. Verify all .ps1 files are in modules\ folder
4. Re-extract toolkit if files missing
```

---

### 6. Remote Collection Fails

**Symptoms:**
- Cannot connect to remote computers
- WinRM errors
- Authentication failures

**Prerequisites:**
On remote computers, WinRM must be enabled:
```powershell
# Run on REMOTE computer as Administrator:
Enable-PSRemoting -Force

# Verify WinRM is running:
Get-Service WinRM
```

**Test Connectivity:**
```powershell
# From your computer:
Test-WSMan -ComputerName REMOTEPC

# Test basic connectivity:
Test-Connection -ComputerName REMOTEPC
```

**Common Remote Issues:**
- Firewall blocking WinRM (port 5985/5986)
- Credentials not accepted
- TrustedHosts not configured (for non-domain)
- WinRM not enabled on target

---

### 7. Slow Performance

**Normal Execution Times:**
- System Info: 30 seconds
- Network Info: 20 seconds
- Software Info: 1-3 minutes (depends on # of apps)
- Security Info: 30 seconds
- User Info: 15 seconds
- Comprehensive: 2-5 minutes

**If Slower Than Expected:**
- Close other applications
- Check if antivirus is scanning toolkit
- USB 2.0 drives are slower - use USB 3.0
- Some old systems may take longer

---

### 8. Missing Data in Reports

**Symptoms:**
- BitLocker keys not showing
- WiFi passwords not collected
- Some certificates missing

**Explanation:**
Different features require different privilege levels:

**Standard User Can Collect:**
- ✓ Hardware information
- ✓ Basic network info
- ✓ Software list
- ✓ User profiles
- ✓ User certificates

**Administrator Required For:**
- ✗ BitLocker recovery keys
- ✗ WiFi passwords
- ✗ System certificates
- ✗ TPM detailed info
- ✗ Full security audit

**Solution:** Run as Administrator for complete data

---

### 9. HTML Reports Not Opening

**Symptoms:**
- HTML files won't open
- Browser shows error
- No default program

**Solution:**
```
1. Right-click the HTML file
2. Choose "Open with"
3. Select your web browser (Chrome, Edge, Firefox)
4. Check "Always use this app"
5. Click OK
```

---

### 10. JSON/CSV Files Look Wrong

**Symptoms:**
- JSON opens in Notepad with weird formatting
- CSV not aligned in Notepad

**Explanation:**
This is normal! Use the proper applications:

**For JSON:**
- Use web browser for easy viewing
- Or any text editor (Notepad++, VS Code)
- Or import into database/application

**For CSV:**
- Open with Excel
- Or import into spreadsheet
- Format preserves data structure

---

## Quick Diagnostic Checklist

Run through this checklist if having issues:

- [ ] Run Diagnostic.bat and review results
- [ ] Verify all 6 modules exist in modules\ folder
- [ ] Check PowerShell is available (Win+R, type: powershell)
- [ ] Ensure 100MB+ free space
- [ ] Try running as Administrator
- [ ] Check logs\ folder for error details
- [ ] Re-extract toolkit if files missing
- [ ] Test with System Info module first (simplest)

---

## Getting Detailed Error Information

### View Log Files
```batch
# Navigate to logs folder
cd logs

# View most recent log
type SystemInfo-[Today's Date].log

# Or open in Notepad
notepad SystemInfo-[Today's Date].log
```

### Run Module Manually with Verbose
```powershell
# Open PowerShell in toolkit directory
cd AssetDiscoveryToolkit

# Run module with full error details
.\modules\SystemInfo.ps1 -Verbose
```

### Check PowerShell Version
```powershell
$PSVersionTable.PSVersion
# Should be 5.1 or higher
```

---

## Still Having Issues?

### Before Contacting Support:

1. **Run Diagnostic.bat** and save output
2. **Check logs** folder for recent logs
3. **Note exact error message**
4. **Document steps to reproduce**
5. **Verify toolkit version** (check README.md)

### Collect This Information:
- Windows version (Win+R → winver)
- PowerShell version (see above)
- Administrator or Standard User?
- Exact error message
- Which module/feature failing
- Diagnostic.bat output
- Recent log files

### Contact:
- Michigan Medicine HITS
- Device Lifecycle Management team
- Internal ticketing system

---

## Advanced Troubleshooting

### Manual Module Test
```powershell
# Navigate to toolkit directory
cd C:\Path\To\AssetDiscoveryToolkit

# Test module directly
PowerShell -ExecutionPolicy Bypass -File "modules\SystemInfo.ps1"

# With output path
PowerShell -ExecutionPolicy Bypass -File "modules\SystemInfo.ps1" -OutputPath "C:\Temp"

# Silent mode
PowerShell -ExecutionPolicy Bypass -File "modules\SystemInfo.ps1" -Silent
```

### Verify PowerShell Functions
```powershell
# Test basic PowerShell functionality
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Manufacturer, Model

# Test network cmdlets
Get-NetAdapter | Select-Object Name, Status, MacAddress

# Test software query
Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | 
    Where-Object { $_.DisplayName } | 
    Select-Object -First 5 DisplayName, DisplayVersion
```

### Check File Permissions
```batch
# Check if you can write to output
echo test > output\test.txt

# Verify
dir output\test.txt

# Clean up
del output\test.txt
```

---

## Known Limitations

1. **Remote Collection** requires WinRM configuration on target systems
2. **BitLocker Keys** absolutely require Administrator privileges
3. **WiFi Passwords** require Administrator privileges
4. **Some security features** may be restricted by Group Policy
5. **Public IP detection** requires internet connectivity
6. **Large software inventories** (500+ apps) may take several minutes

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**For:** Michigan Medicine HITS - Device Lifecycle Management

---

**Quick Links:**
- [Main README](README.md)
- [Usage Guide](USAGE_GUIDE.md)
- [Setup Guide](SETUP_GUIDE.md)
- [Quick Reference](docs/QUICK_REFERENCE.md)
