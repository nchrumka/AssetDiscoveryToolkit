# Asset Discovery Toolkit - Complete Setup Guide

## 🎯 Quick Start (For Immediate Use)

### Option 1: USB Drive Deployment (Recommended for Field Use)
```
1. Copy entire "AssetDiscoveryToolkit" folder to USB drive root
2. Insert USB into target Windows computer
3. Navigate to USB drive (e.g., E:\AssetDiscoveryToolkit\)
4. Double-click "AssetToolkit.bat"
5. Select module and collect data
```

### Option 2: Local Installation
```
1. Copy "AssetDiscoveryToolkit" folder to: C:\Tools\
2. Navigate to C:\Tools\AssetDiscoveryToolkit\
3. Run "VerifyInstallation.bat" to test
4. Launch "AssetToolkit.bat" to use
```

### Option 3: Network Share Deployment
```
1. Copy to network share: \\server\share\AssetToolkit\
2. Grant team read access
3. Users can run directly or copy locally
```

---

## 📁 Complete Toolkit Structure

```
AssetDiscoveryToolkit/
├── AssetToolkit.bat              ⭐ MAIN LAUNCHER - Start here
├── VerifyInstallation.bat        🔍 Verification script
├── PackageDistribution.ps1       📦 Team distribution tool
│
├── README.md                     📘 Overview and features
├── USAGE_GUIDE.md                📗 Detailed instructions
├── LICENSE.md                    📄 License information
├── CHANGELOG.md                  📝 Version history
│
├── modules/                      🔧 Collection modules
│   ├── SystemInfo.ps1           - Hardware & OS info
│   ├── NetworkInfo.ps1          - Network configuration
│   ├── SoftwareInfo.ps1         - Software inventory
│   ├── SecurityInfo.ps1         - Security & BitLocker
│   ├── UserInfo.ps1             - User accounts
│   ├── RemoteCollector.ps1      - Remote collection
│   └── _ModuleTemplate.ps1      - Template for custom modules
│
├── config/                       ⚙️ Configuration
│   └── settings.json            - Toolkit settings
│
├── output/                       💾 Data output (auto-created)
│   ├── json/                    - JSON format
│   ├── csv/                     - CSV format
│   ├── xml/                     - XML format
│   └── reports/                 - HTML reports
│
├── logs/                         📊 Execution logs (auto-created)
├── docs/                         📚 Additional documentation
│   └── QUICK_REFERENCE.md       - Quick reference card
└── templates/                    📋 Report templates
```

---

## 🚀 First Time Setup

### Step 1: Verify Installation

```batch
1. Open toolkit folder
2. Double-click: VerifyInstallation.bat
3. Review results - all checks should pass
4. If errors found, ensure all files extracted correctly
```

### Step 2: Test Collection

```batch
1. Launch: AssetToolkit.bat
2. Select: [1] System Information
3. Wait for completion (~30 seconds)
4. Check output folder for generated files
5. Open HTML report to verify data
```

### Step 3: Configure Settings (Optional)

```batch
1. Edit: config\settings.json
2. Customize:
   - Output formats
   - Logging level
   - Module preferences
3. Save changes
```

---

## 💼 Use Cases & Workflows

### Scenario 1: Device Lifecycle Replacement Project

**Objective:** Collect complete system profile before imaging

```
Pre-Imaging:
1. Run as Administrator
2. Select [7] Comprehensive Scan
3. Save outputs to network share
4. Document BitLocker recovery keys

During Imaging:
1. Reference serial number for device identification
2. Use network info for configuration
3. Compare hardware specs

Post-Imaging:
1. Run verification scan
2. Compare with baseline
3. Validate all hardware recognized
```

### Scenario 2: Quarterly Asset Inventory

**Objective:** Update asset management database

```
1. Run [1] System Information on all devices
2. Export to CSV format
3. Import into asset management system
4. Update serial numbers, models, specs
5. Flag any discrepancies
```

### Scenario 3: BitLocker Key Backup

**Objective:** Safely store BitLocker recovery keys

```
1. Run as Administrator (required)
2. Select [4] Security Information
3. Review JSON output for recovery keys
4. Store securely in approved key management system
5. Document in asset records
```

### Scenario 4: Network Documentation

**Objective:** Document network configuration

```
1. Run [2] Network Information
2. Capture IP, MAC, DNS settings
3. Export to HTML for readable report
4. Include in device documentation
5. Reference during troubleshooting
```

### Scenario 5: Software License Audit

**Objective:** Inventory installed software and licenses

