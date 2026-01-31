<#
.SYNOPSIS
    System Information Collector for Asset Discovery Toolkit

.DESCRIPTION
    Collects comprehensive hardware and system information including:
    - Computer identification (Name, Serial, Asset Tag)
    - Hardware specifications (CPU, RAM, Storage)
    - BIOS/UEFI details
    - Operating system information
    - Manufacturer details

.PARAMETER OutputFormat
    Specify output format: JSON, CSV, XML, HTML, or ALL (default)

.PARAMETER OutputPath
    Custom output directory (default: .\output)

.PARAMETER Silent
    Suppress console output

.EXAMPLE
    .\SystemInfo.ps1
    .\SystemInfo.ps1 -OutputFormat JSON
    .\SystemInfo.ps1 -OutputPath "C:\Reports" -Silent

.NOTES
    Version:        1.0.0
    Author:         Michigan Medicine HITS - Device Lifecycle Management
    Creation Date:  January 2026
    Purpose:        Asset management and lifecycle operations
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('JSON','CSV','XML','HTML','ALL')]
    [string]$OutputFormat = 'ALL',
    
    [Parameter(Mandatory=$false)]
    [string]$OutputPath = '.\output',
    
    [Parameter(Mandatory=$false)]
    [switch]$Silent
)

#region Functions

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = 'INFO'
    )
    
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $logMessage = "[$timestamp] [$Level] $Message"
    
    $logDir = Join-Path $PSScriptRoot '..\logs'
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }
    
    $logFile = Join-Path $logDir "SystemInfo-$(Get-Date -Format 'yyyyMMdd').log"
    Add-Content -Path $logFile -Value $logMessage
    
    if (-not $Silent) {
        switch ($Level) {
            'ERROR' { Write-Host $logMessage -ForegroundColor Red }
            'WARN'  { Write-Host $logMessage -ForegroundColor Yellow }
            'SUCCESS' { Write-Host $logMessage -ForegroundColor Green }
            default { Write-Host $logMessage }
        }
    }
}

