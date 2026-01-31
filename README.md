# Asset Discovery Toolkit (ADT)
## Professional IT Asset & Lifecycle Management Solution

**Version:** 1.0.0  
**Author:** Michigan Medicine HITS - Device Lifecycle Management  
**Last Updated:** January 2026

---

## Overview

The Asset Discovery Toolkit is a portable, modular solution designed for enterprise IT asset management, lifecycle operations, and system discovery. Built entirely on native Windows components, ADT requires no software installation and operates seamlessly on Windows 10/11 systems with both standard and administrative privileges.

## Key Features

- **Zero Installation Required** - Runs entirely from USB drive
- **Modular Architecture** - Easily extensible with new tools
- **Multi-Format Output** - JSON, CSV, XML, HTML reports
- **Dual Permission Model** - Functions available for both standard users and administrators
- **Remote Capability** - Collect data from remote systems (with appropriate credentials)
- **Professional Reporting** - Enterprise-ready output for databases and ticketing systems
- **Portable Packaging** - Complete toolkit can be distributed to team members

## Use Cases

- Device lifecycle replacement projects
- Asset inventory and auditing
- Pre-imaging system information collection
- Software license management
- BitLocker key retrieval
- Network discovery and mapping
- Certificate inventory
- User profile analysis
- Remote system assessment

## System Requirements

- **Operating System:** Windows 10 (1809+) or Windows 11
- **PowerShell:** Version 5.1 or higher (included in Windows)
- **Execution Policy:** Not required (uses bypass method)
- **Permissions:** Standard user (limited features) or Administrator (full features)
- **Storage:** Minimum 100MB free space on USB drive

## Quick Start

1. **Insert USB drive** into target Windows machine
2. **Run Launcher:** Double-click `AssetToolkit.bat`
3. **Select Tool:** Choose from the professional menu interface
4. **Review Output:** Results saved to `output` folder in multiple formats

## Project Structure

```
AssetDiscoveryToolkit/
├── AssetToolkit.bat          # Main launcher
├── README.md                 # This file
├── USAGE_GUIDE.md           # Detailed usage instructions
├── LICENSE.md               # Licensing information
├── modules/                 # Tool modules
│   ├── SystemInfo.ps1       # System specifications collector
│   ├── NetworkInfo.ps1      # Network discovery
│   ├── SoftwareInfo.ps1     # Software and license inventory
│   ├── SecurityInfo.ps1     # BitLocker, certificates, security
│   ├── UserInfo.ps1         # User profile information
│   ├── RemoteCollector.ps1  # Remote system data collection
│   └── _ModuleTemplate.ps1  # Template for new modules
├── config/                  # Configuration files
│   ├── settings.json        # Global settings
│   └── remote-targets.json  # Remote system definitions
├── output/                  # Data output directory
│   ├── json/               # JSON format outputs
│   ├── csv/                # CSV format outputs
│   ├── xml/                # XML format outputs
│   └── reports/            # HTML reports
├── logs/                   # Execution logs
├── docs/                   # Additional documentation
└── templates/              # Report templates

```

## Available Modules

### Core Modules (Included)

1. **System Information Collector**
   - Hardware specifications (CPU, RAM, Storage)
   - BIOS/UEFI details
   - Serial numbers and asset tags
   - Operating system details
   - Device manufacturer information

2. **Network Information Collector**
   - IP configuration (all adapters)
   - MAC addresses
   - DNS settings
   - Default gateway
   - Network adapter details
   - WiFi profiles (admin only)
   - Network location detection

3. **Software Inventory**
   - Installed applications
   - Windows features
   - Software licenses
   - Product keys (where accessible)
   - Update history

4. **Security Information**
   - BitLocker status and recovery keys (admin only)
   - Certificate store inventory
   - TPM status
   - Windows Defender settings
   - Firewall configuration

5. **User Information**
   - Local user accounts
   - Current logged-in users
   - User profile paths
   - Last login times
   - Group memberships

6. **Remote Collector**
   - Connect to remote systems
   - Execute any module remotely
   - Batch collection from multiple systems
   - Credential management

## Output Formats

All modules support multiple output formats:

- **JSON** - Ideal for databases and APIs
- **CSV** - Excel-compatible, ticketing systems
- **XML** - Enterprise integration
- **HTML** - Human-readable reports with styling

## Extensibility

Add new modules by:
1. Copying `modules/_ModuleTemplate.ps1`
2. Implementing required functions
3. Following naming conventions
4. Module auto-discovered on next launch

See `USAGE_GUIDE.md` for detailed module development instructions.

## Security Considerations

- **Credentials:** Never stored in plain text
- **Execution Policy:** Bypassed safely for toolkit scripts only
- **Remote Access:** Requires explicit authentication
- **BitLocker Keys:** Admin-only, logged access
- **Audit Trail:** All operations logged

## Support & Updates

- **Internal Support:** Michigan Medicine HITS - Device Lifecycle Management
- **Documentation:** See `docs/` folder for detailed guides
- **Updates:** Check version number in launcher

## Changelog

### Version 1.0.0 (January 2026)
- Initial release
- Core six modules implemented
- Multi-format output support
- Professional UI and documentation

---

**For detailed usage instructions, see USAGE_GUIDE.md**
