# Asset Discovery Toolkit - Usage Guide

## Table of Contents
1. [Getting Started](#getting-started)
2. [Running Collections](#running-collections)
3. [Understanding Output](#understanding-output)
4. [Remote Collection](#remote-collection)
5. [Creating Custom Modules](#creating-custom-modules)
6. [Troubleshooting](#troubleshooting)
7. [Best Practices](#best-practices)

---

## Getting Started

### Initial Setup

1. **Insert USB Drive** into target Windows computer
2. **Navigate** to the drive (e.g., E:\, F:\)
3. **Double-click** `AssetToolkit.bat` to launch

### First Run Checklist

- [ ] Verify PowerShell is available (included in Windows 10/11)
- [ ] Check execution context (Standard User vs Administrator)
- [ ] Ensure 100MB+ free space on USB drive
- [ ] Review `README.md` for system requirements

### Permission Levels

**Standard User Mode:**
- System information (hardware, OS)
- Network configuration (basic)
- Software inventory
- User profiles
- Certificates (user store only)

**Administrator Mode (Elevated):**
- BitLocker recovery keys
- TPM information
- WiFi passwords
- System certificates
- Security policies
- Full network diagnostic data

---

## Running Collections

### Quick Collection (Single Module)

1. Launch `AssetToolkit.bat`
2. Select module number (1-5)
3. Wait for completion
4. Files auto-saved to `output/` folder

### Comprehensive System Audit

1. Select option **[7]** from main menu
2. Confirm comprehensive scan
3. All modules run sequentially
4. Combined HTML report generated

### Example Workflow - Pre-Imaging

**Objective:** Collect system info before reimaging

```
1. Launch toolkit
2. Run option [7] - Comprehensive Scan
3. Verify all data collected
4. Copy output folder to network share
5. Proceed with imaging
6. Use collected data for post-imaging verification
```

### Example Workflow - Asset Inventory

**Objective:** Quarterly hardware inventory

```
1. Launch toolkit with admin rights
2. Run option [1] - System Information
3. Export to CSV for database import
4. Review serial numbers and asset tags
5. Update asset management system
```

---

## Understanding Output

### File Naming Convention

```
[Module]-[ComputerName]-[YYYYMMDD]-[HHMMSS].[ext]

Example:
SystemInfo-DESKTOP-ABC123-20260131-143022.json
```

### Output Formats

#### JSON (*.json)
- **Use:** Database import, API integration
- **Location:** `output/json/`
- **Best For:** Automated processing, ServiceNow, ticketing systems

```json
{
  "ComputerName": "DESKTOP-ABC123",
  "Manufacturer": "Dell Inc.",
  "Model": "Latitude 7420",
  "SerialNumber": "ABCD1234"
}
```

#### CSV (*.csv)
- **Use:** Excel, spreadsheet analysis
- **Location:** `output/csv/`
- **Best For:** Bulk reporting, data analysis, inventory lists

```csv
ComputerName,Manufacturer,Model,SerialNumber
DESKTOP-ABC123,Dell Inc.,Latitude 7420,ABCD1234
```

#### XML (*.xml)
- **Use:** Enterprise integration, PowerShell re-import
- **Location:** `output/xml/`
- **Best For:** System Center, SCCM, PowerShell workflows

#### HTML (*.html)
- **Use:** Human-readable reports
- **Location:** `output/reports/`
- **Best For:** Documentation, sharing with non-technical staff

### Importing Data

**Into Excel:**
1. Open Excel
2. Data → From Text/CSV
3. Select CSV file from `output/csv/`
4. Import with headers

**Into Database:**
```powershell
# Example: Import JSON to database
$data = Get-Content "output/json/SystemInfo-*.json" | ConvertFrom-Json
# Process $data into database
```

**Into ServiceNow:**
1. Export to JSON
2. Use ServiceNow Import Set
3. Map fields to CI table

---

## Remote Collection

### Prerequisites

**On Remote Computers:**
```powershell
# Enable WinRM (run as Administrator)
Enable-PSRemoting -Force

# Verify WinRM is running
Get-Service WinRM
```

**On Source Computer:**
- Network connectivity to targets
- Appropriate credentials
- TrustedHosts configured (if not domain-joined)

### Running Remote Collection

1. Launch toolkit
2. Select **[6] Remote System Collector**
3. Choose module to run
4. Enter computer names (comma-separated)
5. Provide credentials if needed
6. Results saved to `output/remote/[ComputerName]/`

### Batch Remote Collection

**Option 1: Interactive**
- Use menu option [6]
- Enter multiple computer names: `PC001, PC002, PC003`

**Option 2: Script with Computer List**
```powershell
$computers = Get-Content "computer-list.txt"
foreach ($computer in $computers) {
    .\modules\RemoteCollector.ps1 -ComputerName $computer -Module SystemInfo
}
```

### Remote Collection Best Practices

- Test with single computer first
- Use service accounts for automation
- Schedule during low-usage hours
- Monitor network bandwidth
- Save credentials securely (Windows Credential Manager)

---

## Creating Custom Modules

### Module Template

A template is provided: `modules/_ModuleTemplate.ps1`

### Module Requirements

1. **Parameter Block** - Support Silent, OutputFormat, OutputPath
2. **Write-Log Function** - Consistent logging
3. **Data Collection Function** - Main logic
4. **Export Functions** - JSON, CSV, XML, HTML
5. **Error Handling** - Try-catch blocks
6. **Metadata** - Collection timestamp, version, computer name

### Creating a New Module

**Step 1: Copy Template**
```powershell
Copy-Item modules\_ModuleTemplate.ps1 modules\MyCustomModule.ps1
```

**Step 2: Implement Collection Logic**
```powershell
function Get-MyCustomData {
    # Your data collection logic here
    return [PSCustomObject]@{
        CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        ComputerName = $env:COMPUTERNAME
        CustomField1 = "Value1"
        CustomField2 = "Value2"
    }
}
```

**Step 3: Test Module**
```powershell
.\modules\MyCustomModule.ps1 -OutputFormat JSON
```

**Step 4: Add to Menu** (optional)
- Edit `AssetToolkit.bat`
- Add menu option
- Call your module

### Example Custom Modules

**Printer Inventory:**
```powershell
function Get-PrinterInventory {
    Get-Printer | Select-Object Name, DriverName, PortName, Shared
}
```

**Display Information:**
```powershell
function Get-DisplayInfo {
    Get-CimInstance -ClassName WmiMonitorID -Namespace root\wmi
}
```

**USB Device History:**
```powershell
function Get-USBHistory {
    Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Enum\USB\*\*" | 
        Select-Object FriendlyName, Mfg, DeviceDesc
}
```

---

## Troubleshooting

### Common Issues

**Issue: "PowerShell not found"**
- **Solution:** PowerShell is built into Windows 10/11. Verify with: `powershell -version`

**Issue: "Execution policy error"**
- **Solution:** Toolkit uses `-ExecutionPolicy Bypass` automatically
- If issues persist: `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`

**Issue: "Access Denied" for BitLocker keys**
- **Solution:** Run as Administrator (right-click → Run as administrator)

**Issue: No output files generated**
- **Solution:** Check `logs/` folder for errors
- Verify write permissions on USB drive
- Ensure sufficient free space

**Issue: Remote collection fails**
- **Solution:** 
  1. Verify WinRM: `Test-WSMan -ComputerName TargetPC`
  2. Check firewall rules
  3. Confirm credentials
  4. Review `logs/RemoteCollector-*.log`

### Getting Detailed Logs

```powershell
# Run module with verbose output
.\modules\SystemInfo.ps1 -Verbose

# Check log files
Get-Content .\logs\SystemInfo-*.log | Select-Object -Last 50
```

### Diagnostic Commands

```powershell
# Check PowerShell version
$PSVersionTable

# Verify admin privileges
([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# Test module availability
Get-ChildItem .\modules\*.ps1

# Check output directory
Get-ChildItem .\output -Recurse
```

---

## Best Practices

### Data Security

1. **BitLocker Keys** - Store securely, consider encryption
2. **WiFi Passwords** - Disable in non-admin mode by default
3. **Sensitive Data** - Review output before sharing
4. **Credentials** - Never store in scripts or configs
5. **Audit Trail** - All operations logged

### Lifecycle Project Workflow

**Phase 1: Pre-Deployment**
```
1. Collect baseline (Comprehensive Scan)
2. Document BitLocker keys
3. Export software licenses
4. Save network configuration
```

**Phase 2: Deployment**
```
1. Use collected data for imaging
2. Verify hardware matches collected specs
3. Reference network settings for configuration
```

**Phase 3: Post-Deployment**
```
1. Run verification scan
2. Compare with baseline
3. Validate all hardware recognized
4. Confirm software installations
```

### Efficiency Tips

- **USB 3.0+** for faster data transfer
- **Comprehensive Scan** for complete audits
- **CSV Format** for quick Excel analysis
- **HTML Reports** for end-user communication
- **JSON Format** for automation integration

### Team Distribution

**Creating Team Packages:**
1. Copy entire `AssetDiscoveryToolkit` folder
2. Distribute via USB or network share
3. Include updated `README.md` with team-specific instructions
4. Pre-configure `config/settings.json` with team defaults

**Version Control:**
- Track toolkit version in each output file
- Update `AssetToolkit.bat` header with version
- Maintain changelog in `README.md`

---

## Support & Resources

**Internal Documentation:**
- `README.md` - Overview and quick start
- `USAGE_GUIDE.md` - This document
- `docs/` - Additional resources

**Logs:**
- `logs/` - All module execution logs
- Review for troubleshooting and audit trail

**Michigan Medicine HITS Support:**
- Device Lifecycle Management team
- Internal ticketing system
- Team knowledge base

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Maintained by:** Michigan Medicine HITS - Device Lifecycle Management