function Get-SystemInformation {
    Write-Log "Starting system information collection..." "INFO"
    
    try {
        # Computer System Information
        $computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        $bios = Get-CimInstance -ClassName Win32_BIOS
        $os = Get-CimInstance -ClassName Win32_OperatingSystem
        $processor = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
        $physicalMemory = Get-CimInstance -ClassName Win32_PhysicalMemory
        $diskDrives = Get-CimInstance -ClassName Win32_DiskDrive
        $baseboard = Get-CimInstance -ClassName Win32_BaseBoard
        
        # Calculate total RAM
        $totalRAM_GB = [math]::Round(($physicalMemory | Measure-Object -Property Capacity -Sum).Sum / 1GB, 2)
        
        # Get disk information
        $diskInfo = @()
        foreach ($disk in $diskDrives) {
            $diskInfo += [PSCustomObject]@{
                Model = $disk.Model
                SizeGB = [math]::Round($disk.Size / 1GB, 2)
                MediaType = $disk.MediaType
                InterfaceType = $disk.InterfaceType
                SerialNumber = $disk.SerialNumber
            }
        }
        
        # Get network adapter MAC addresses
        $macAddresses = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration | 
            Where-Object { $_.MACAddress } | 
            Select-Object -ExpandProperty MACAddress
        
        # Build comprehensive system object
        $systemInfo = [PSCustomObject]@{
            # Collection Metadata
            CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            ToolkitVersion = '1.0.0'
            CollectedBy = $env:USERNAME
            
            # Computer Identification
            ComputerName = $computerSystem.Name
            Domain = $computerSystem.Domain
            Workgroup = if ($computerSystem.Workgroup) { $computerSystem.Workgroup } else { 'N/A' }
            Manufacturer = $computerSystem.Manufacturer
            Model = $computerSystem.Model
            SerialNumber = $bios.SerialNumber
            AssetTag = $computerSystem.SystemSKUNumber
            UUID = $computerSystem.UUID
            
            # BIOS Information
            BIOSVersion = $bios.SMBIOSBIOSVersion
            BIOSManufacturer = $bios.Manufacturer
            BIOSReleaseDate = $bios.ReleaseDate
            SMBIOSVersion = $bios.SMBIOSMajorVersion.ToString() + '.' + $bios.SMBIOSMinorVersion.ToString()
            
            # Motherboard
            MotherboardManufacturer = $baseboard.Manufacturer
            MotherboardProduct = $baseboard.Product
            MotherboardSerialNumber = $baseboard.SerialNumber
            
            # Processor
            ProcessorName = $processor.Name
            ProcessorManufacturer = $processor.Manufacturer
            ProcessorCores = $processor.NumberOfCores
            ProcessorLogicalProcessors = $processor.NumberOfLogicalProcessors
            ProcessorMaxClockSpeed_MHz = $processor.MaxClockSpeed
            ProcessorArchitecture = switch ($processor.Architecture) {
                0 { 'x86' }
                1 { 'MIPS' }
                2 { 'Alpha' }
                3 { 'PowerPC' }
                5 { 'ARM' }
                6 { 'Itanium' }
                9 { 'x64' }
                default { 'Unknown' }
            }
            
            # Memory
            TotalPhysicalMemory_GB = $totalRAM_GB
            MemorySlots = $physicalMemory.Count
            MemoryDetails = $physicalMemory | ForEach-Object {
                [PSCustomObject]@{
                    Capacity_GB = [math]::Round($_.Capacity / 1GB, 2)
                    Speed_MHz = $_.Speed
                    Manufacturer = $_.Manufacturer
                    PartNumber = $_.PartNumber
                    DeviceLocator = $_.DeviceLocator
                }
            }
            
            # Storage
            DiskDrives = $diskInfo
            TotalStorage_GB = [math]::Round(($diskDrives | Measure-Object -Property Size -Sum).Sum / 1GB, 2)
            
            # Operating System
            OSName = $os.Caption
            OSVersion = $os.Version
            OSBuild = $os.BuildNumber
            OSArchitecture = $os.OSArchitecture
            OSInstallDate = $os.InstallDate
            OSLastBootTime = $os.LastBootUpTime
            WindowsDirectory = $os.WindowsDirectory
            SystemDrive = $os.SystemDrive
            OSSerialNumber = $os.SerialNumber
            
            # System Type
            SystemType = $computerSystem.SystemType
            PCSystemType = switch ($computerSystem.PCSystemType) {
                0 { 'Unspecified' }
                1 { 'Desktop' }
                2 { 'Mobile/Laptop' }
                3 { 'Workstation' }
                4 { 'Enterprise Server' }
                5 { 'SOHO Server' }
                6 { 'Appliance PC' }
                7 { 'Performance Server' }
                8 { 'Maximum' }
                default { 'Unknown' }
            }
            
            # Additional Info
            TimeZone = (Get-TimeZone).DisplayName
            MACAddresses = $macAddresses
            ChassisType = $computerSystem.Model
        }
        
        Write-Log "System information collected successfully" "SUCCESS"
        return $systemInfo
        
    } catch {
        Write-Log "Error collecting system information: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Export-ToJSON {
    param($Data, $Path)
    
    $jsonFile = Join-Path $Path "SystemInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $Data | ConvertTo-Json -Depth 10 | Out-File -FilePath $jsonFile -Encoding UTF8
    Write-Log "JSON export saved: $jsonFile" "SUCCESS"
    return $jsonFile
}

function Export-ToCSV {
    param($Data, $Path)
    
    $csvFile = Join-Path $Path "SystemInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
    
    # Flatten the object for CSV
    $flatData = [PSCustomObject]@{
        CollectionTimestamp = $Data.CollectionTimestamp
        ComputerName = $Data.ComputerName
        Manufacturer = $Data.Manufacturer
        Model = $Data.Model
        SerialNumber = $Data.SerialNumber
        AssetTag = $Data.AssetTag
        ProcessorName = $Data.ProcessorName
        ProcessorCores = $Data.ProcessorCores
        TotalMemory_GB = $Data.TotalPhysicalMemory_GB
        TotalStorage_GB = $Data.TotalStorage_GB
        OSName = $Data.OSName
        OSVersion = $Data.OSVersion
        OSBuild = $Data.OSBuild
        OSArchitecture = $Data.OSArchitecture
        BIOSVersion = $Data.BIOSVersion
        PCSystemType = $Data.PCSystemType
        Domain = $Data.Domain
        MACAddresses = ($Data.MACAddresses -join '; ')
    }
    
    $flatData | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
    Write-Log "CSV export saved: $csvFile" "SUCCESS"
    return $csvFile
}

function Export-ToXML {
    param($Data, $Path)
    
    $xmlFile = Join-Path $Path "SystemInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').xml"
    $Data | Export-Clixml -Path $xmlFile -Encoding UTF8
    Write-Log "XML export saved: $xmlFile" "SUCCESS"
    return $xmlFile
}

function Export-ToHTML {
    param($Data, $Path)
    
    $htmlFile = Join-Path $Path "SystemInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    
    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>System Information Report - $($Data.ComputerName)</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .header { background-color: #0078D4; color: white; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .header h1 { margin: 0; }
        .header p { margin: 5px 0; opacity: 0.9; }
        .section { background-color: white; padding: 20px; margin-bottom: 20px; border-radius: 5px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .section h2 { color: #0078D4; border-bottom: 2px solid #0078D4; padding-bottom: 10px; margin-top: 0; }
        table { width: 100%; border-collapse: collapse; }
        th { background-color: #f0f0f0; text-align: left; padding: 12px; border-bottom: 2px solid #ddd; }
        td { padding: 10px 12px; border-bottom: 1px solid #eee; }
        tr:hover { background-color: #f9f9f9; }
        .label { font-weight: bold; width: 40%; color: #333; }
        .value { color: #666; }
        .footer { text-align: center; color: #999; margin-top: 30px; padding: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>System Information Report</h1>
        <p>Computer: $($Data.ComputerName) | Generated: $($Data.CollectionTimestamp)</p>
        <p>Asset Discovery Toolkit v$($Data.ToolkitVersion) | Collected by: $($Data.CollectedBy)</p>
    </div>
    
    <div class="section">
        <h2>Computer Identification</h2>
        <table>
            <tr><td class="label">Computer Name</td><td class="value">$($Data.ComputerName)</td></tr>
            <tr><td class="label">Manufacturer</td><td class="value">$($Data.Manufacturer)</td></tr>
            <tr><td class="label">Model</td><td class="value">$($Data.Model)</td></tr>
            <tr><td class="label">Serial Number</td><td class="value">$($Data.SerialNumber)</td></tr>
            <tr><td class="label">Asset Tag</td><td class="value">$($Data.AssetTag)</td></tr>
            <tr><td class="label">UUID</td><td class="value">$($Data.UUID)</td></tr>
            <tr><td class="label">System Type</td><td class="value">$($Data.PCSystemType)</td></tr>
            <tr><td class="label">Domain/Workgroup</td><td class="value">$($Data.Domain)</td></tr>
        </table>
    </div>
    
    <div class="section">
        <h2>Processor</h2>
        <table>
            <tr><td class="label">Processor</td><td class="value">$($Data.ProcessorName)</td></tr>
            <tr><td class="label">Manufacturer</td><td class="value">$($Data.ProcessorManufacturer)</td></tr>
            <tr><td class="label">Architecture</td><td class="value">$($Data.ProcessorArchitecture)</td></tr>
            <tr><td class="label">Cores</td><td class="value">$($Data.ProcessorCores)</td></tr>
            <tr><td class="label">Logical Processors</td><td class="value">$($Data.ProcessorLogicalProcessors)</td></tr>
            <tr><td class="label">Max Clock Speed</td><td class="value">$($Data.ProcessorMaxClockSpeed_MHz) MHz</td></tr>
        </table>
    </div>
    
    <div class="section">
        <h2>Memory</h2>
        <table>
            <tr><td class="label">Total Physical Memory</td><td class="value">$($Data.TotalPhysicalMemory_GB) GB</td></tr>
            <tr><td class="label">Memory Slots Populated</td><td class="value">$($Data.MemorySlots)</td></tr>
        </table>
    </div>
    
    <div class="section">
        <h2>Storage</h2>
        <table>
            <tr><td class="label">Total Storage</td><td class="value">$($Data.TotalStorage_GB) GB</td></tr>
            <tr><td class="label">Number of Drives</td><td class="value">$($Data.DiskDrives.Count)</td></tr>
        </table>
    </div>
    
    <div class="section">
        <h2>Operating System</h2>
        <table>
            <tr><td class="label">OS Name</td><td class="value">$($Data.OSName)</td></tr>
            <tr><td class="label">Version</td><td class="value">$($Data.OSVersion)</td></tr>
            <tr><td class="label">Build</td><td class="value">$($Data.OSBuild)</td></tr>
            <tr><td class="label">Architecture</td><td class="value">$($Data.OSArchitecture)</td></tr>
            <tr><td class="label">Install Date</td><td class="value">$($Data.OSInstallDate)</td></tr>
            <tr><td class="label">Last Boot</td><td class="value">$($Data.OSLastBootTime)</td></tr>
            <tr><td class="label">System Drive</td><td class="value">$($Data.SystemDrive)</td></tr>
        </table>
    </div>
    
    <div class="section">
        <h2>BIOS/UEFI</h2>
        <table>
            <tr><td class="label">BIOS Version</td><td class="value">$($Data.BIOSVersion)</td></tr>
            <tr><td class="label">BIOS Manufacturer</td><td class="value">$($Data.BIOSManufacturer)</td></tr>
            <tr><td class="label">BIOS Release Date</td><td class="value">$($Data.BIOSReleaseDate)</td></tr>
            <tr><td class="label">SMBIOS Version</td><td class="value">$($Data.SMBIOSVersion)</td></tr>
        </table>
    </div>
    
    <div class="footer">
        <p>Michigan Medicine HITS - Device Lifecycle Management</p>
        <p>Asset Discovery Toolkit v$($Data.ToolkitVersion)</p>
    </div>
</body>
</html>
"@
    
    $html | Out-File -FilePath $htmlFile -Encoding UTF8
    Write-Log "HTML report saved: $htmlFile" "SUCCESS"
    return $htmlFile
}

#endregion

#region Main Execution

try {
    # Display banner
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Cyan
        Write-Host "         SYSTEM INFORMATION COLLECTOR" -ForegroundColor Cyan
        Write-Host "======================================================================" -ForegroundColor Cyan
        Write-Host ""
    }
    
    # Create output directories
    $outputDirs = @(
        (Join-Path $OutputPath 'json'),
        (Join-Path $OutputPath 'csv'),
        (Join-Path $OutputPath 'xml'),
        (Join-Path $OutputPath 'reports')
    )
    
    foreach ($dir in $outputDirs) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
        }
    }
    
    # Collect system information
    $systemInfo = Get-SystemInformation
    
    # Export to requested formats
    $exportedFiles = @()
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'JSON') {
        $exportedFiles += Export-ToJSON -Data $systemInfo -Path (Join-Path $OutputPath 'json')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'CSV') {
        $exportedFiles += Export-ToCSV -Data $systemInfo -Path (Join-Path $OutputPath 'csv')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'XML') {
        $exportedFiles += Export-ToXML -Data $systemInfo -Path (Join-Path $OutputPath 'xml')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'HTML') {
        $exportedFiles += Export-ToHTML -Data $systemInfo -Path (Join-Path $OutputPath 'reports')
    }
    
    # Summary
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host "         COLLECTION COMPLETE" -ForegroundColor Green
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Computer: " -NoNewline
        Write-Host $systemInfo.ComputerName -ForegroundColor Yellow
        Write-Host "Manufacturer: " -NoNewline
        Write-Host "$($systemInfo.Manufacturer) $($systemInfo.Model)" -ForegroundColor Yellow
        Write-Host "Serial Number: " -NoNewline
        Write-Host $systemInfo.SerialNumber -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Files created:" -ForegroundColor Cyan
        foreach ($file in $exportedFiles) {
            Write-Host "  $file" -ForegroundColor Gray
        }
        Write-Host ""
    }
    
    Write-Log "System information collection completed successfully" "SUCCESS"
    
} catch {
    Write-Log "Fatal error: $($_.Exception.Message)" "ERROR"
    if (-not $Silent) {
        Write-Host ""
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
    }
    exit 1
}

#endregion
