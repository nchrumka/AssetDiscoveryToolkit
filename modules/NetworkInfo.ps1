<#
.SYNOPSIS
    Network Information Collector for Asset Discovery Toolkit

.DESCRIPTION
    Collects comprehensive network configuration including:
    - IP addresses (IPv4 and IPv6)
    - MAC addresses
    - DNS and DHCP settings
    - Default gateway
    - Network adapter details
    - WiFi profiles (admin only)
    - Network location information

.PARAMETER OutputFormat
    Specify output format: JSON, CSV, XML, HTML, or ALL (default)

.PARAMETER OutputPath
    Custom output directory (default: .\output)

.PARAMETER Silent
    Suppress console output

.PARAMETER IncludeWiFiPasswords
    Include WiFi passwords in output (requires admin - passwords will be masked in non-admin mode)

.EXAMPLE
    .\NetworkInfo.ps1
    .\NetworkInfo.ps1 -OutputFormat JSON
    .\NetworkInfo.ps1 -IncludeWiFiPasswords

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
    [switch]$Silent,
    
    [Parameter(Mandatory=$false)]
    [switch]$IncludeWiFiPasswords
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
    
    $logFile = Join-Path $logDir "NetworkInfo-$(Get-Date -Format 'yyyyMMdd').log"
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

