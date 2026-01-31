<#
.SYNOPSIS
    Software Inventory Collector for Asset Discovery Toolkit

.DESCRIPTION
    Collects comprehensive software information including:
    - Installed applications (32-bit and 64-bit)
    - Windows Store apps
    - Windows features
    - Software updates/patches
    - Product keys (where accessible)

.PARAMETER OutputFormat
    Specify output format: JSON, CSV, XML, HTML, or ALL (default)

.PARAMETER OutputPath
    Custom output directory (default: .\output)

.PARAMETER Silent
    Suppress console output

.EXAMPLE
    .\SoftwareInfo.ps1
    .\SoftwareInfo.ps1 -OutputFormat CSV

.NOTES
    Version:        1.0.0
    Author:         Michigan Medicine HITS - Device Lifecycle Management
    Creation Date:  January 2026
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
    param([string]$Message, [string]$Level = 'INFO')
    
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $logMessage = "[$timestamp] [$Level] $Message"
    
    $logDir = Join-Path $PSScriptRoot '..\logs'
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }
    
    $logFile = Join-Path $logDir "SoftwareInfo-$(Get-Date -Format 'yyyyMMdd').log"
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

function Get-InstalledSoftware {
    Write-Log "Collecting installed software..." "INFO"
    
    $software = @()
    
    # Registry paths for installed software
    $regPaths = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    
    foreach ($path in $regPaths) {
        try {
            $apps = Get-ItemProperty $path -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName } |
                Select-Object DisplayName, DisplayVersion, Publisher, InstallDate, EstimatedSize, InstallLocation
            
            foreach ($app in $apps) {
                $software += [PSCustomObject]@{
                    Name = $app.DisplayName
                    Version = $app.DisplayVersion
                    Publisher = $app.Publisher
                    InstallDate = $app.InstallDate
                    SizeMB = if ($app.EstimatedSize) { [math]::Round($app.EstimatedSize / 1024, 2) } else { 0 }
                    InstallLocation = $app.InstallLocation
                }
            }
        } catch {
            Write-Log "Error reading registry path $path : $($_.Exception.Message)" "WARN"
        }
    }
    
    # Remove duplicates
    $software = $software | Sort-Object Name -Unique
    
    Write-Log "Found $($software.Count) installed applications" "INFO"
    return $software
}

function Get-WindowsStoreApps {
    Write-Log "Collecting Windows Store apps..." "INFO"
    
    try {
        $storeApps = Get-AppxPackage | Select-Object Name, Version, Publisher, InstallLocation, PackageFullName |
            ForEach-Object {
                [PSCustomObject]@{
                    Name = $_.Name
                    Version = $_.Version
                    Publisher = $_.Publisher
                    InstallLocation = $_.InstallLocation
                    PackageFullName = $_.PackageFullName
                }
            }
        
        Write-Log "Found $($storeApps.Count) Windows Store apps" "INFO"
        return $storeApps
    } catch {
        Write-Log "Error collecting Windows Store apps: $($_.Exception.Message)" "WARN"
        return @()
    }
}

function Get-WindowsFeatures {
    Write-Log "Collecting Windows features..." "INFO"
    
    try {
        $features = Get-WindowsOptionalFeature -Online | Where-Object { $_.State -eq 'Enabled' } |
            ForEach-Object {
                [PSCustomObject]@{
                    FeatureName = $_.FeatureName
                    State = $_.State
                    Description = $_.Description
                }
            }
        
        Write-Log "Found $($features.Count) enabled Windows features" "INFO"
        return $features
    } catch {
        Write-Log "Error collecting Windows features: $($_.Exception.Message)" "WARN"
        return @()
    }
}