```
1. Run [3] Software Inventory
2. Export to CSV for analysis
3. Identify unlicensed software
4. Plan license procurement
5. Generate compliance report
```

### Scenario 6: Remote Fleet Assessment

**Objective:** Collect data from multiple computers remotely

```
1. Ensure WinRM enabled on targets
2. Select [6] Remote System Collector
3. Choose module (or comprehensive)
4. Enter computer names
5. Provide credentials
6. Results auto-organized by computer
```

---

## 🛠️ Advanced Configuration

### Custom Module Development

**Create a new data collection module:**

```powershell
# 1. Copy template
Copy-Item modules\_ModuleTemplate.ps1 modules\MyModule.ps1

# 2. Edit collection function
# Implement Get-MyCustomInformation function

# 3. Test
.\modules\MyModule.ps1 -OutputFormat JSON

# 4. Integrate into menu (optional)
# Edit AssetToolkit.bat to add menu option
```

**Example Custom Modules:**

```powershell
# Printer Inventory Module
function Get-PrinterInventory {
    Get-Printer | Select-Object Name, DriverName, PortName, Shared
}

# Display Information Module
function Get-DisplayInfo {
    Get-CimInstance WmiMonitorID -Namespace root\wmi
}

# USB Device History Module
function Get-USBHistory {
    Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Enum\USB\*\*" |
        Select-Object FriendlyName, Mfg
}
```

### Team Distribution

**Create custom package for your team:**

```powershell
# Full package with all modules
.\PackageDistribution.ps1 -PackageType Full

# Minimal package (essential modules only)
.\PackageDistribution.ps1 -PackageType Minimal

# Custom package (specific modules)
.\PackageDistribution.ps1 -PackageType Custom -IncludeModules @('SystemInfo','NetworkInfo')

# With team customization
.\PackageDistribution.ps1 -PackageType Full -TeamName "Desktop Support Team"
```

### Integration with Existing Systems

**ServiceNow Integration Example:**

```powershell
# Export system data
$data = Get-Content "output\json\SystemInfo-*.json" | ConvertFrom-Json

# Map to ServiceNow fields
$ciData = @{
    name = $data.ComputerName
    serial_number = $data.SerialNumber
    model_id = $data.Model
    manufacturer = $data.Manufacturer
}

# Import to ServiceNow (using API)
Invoke-RestMethod -Uri $serviceNowAPI -Method Post -Body ($ciData | ConvertTo-Json)
```

**Database Import Example:**

```powershell
# Import CSV to SQL Server
$csvData = Import-Csv "output\csv\SystemInfo-*.csv"

foreach ($row in $csvData) {
    $query = "INSERT INTO Assets (ComputerName, Manufacturer, Model, SerialNumber) 
              VALUES ('$($row.ComputerName)', '$($row.Manufacturer)', 
                      '$($row.Model)', '$($row.SerialNumber)')"
    Invoke-Sqlcmd -Query $query -ServerInstance "YourServer"
}
```

---

## 🔐 Security Best Practices

### Handling Sensitive Data

1. **BitLocker Keys**
   - Store in approved key management system
   - Encrypt output files if emailing
   - Delete from USB after secure backup
   - Audit access to key files

2. **WiFi Passwords**
   - Disable collection if not needed
   - Requires explicit admin launch
   - Review before sharing outputs
   - Follow institutional policies

3. **User Information**
   - Review profile paths for PII
   - Mask sensitive usernames if needed
   - Comply with privacy policies

### Access Control

```
Standard User Collections:
- Hardware inventory
- Basic network info
- Software lists
- User profiles

Administrator Collections:
- BitLocker keys
- WiFi passwords
- System certificates
- TPM information
- Full security audit
```

---

## 🐛 Troubleshooting Guide

### Common Issues and Solutions

**Issue: "PowerShell not found"**
```
Solution: PowerShell is built into Windows 10/11
Verify: Open CMD and type: powershell -version
```

**Issue: "Access Denied" errors**
```
Solution: Run as Administrator
1. Right-click AssetToolkit.bat
2. Choose "Run as administrator"
```

**Issue: No output files created**
```
Solution: Check permissions and space
1. Verify USB drive write access
2. Check available space (need 100MB+)
3. Review logs\ folder for errors
```

**Issue: Module hangs or slow**
```
Solution: Normal for comprehensive scans
- System Info: ~30 seconds
- Software Info: 1-3 minutes (many apps)
- Comprehensive: 2-5 minutes
If >10 minutes, press Ctrl+C and check logs
```