function Test-AdminPrivilege {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-WiFiProfiles {
    param([bool]$IncludePasswords)
    
    $isAdmin = Test-AdminPrivilege
    
    if ($IncludePasswords -and -not $isAdmin) {
        Write-Log "WiFi password retrieval requires administrator privileges" "WARN"
    }
    
    try {
        $wifiProfiles = @()
        $profileList = (netsh wlan show profiles) | Select-String "All User Profile\s+:\s+(.+)" | ForEach-Object { $_.Matches.Groups[1].Value.Trim() }
        
        foreach ($profileName in $profileList) {
            $profileDetails = netsh wlan show profile name="$profileName" key=clear
            
            $ssid = $profileName
            $authentication = ($profileDetails | Select-String "Authentication\s+:\s+(.+)").Matches.Groups[1].Value.Trim()
            $cipher = ($profileDetails | Select-String "Cipher\s+:\s+(.+)").Matches.Groups[1].Value.Trim()
            
            $password = "N/A"
            if ($IncludePasswords -and $isAdmin) {
                $keyContent = ($profileDetails | Select-String "Key Content\s+:\s+(.+)")
                if ($keyContent) {
                    $password = $keyContent.Matches.Groups[1].Value.Trim()
                }
            }
            
            $wifiProfiles += [PSCustomObject]@{
                SSID = $ssid
                Authentication = $authentication
                Cipher = $cipher
                Password = $password
            }
        }
        
        Write-Log "Collected $($wifiProfiles.Count) WiFi profiles" "INFO"
        return $wifiProfiles
        
    } catch {
        Write-Log "Error collecting WiFi profiles: $($_.Exception.Message)" "ERROR"
        return @()
    }
}

function Get-NetworkInformation {
    Write-Log "Starting network information collection..." "INFO"
    
    try {
        # Get all network adapters
        $adapters = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' }
        $allAdapters = Get-NetAdapter  # Including disabled ones for complete inventory
        
        # Get IP configuration
        $ipConfigs = Get-NetIPConfiguration -Detailed
        
        # Get DNS client settings
        $dnsSettings = Get-DnsClientServerAddress
        
        # Collect adapter details
        $adapterDetails = @()
        foreach ($adapter in $allAdapters) {
            $ipConfig = $ipConfigs | Where-Object { $_.InterfaceAlias -eq $adapter.Name }
            $dnsConfig = $dnsSettings | Where-Object { $_.InterfaceAlias -eq $adapter.Name -and $_.AddressFamily -eq 2 }
            
            $ipv4Addresses = @()
            $ipv6Addresses = @()
            $defaultGateway = "N/A"
            $dhcpServer = "N/A"
            $dnsServers = @()
            
            if ($ipConfig) {
                $ipv4Addresses = $ipConfig.IPv4Address.IPAddress
                $ipv6Addresses = $ipConfig.IPv6Address.IPAddress
                if ($ipConfig.IPv4DefaultGateway) {
                    $defaultGateway = $ipConfig.IPv4DefaultGateway.NextHop
                }
                if ($ipConfig.NetIPv4Interface.Dhcp -eq 'Enabled') {
                    try {
                        $dhcpInfo = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration | 
                            Where-Object { $_.Index -eq $adapter.InterfaceIndex }
                        if ($dhcpInfo.DHCPServer) {
                            $dhcpServer = $dhcpInfo.DHCPServer
                        }
                    } catch {
                        # DHCP server info not critical
                    }
                }
            }
            
            if ($dnsConfig) {
                $dnsServers = $dnsConfig.ServerAddresses
            }
            
            $adapterDetails += [PSCustomObject]@{
                Name = $adapter.Name
                Description = $adapter.InterfaceDescription
                Status = $adapter.Status
                MACAddress = $adapter.MacAddress
                Speed = "$($adapter.LinkSpeed)"
                IPv4Addresses = $ipv4Addresses
                IPv6Addresses = $ipv6Addresses
                DefaultGateway = $defaultGateway
                DHCPEnabled = if ($ipConfig) { $ipConfig.NetIPv4Interface.Dhcp } else { 'Unknown' }
                DHCPServer = $dhcpServer
                DNSServers = $dnsServers
                InterfaceIndex = $adapter.InterfaceIndex
                MediaType = $adapter.MediaType
            }
        }
        
        # Get routing table
        $routes = Get-NetRoute | Where-Object { $_.DestinationPrefix -eq '0.0.0.0/0' } | Select-Object -First 5
        
        # Get public IP (best effort)
        $publicIP = "Unable to determine"
        try {
            $publicIP = (Invoke-RestMethod -Uri "https://api.ipify.org?format=text" -TimeoutSec 5 -ErrorAction SilentlyContinue)
        } catch {
            Write-Log "Could not determine public IP address" "WARN"
        }
        
        # Get hostname and domain
        $computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        
        # Get WiFi profiles
        $wifiProfiles = Get-WiFiProfiles -IncludePasswords $IncludeWiFiPasswords
        
        # Build network information object
        $networkInfo = [PSCustomObject]@{
            CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            ToolkitVersion = '1.0.0'
            CollectedBy = $env:USERNAME
            
            # Computer identification
            ComputerName = $env:COMPUTERNAME
            FullyQualifiedDomainName = "$env:COMPUTERNAME.$($computerSystem.Domain)"
            Domain = $computerSystem.Domain
            
            # Public connectivity
            PublicIPAddress = $publicIP
            
            # Network adapters
            NetworkAdapters = $adapterDetails
            ActiveAdapters = ($adapters | Measure-Object).Count
            TotalAdapters = ($allAdapters | Measure-Object).Count
            
            # Primary connection info (first active adapter)
            PrimaryAdapter = if ($adapters.Count -gt 0) { $adapters[0].Name } else { "None" }
            PrimaryIPv4 = if ($adapterDetails.Count -gt 0 -and $adapterDetails[0].IPv4Addresses) { 
                $adapterDetails[0].IPv4Addresses[0] 
            } else { 
                "N/A" 
            }
            PrimaryMAC = if ($adapters.Count -gt 0) { $adapters[0].MacAddress } else { "N/A" }
            
            # WiFi information
            WiFiProfiles = $wifiProfiles
            WiFiProfileCount = $wifiProfiles.Count
            
            # Additional network info
            DNSHostname = $env:COMPUTERNAME
            DNSSuffix = (Get-DnsClient).ConnectionSpecificSuffix | Select-Object -First 1
            
            # Routing
            DefaultRoutes = $routes | ForEach-Object {
                [PSCustomObject]@{
                    DestinationPrefix = $_.DestinationPrefix
                    NextHop = $_.NextHop
                    InterfaceAlias = $_.InterfaceAlias
                    RouteMetric = $_.RouteMetric
                }
            }
        }
        
        Write-Log "Network information collected successfully" "SUCCESS"
        return $networkInfo
        
    } catch {
        Write-Log "Error collecting network information: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Export-ToJSON {
    param($Data, $Path)
    
    $jsonFile = Join-Path $Path "NetworkInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $Data | ConvertTo-Json -Depth 10 | Out-File -FilePath $jsonFile -Encoding UTF8
    Write-Log "JSON export saved: $jsonFile" "SUCCESS"
    return $jsonFile
}

function Export-ToCSV {
    param($Data, $Path)
    
    $csvFile = Join-Path $Path "NetworkInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
    
    # Flatten for CSV - create one row per adapter
    $csvData = @()
    foreach ($adapter in $Data.NetworkAdapters) {
        $csvData += [PSCustomObject]@{
            CollectionTimestamp = $Data.CollectionTimestamp
            ComputerName = $Data.ComputerName
            AdapterName = $adapter.Name
            AdapterDescription = $adapter.Description
            Status = $adapter.Status
            MACAddress = $adapter.MACAddress
            Speed = $adapter.Speed
            IPv4Addresses = ($adapter.IPv4Addresses -join '; ')
            IPv6Addresses = ($adapter.IPv6Addresses -join '; ')
            DefaultGateway = $adapter.DefaultGateway
            DHCPEnabled = $adapter.DHCPEnabled
            DHCPServer = $adapter.DHCPServer
            DNSServers = ($adapter.DNSServers -join '; ')
            PublicIP = $Data.PublicIPAddress
        }
    }
    
    $csvData | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
    Write-Log "CSV export saved: $csvFile" "SUCCESS"
    return $csvFile
}

function Export-ToXML {
    param($Data, $Path)
    
    $xmlFile = Join-Path $Path "NetworkInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').xml"
    $Data | Export-Clixml -Path $xmlFile -Encoding UTF8
    Write-Log "XML export saved: $xmlFile" "SUCCESS"
    return $xmlFile
}

function Export-ToHTML {
    param($Data, $Path)
    
    $htmlFile = Join-Path $Path "NetworkInfo-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    
    # Build adapter table HTML
    $adapterTableRows = ""
    foreach ($adapter in $Data.NetworkAdapters) {
        $statusColor = if ($adapter.Status -eq 'Up') { '#28a745' } else { '#6c757d' }
        $ipv4Display = if ($adapter.IPv4Addresses) { ($adapter.IPv4Addresses -join '<br>') } else { 'N/A' }
        $dnsDisplay = if ($adapter.DNSServers) { ($adapter.DNSServers -join '<br>') } else { 'N/A' }
        
        $adapterTableRows += @"
        <tr>
            <td>$($adapter.Name)</td>
            <td><span style="color: $statusColor; font-weight: bold;">$($adapter.Status)</span></td>
            <td>$($adapter.MACAddress)</td>
            <td>$ipv4Display</td>
            <td>$($adapter.DefaultGateway)</td>
            <td>$dnsDisplay</td>
            <td>$($adapter.Speed)</td>
        </tr>
"@
    }
    
    # Build WiFi profiles table
    $wifiTableRows = ""
    if ($Data.WiFiProfiles.Count -gt 0) {
        foreach ($profile in $Data.WiFiProfiles) {
            $wifiTableRows += @"
        <tr>
            <td>$($profile.SSID)</td>
            <td>$($profile.Authentication)</td>
            <td>$($profile.Cipher)</td>
            <td>$($profile.Password)</td>
        </tr>
"@
        }
    } else {
        $wifiTableRows = "<tr><td colspan='4' style='text-align: center; color: #999;'>No WiFi profiles found</td></tr>"
    }
    
    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>Network Information Report - $($Data.ComputerName)</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .header { background-color: #0078D4; color: white; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .header h1 { margin: 0; }
        .header p { margin: 5px 0; opacity: 0.9; }
        .section { background-color: white; padding: 20px; margin-bottom: 20px; border-radius: 5px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .section h2 { color: #0078D4; border-bottom: 2px solid #0078D4; padding-bottom: 10px; margin-top: 0; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th { background-color: #f0f0f0; text-align: left; padding: 12px; border-bottom: 2px solid #ddd; font-weight: 600; }
        td { padding: 10px 12px; border-bottom: 1px solid #eee; }
        tr:hover { background-color: #f9f9f9; }
        .summary-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 15px; margin-top: 15px; }
        .summary-item { padding: 15px; background-color: #f8f9fa; border-left: 4px solid #0078D4; border-radius: 3px; }
        .summary-label { font-size: 0.9em; color: #666; margin-bottom: 5px; }
        .summary-value { font-size: 1.2em; font-weight: bold; color: #333; }
        .footer { text-align: center; color: #999; margin-top: 30px; padding: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Network Information Report</h1>
        <p>Computer: $($Data.ComputerName) | FQDN: $($Data.FullyQualifiedDomainName)</p>
        <p>Generated: $($Data.CollectionTimestamp) | Collected by: $($Data.CollectedBy)</p>
    </div>
    
    <div class="section">
        <h2>Network Summary</h2>
        <div class="summary-grid">
            <div class="summary-item">
                <div class="summary-label">Primary IP Address</div>
                <div class="summary-value">$($Data.PrimaryIPv4)</div>
            </div>
            <div class="summary-item">
                <div class="summary-label">Public IP Address</div>
                <div class="summary-value">$($Data.PublicIPAddress)</div>
            </div>
            <div class="summary-item">
                <div class="summary-label">Primary MAC Address</div>
                <div class="summary-value">$($Data.PrimaryMAC)</div>
            </div>
            <div class="summary-item">
                <div class="summary-label">Active Adapters</div>
                <div class="summary-value">$($Data.ActiveAdapters) of $($Data.TotalAdapters)</div>
            </div>
        </div>
    </div>
    
    <div class="section">
        <h2>Network Adapters</h2>
        <table>
            <thead>
                <tr>
                    <th>Adapter Name</th>
                    <th>Status</th>
                    <th>MAC Address</th>
                    <th>IPv4 Address</th>
                    <th>Default Gateway</th>
                    <th>DNS Servers</th>
                    <th>Speed</th>
                </tr>
            </thead>
            <tbody>
                $adapterTableRows
            </tbody>
        </table>
    </div>
    
    <div class="section">
        <h2>WiFi Profiles</h2>
        <table>
            <thead>
                <tr>
                    <th>SSID</th>
                    <th>Authentication</th>
                    <th>Cipher</th>
                    <th>Password</th>
                </tr>
            </thead>
            <tbody>
                $wifiTableRows
            </tbody>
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
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Cyan
        Write-Host "         NETWORK INFORMATION COLLECTOR" -ForegroundColor Cyan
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
    
    # Collect network information
    $networkInfo = Get-NetworkInformation
    
    # Export to requested formats
    $exportedFiles = @()
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'JSON') {
        $exportedFiles += Export-ToJSON -Data $networkInfo -Path (Join-Path $OutputPath 'json')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'CSV') {
        $exportedFiles += Export-ToCSV -Data $networkInfo -Path (Join-Path $OutputPath 'csv')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'XML') {
        $exportedFiles += Export-ToXML -Data $networkInfo -Path (Join-Path $OutputPath 'xml')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'HTML') {
        $exportedFiles += Export-ToHTML -Data $networkInfo -Path (Join-Path $OutputPath 'reports')
    }
    
    # Summary
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host "         COLLECTION COMPLETE" -ForegroundColor Green
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Computer: " -NoNewline
        Write-Host $networkInfo.ComputerName -ForegroundColor Yellow
        Write-Host "Primary IP: " -NoNewline
        Write-Host $networkInfo.PrimaryIPv4 -ForegroundColor Yellow
        Write-Host "Active Adapters: " -NoNewline
        Write-Host "$($networkInfo.ActiveAdapters) of $($networkInfo.TotalAdapters)" -ForegroundColor Yellow
        Write-Host "WiFi Profiles: " -NoNewline
        Write-Host $networkInfo.WiFiProfileCount -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Files created:" -ForegroundColor Cyan
        foreach ($file in $exportedFiles) {
            Write-Host "  $file" -ForegroundColor Gray
        }
        Write-Host ""
    }
    
    Write-Log "Network information collection completed successfully" "SUCCESS"
    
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