function Get-WindowsUpdates {
    Write-Log "Collecting Windows update history..." "INFO"
    
    try {
        $updateSession = New-Object -ComObject Microsoft.Update.Session
        $updateSearcher = $updateSession.CreateUpdateSearcher()
        $historyCount = $updateSearcher.GetTotalHistoryCount()
        
        if ($historyCount -gt 0) {
            $updates = $updateSearcher.QueryHistory(0, [Math]::Min($historyCount, 50)) |
                ForEach-Object {
                    [PSCustomObject]@{
                        Title = $_.Title
                        Date = $_.Date
                        Operation = switch ($_.Operation) {
                            1 { 'Installation' }
                            2 { 'Uninstallation' }
                            3 { 'Other' }
                            default { 'Unknown' }
                        }
                        ResultCode = switch ($_.ResultCode) {
                            1 { 'In Progress' }
                            2 { 'Succeeded' }
                            3 { 'Succeeded With Errors' }
                            4 { 'Failed' }
                            5 { 'Aborted' }
                            default { 'Unknown' }
                        }
                        UpdateID = $_.UpdateIdentity.UpdateID
                    }
                }
            
            Write-Log "Collected $($updates.Count) recent updates" "INFO"
            return $updates
        }
        
        return @()
    } catch {
        Write-Log "Error collecting Windows updates: $($_.Exception.Message)" "WARN"
        return @()
    }
}

function Get-OfficeInfo {
    Write-Log "Collecting Microsoft Office information..." "INFO"
    
    try {
        $officeInfo = @()
        
        # Check for Office installations
        $officeRegPaths = @(
            'HKLM:\SOFTWARE\Microsoft\Office',
            'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Office'
        )
        
        foreach ($path in $officeRegPaths) {
            if (Test-Path $path) {
                $versions = Get-ChildItem $path -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '\d+\.\d+' }
                foreach ($version in $versions) {
                    $commonPath = Join-Path $version.PSPath "Common\InstallRoot"
                    if (Test-Path $commonPath) {
                        $installPath = (Get-ItemProperty $commonPath -ErrorAction SilentlyContinue).Path
                        $productName = "Microsoft Office"
                        
                        # Try to get product name
                        $productPath = Join-Path $version.PSPath "Common\ProductVersion"
                        if (Test-Path $productPath) {
                            $productVer = (Get-ItemProperty $productPath -ErrorAction SilentlyContinue).ProductVersion
                        }
                        
                        $officeInfo += [PSCustomObject]@{
                            Product = $productName
                            Version = $version.PSChildName
                            InstallPath = $installPath
                        }
                    }
                }
            }
        }
        
        if ($officeInfo.Count -eq 0) {
            Write-Log "No Microsoft Office installation found" "INFO"
        } else {
            Write-Log "Found Microsoft Office installation(s)" "INFO"
        }
        
        return $officeInfo
    } catch {
        Write-Log "Error collecting Office information: $($_.Exception.Message)" "WARN"
        return @()
    }
}

