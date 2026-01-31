# Asset Discovery Toolkit - Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-01-31

### Initial Release

#### Core Features
- **Professional Menu Interface** - User-friendly batch launcher with color-coded status
- **Modular Architecture** - Easily extensible module system
- **Multi-Format Output** - JSON, CSV, XML, and HTML reporting
- **Dual Permission Model** - Works with both standard and admin privileges
- **Comprehensive Logging** - All operations logged with timestamps
- **Zero Installation** - Runs entirely from USB drive

#### Included Modules

**System Information Collector (SystemInfo.ps1)**
- Hardware specifications (CPU, RAM, Storage)
- BIOS/UEFI details with version information
- Serial numbers and asset tags
- Operating system details and build numbers
- Manufacturer and model information
- Complete memory module inventory
- Disk drive enumeration with sizes and types

**Network Information Collector (NetworkInfo.ps1)**
- IP configuration (IPv4 and IPv6)
- MAC addresses for all adapters
- DNS and DHCP settings
- Default gateway information
- Network adapter details and speeds
- WiFi profiles with authentication types
- WiFi passwords (admin only)
- Public IP address detection
- Network location detection

**Software Inventory Collector (SoftwareInfo.ps1)**
- Installed applications (32-bit and 64-bit)
- Windows Store apps enumeration
- Enabled Windows features
- Windows update history (last 50 updates)
- Microsoft Office detection and versioning
- Software sizes and install dates
- Publisher information

**Security Information Collector (SecurityInfo.ps1)**
- BitLocker status for all volumes
- BitLocker recovery keys (admin only)
- TPM information and status
- Certificate store inventory
- Windows Defender status
- Firewall configuration by profile
- UAC status
- Security policy information

**User Information Collector (UserInfo.ps1)**
- Local user accounts enumeration
- User profile paths and sizes
- Last login timestamps
- Currently logged-on users
- User group memberships
- Account status (enabled/disabled)

**Remote System Collector (RemoteCollector.ps1)**
- WinRM-based remote execution
- Credential management
- Batch processing multiple computers
- Module selection for remote execution
- Comprehensive or targeted collection
- Results retrieval and organization

#### Documentation
- **README.md** - Comprehensive overview and features
- **USAGE_GUIDE.md** - Detailed usage instructions with examples
- **QUICK_REFERENCE.md** - One-page field reference
- **LICENSE.md** - Internal use license and policies
- **DEPLOYMENT_GUIDE.md** - Team distribution instructions

#### Supporting Components
- **Module Template** - Standardized template for custom development
- **Configuration System** - JSON-based settings management
- **Distribution Packager** - Tool for creating team packages
- **Installation Verifier** - Automated toolkit validation

#### Output Features
- Timestamped file naming
- Computer name in all outputs
- Multiple concurrent format exports
- Organized folder structure
- HTML reports with professional styling
- CSV files optimized for Excel import
- JSON formatted for API integration
- XML for enterprise system compatibility

#### Logging System
- Daily log files per module
- Timestamp and log level tracking
- Error tracking and debugging
- Audit trail for sensitive operations
- Automatic log directory creation

### Known Limitations
- Remote collection requires WinRM configuration
- BitLocker key retrieval requires administrator privileges
- WiFi password collection requires administrator privileges
- Some security features may be restricted by group policy
- Public IP detection requires internet connectivity

### System Requirements
- Windows 10 (1809+) or Windows 11
- PowerShell 5.1 or higher (built-in)
- Minimum 100MB free space for toolkit
- Network access for remote collection features

---

## Planned Features (Future Releases)

### Version 1.1.0 (Planned)
- [ ] Automated scheduling support
- [ ] Email notification system
- [ ] Database direct import capability
- [ ] Enhanced error recovery
- [ ] Progress indicators for long operations
- [ ] Module dependency checking

### Version 1.2.0 (Planned)
- [ ] Graphical reporting dashboard
- [ ] Trend analysis for repeated collections
- [ ] Integration with ServiceNow API
- [ ] Azure AD information collection
- [ ] Intune device compliance status
- [ ] Advanced filtering and searching

### Version 2.0.0 (Planned)
- [ ] Web-based interface option
- [ ] Real-time monitoring capabilities
- [ ] Multi-site deployment support
- [ ] Central repository integration
- [ ] Advanced analytics and reporting
- [ ] Mobile companion app

---

## Feedback and Contributions

We welcome feedback and contributions from the team:

**Report Issues:**
- Use internal ticketing system
- Include toolkit version
- Attach relevant log files
- Describe expected vs actual behavior

**Suggest Features:**
- Submit via team knowledge base
- Include use case description
- Provide examples if applicable

**Contribute Modules:**
- Use provided template
- Follow coding standards
- Include documentation
- Test thoroughly before submission

**Share Improvements:**
- Documentation enhancements
- Workflow optimizations
- Custom report templates
- Integration examples

---

## Version History Summary

| Version | Release Date | Key Features |
|---------|--------------|--------------|
| 1.0.0 | 2026-01-31 | Initial release - Core 6 modules, Multi-format output |

---

## Credits

**Development Team:**
Michigan Medicine HITS - Device Lifecycle Management

**Contributors:**
- System architecture and design
- PowerShell module development
- Documentation and user guides
- Testing and validation

**Special Thanks:**
- HITS leadership for project support
- Field technicians for requirements input
- Pilot program participants
- Internal testing team

---

## Support

**Internal Resources:**
- Knowledge Base: [Internal Link]
- Training Materials: docs/
- Video Tutorials: [Internal Link]
- FAQ: [Internal Link]

**Contact:**
- Email: [Internal]
- Ticketing: [Internal System]
- Team Site: [Internal]

---

**Michigan Medicine - University of Michigan Health System**  
**Health Information Technology Services (HITS)**  
**Device Lifecycle Management**

*Last Updated: January 31, 2026*
