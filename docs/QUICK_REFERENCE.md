# Asset Discovery Toolkit - Quick Reference

**One-page reference for common tasks**

---

## Launching the Toolkit

```
1. Insert USB or navigate to toolkit folder
2. Double-click: AssetToolkit.bat
3. (Optional) Right-click → Run as Administrator for full features
```

---

## Common Tasks

### Quick System Inventory
**Menu Option:** [1] System Information  
**Output:** Hardware specs, serial numbers, BIOS info  
**Admin Required:** No  
**Time:** ~30 seconds

### Network Documentation
**Menu Option:** [2] Network Information  
**Output:** IP addresses, MAC, DNS, WiFi profiles  
**Admin Required:** For WiFi passwords  
**Time:** ~20 seconds

### Pre-Imaging Backup
**Menu Option:** [7] Comprehensive Scan  
**Output:** Complete system profile (all modules)  
**Admin Required:** Recommended  
**Time:** 2-5 minutes

### BitLocker Key Retrieval
**Menu Option:** [4] Security Information  
**Output:** BitLocker recovery keys, TPM status  
**Admin Required:** YES (required)  
**Time:** ~30 seconds

### Software License Audit
**Menu Option:** [3] Software Inventory  
**Output:** Installed apps, licenses, updates  
**Admin Required:** No  
**Time:** 1-3 minutes

---

## File Locations

| Data Type | Location | Use For |
|-----------|----------|---------|
| JSON | output/json/ | Database import |
| CSV | output/csv/ | Excel analysis |
| HTML Reports | output/reports/ | Sharing with users |
| Logs | logs/ | Troubleshooting |

---

## Output File Names

Format: `[Module]-[ComputerName]-[Date]-[Time].[ext]`

Example: `SystemInfo-LAPTOP-ABC-20260131-143022.json`

---

## Permission Requirements

| Feature | Standard User | Administrator |
|---------|---------------|---------------|
| Hardware Info | ✓ | ✓ |
| Network Info | ✓ (basic) | ✓ (full) |
| Software List | ✓ | ✓ |
| BitLocker Keys | ✗ | ✓ |
| WiFi Passwords | ✗ | ✓ |
| TPM Info | Partial | ✓ |
| Certificates | User only | System-wide |

---

## Quick Troubleshooting

**Problem:** No output files  
**Solution:** Check logs/ folder, verify USB write permissions

**Problem:** "Access Denied" errors  
**Solution:** Run as Administrator

**Problem:** Missing data in reports  
**Solution:** Requires admin privileges - re-run elevated

**Problem:** Slow execution  
**Solution:** Normal for comprehensive scans on older systems

---

## Remote Collection Quick Start

```
1. Menu → [6] Remote System Collector
2. Select module to run
3. Enter computer names: PC001, PC002, PC003
4. Provide credentials if prompted
5. Wait for completion
6. Results in: output/remote/[ComputerName]/
```

**Prerequisites:**
- WinRM enabled on target computers
- Network access to targets
- Appropriate credentials

---

## Creating Custom Modules

```
1. Copy: modules\_ModuleTemplate.ps1
2. Rename to: modules\YourModule.ps1
3. Edit data collection function
4. Test: .\modules\YourModule.ps1
5. Use via menu option [8]
```

---

## Common PowerShell Commands

**Test Module:**
```powershell
.\modules\SystemInfo.ps1 -OutputFormat JSON
```

**Silent Mode:**
```powershell
.\modules\NetworkInfo.ps1 -Silent
```

**Custom Output Path:**
```powershell
.\modules\SoftwareInfo.ps1 -OutputPath "C:\Reports"
```

**View Logs:**
```powershell
Get-Content .\logs\SystemInfo-*.log -Tail 20
```

---

## Best Practices Checklist

- [ ] Run as Administrator for complete data
- [ ] Test on one system before bulk deployment
- [ ] Review collected data before sharing
- [ ] Store BitLocker keys securely
- [ ] Clean up old log files periodically
- [ ] Back up output folder regularly
- [ ] Document custom modules
- [ ] Keep toolkit updated

---

## Data Export Guide

**To Excel:**
1. Open Excel
2. Data → From Text/CSV
3. Select file from output/csv/
4. Import

**To ServiceNow:**
1. Export as JSON
2. Use Import Set
3. Map fields to CI table

**To Database:**
```powershell
$data = Get-Content "output/json/*.json" | ConvertFrom-Json
# Process into your database
```

---

## Emergency Procedures

**Lost BitLocker Key:**
1. Check output/reports/ for Security reports
2. Search output/json/ for SecurityInfo files
3. Review logs/SecurityInfo-*.log for access audit

**System Won't Boot:**
1. Locate pre-imaging comprehensive scan
2. Reference BitLocker keys from Security module
3. Use serial number from System module for support ticket

---

## Module Execution Times

| Module | Typical Duration |
|--------|-----------------|
| System Info | 30 sec |
| Network Info | 20 sec |
| Software Info | 1-3 min |
| Security Info | 30 sec |
| User Info | 15 sec |
| Comprehensive | 2-5 min |

*Times vary based on system configuration*

---

## Contact & Support

**Team:** Michigan Medicine HITS - Device Lifecycle Management  
**Documentation:** README.md, USAGE_GUIDE.md  
**Logs:** logs/ directory  
**Internal Support:** Via ticketing system

---

## Version Information

**Toolkit Version:** 1.0.0  
**Release Date:** January 2026  
**Last Updated:** January 2026

---

**Print this page for quick reference in the field!**