function Get-SoftwareInformation {
    Write-Log "Starting software inventory collection..." "INFO"
    
    try {
        $installedSoftware = Get-InstalledSoftware
        $storeApps = Get-WindowsStoreApps
        $features = Get-WindowsFeatures
        $updates = Get-WindowsUpdates
        $officeInfo = Get-OfficeInfo
        
        $softwareInfo = [PSCustomObject]@{
            CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            ToolkitVersion = '1.0.0'
            CollectedBy = $env:USERNAME
            ComputerName = $env:COMPUTERNAME
            
            # Software counts
            InstalledApplicationCount = $installedSoftware.Count
            WindowsStoreAppCount = $storeApps.Count
            EnabledFeaturesCount = $features.Count
            RecentUpdatesCount = $updates.Count
            
            # Detailed lists
            InstalledApplications = $installedSoftware
            WindowsStoreApps = $storeApps
            EnabledFeatures = $features
            RecentUpdates = $updates
            MicrosoftOffice = $officeInfo
            
            # OS Information
            WindowsVersion = (Get-CimInstance Win32_OperatingSystem).Caption
            WindowsBuild = (Get-CimInstance Win32_OperatingSystem).BuildNumber
        }
        
        Write-Log "Software inventory collected successfully" "SUCCESS"
        return $softwareInfo
        
    } catch {
        Write-Log "Error collecting software information: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Export-ToJSON {
    param($Data, $Path)
    $jsonFile = Join-Path $Path "SoftwareInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $Data | ConvertTo-Json -Depth 10 | Out-File -FilePath $jsonFile -Encoding UTF8
    Write-Log "JSON export saved: $jsonFile" "SUCCESS"
    return $jsonFile
}

function Export-ToCSV {
    param($Data, $Path)
    $csvFile = Join-Path $Path "SoftwareInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
    $Data.InstalledApplications | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
    Write-Log "CSV export saved: $csvFile" "SUCCESS"
    return $csvFile
}

function Export-ToXML {
    param($Data, $Path)
    $xmlFile = Join-Path $Path "SoftwareInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').xml"
    $Data | Export-Clixml -Path $xmlFile -Encoding UTF8
    Write-Log "XML export saved: $xmlFile" "SUCCESS"
    return $xmlFile
}

function Export-ToHTML {
    param($Data, $Path)
    $htmlFile = Join-Path $Path "SoftwareInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    
    $appRows = ""
    foreach ($app in $Data.InstalledApplications | Select-Object -First 100) {
        $appRows += "<tr><td>$($app.Name)</td><td>$($app.Version)</td><td>$($app.Publisher)</td><td>$($app.InstallDate)</td><td>$($app.SizeMB)</td></tr>"
    }
    
    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>Software Inventory - $($Data.ComputerName)</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .header { background-color: #0078D4; color: white; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .section { background-color: white; padding: 20px; margin-bottom: 20px; border-radius: 5px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .section h2 { color: #0078D4; border-bottom: 2px solid #0078D4; padding-bottom: 10px; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th { background-color: #f0f0f0; text-align: left; padding: 12px; border-bottom: 2px solid #ddd; }
        td { padding: 10px 12px; border-bottom: 1px solid #eee; }
        tr:hover { background-color: #f9f9f9; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Software Inventory Report</h1>
        <p>Computer: $($Data.ComputerName) | Generated: $($Data.CollectionTimestamp)</p>
    </div>
    <div class="section">
        <h2>Summary</h2>
        <p><strong>Total Applications:</strong> $($Data.InstalledApplicationCount)</p>
        <p><strong>Windows Store Apps:</strong> $($Data.WindowsStoreAppCount)</p>
        <p><strong>Enabled Features:</strong> $($Data.EnabledFeaturesCount)</p>
    </div>
    <div class="section">
        <h2>Installed Applications (Top 100)</h2>
        <table>
            <tr><th>Name</th><th>Version</th><th>Publisher</th><th>Install Date</th><th>Size (MB)</th></tr>
            $appRows
        </table>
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
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Cyan
        Write-Host "         SOFTWARE INVENTORY COLLECTOR" -ForegroundColor Cyan
        Write-Host "======================================================================" -ForegroundColor Cyan
        Write-Host ""
    }
    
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
    
    $softwareInfo = Get-SoftwareInformation
    $exportedFiles = @()
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'JSON') {
        $exportedFiles += Export-ToJSON -Data $softwareInfo -Path (Join-Path $OutputPath 'json')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'CSV') {
        $exportedFiles += Export-ToCSV -Data $softwareInfo -Path (Join-Path $OutputPath 'csv')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'XML') {
        $exportedFiles += Export-ToXML -Data $softwareInfo -Path (Join-Path $OutputPath 'xml')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'HTML') {
        $exportedFiles += Export-ToHTML -Data $softwareInfo -Path (Join-Path $OutputPath 'reports')
    }
    
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host "         COLLECTION COMPLETE" -ForegroundColor Green
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Applications: " -NoNewline
        Write-Host $softwareInfo.InstalledApplicationCount -ForegroundColor Yellow
        Write-Host "Store Apps: " -NoNewline
        Write-Host $softwareInfo.WindowsStoreAppCount -ForegroundColor Yellow
        Write-Host ""
    }
    
    Write-Log "Software inventory collection completed successfully" "SUCCESS"
    
} catch {
    Write-Log "Fatal error: $($_.Exception.Message)" "ERROR"
    if (-not $Silent) {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    }
    exit 1
}

#endregion