**Issue: Remote collection fails**
```
Solution: Verify WinRM and network
1. Test connectivity: Test-Connection COMPUTERNAME
2. Test WinRM: Test-WSMan COMPUTERNAME
3. Enable WinRM: Enable-PSRemoting -Force
4. Check credentials
```

### Getting Help

```
1. Review documentation:
   - README.md (overview)
   - USAGE_GUIDE.md (detailed instructions)
   - QUICK_REFERENCE.md (common tasks)

2. Check logs:
   - logs\[Module]-[Date].log
   - Contains detailed execution info

3. Test with verbose:
   .\modules\SystemInfo.ps1 -Verbose

4. Contact support:
   - Michigan Medicine HITS
   - Device Lifecycle Management
   - Internal ticketing system
```

---

## 📊 Output Format Guide

### JSON (For Automation)
```json
{
  "ComputerName": "DESKTOP-ABC",
  "Manufacturer": "Dell Inc.",
  "Model": "Latitude 7420",
  "SerialNumber": "ABC123",
  "TotalPhysicalMemory_GB": 16
}
```

**Best For:** Database import, API integration, automation

### CSV (For Spreadsheets)
```csv
ComputerName,Manufacturer,Model,SerialNumber,TotalMemory_GB
DESKTOP-ABC,Dell Inc.,Latitude 7420,ABC123,16
```

**Best For:** Excel analysis, bulk reporting, inventory lists

### HTML (For Reports)
Professional formatted reports with:
- Color-coded sections
- Sortable tables
- Print-friendly layout
- Michigan Medicine branding

**Best For:** Documentation, sharing with users, management reports

### XML (For Integration)
PowerShell-native format for:
- Re-importing into PowerShell
- Enterprise system integration
- SCCM/SCOM compatibility

---

## 📞 Support Resources

**Documentation:**
- README.md - Toolkit overview
- USAGE_GUIDE.md - Comprehensive guide
- QUICK_REFERENCE.md - Quick tasks
- CHANGELOG.md - Version history

**Internal Resources:**
- Michigan Medicine HITS knowledge base
- Device Lifecycle Management team
- Internal ticketing system
- Team training materials

**Logs and Debugging:**
- All operations logged to logs/ folder
- Daily log files per module
- Timestamped entries
- Error details and stack traces

---

## 🎓 Training Recommendations

**For End Users (15 minutes):**
1. Launch toolkit demo
2. Run System Info collection
3. Review HTML output
4. Q&A

**For Technical Staff (45 minutes):**
1. Toolkit overview and architecture
2. All modules demonstration
3. Remote collection setup
4. Custom module development
5. Troubleshooting
6. Hands-on practice

**For Administrators (90 minutes):**
1. Complete feature overview
2. Security considerations
3. BitLocker key management
4. Integration with existing systems
5. Team deployment strategies
6. Custom development workshop

---

## 📈 Metrics and Reporting

**Track toolkit usage:**
- Review logs for collection frequency
- Monitor output folder sizes
- Document issues and resolutions
- Gather user feedback

**Generate team reports:**
```powershell
# Count collections by module
Get-ChildItem logs\*.log | Group-Object {$_.Name.Split('-')[0]}

# Find latest collections
Get-ChildItem output\json -Recurse | Sort-Object LastWriteTime -Descending

# Analyze system specs across fleet
$allData = Get-ChildItem output\json\SystemInfo-*.json | 
    ForEach-Object { Get-Content $_ | ConvertFrom-Json }
$allData | Group-Object Manufacturer
```

---

## ✅ Deployment Checklist

**Initial Deployment:**
- [ ] Extract complete toolkit
- [ ] Run VerifyInstallation.bat
- [ ] Test on single system
- [ ] Review outputs for accuracy
- [ ] Configure settings.json
- [ ] Test all required modules
- [ ] Verify remote collection (if needed)
- [ ] Create team documentation

**Team Rollout:**
- [ ] Package with PackageDistribution.ps1
- [ ] Create team-specific documentation
- [ ] Conduct training sessions
- [ ] Distribute packages
- [ ] Provide support contacts
- [ ] Establish feedback mechanism
- [ ] Monitor adoption and usage

**Ongoing Maintenance:**
- [ ] Review logs periodically
- [ ] Clean old output files
- [ ] Update custom modules
- [ ] Share successful workflows
- [ ] Document lessons learned
- [ ] Track version updates

---

**Version:** 1.0.0  
**Release:** January 2026  
**Maintained by:** Michigan Medicine HITS - Device Lifecycle Management

**Ready to get started? Launch AssetToolkit.bat!** 🚀
