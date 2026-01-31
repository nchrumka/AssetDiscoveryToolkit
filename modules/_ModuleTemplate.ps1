<#
.SYNOPSIS
    [Module Name] for Asset Discovery Toolkit

.DESCRIPTION
    [Detailed description of what this module collects]
    
    Example collections:
    - Item 1
    - Item 2
    - Item 3

.PARAMETER OutputFormat
    Specify output format: JSON, CSV, XML, HTML, or ALL (default)

.PARAMETER OutputPath
    Custom output directory (default: .\output)

.PARAMETER Silent
    Suppress console output

.EXAMPLE
    .\MyModule.ps1
    .\MyModule.ps1 -OutputFormat JSON
    .\MyModule.ps1 -OutputPath "C:\Reports" -Silent

.NOTES
    Version:        1.0.0
    Author:         [Your Name/Team]
    Creation Date:  [Date]
    Purpose:        [Specific use case]
    Prerequisites:  [Any special requirements]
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
    <#
    .SYNOPSIS
        Logging function with timestamp and level
    #>
    param(
        [string]$Message,
        [string]$Level = 'INFO'
    )
    
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $logMessage = "[$timestamp] [$Level] $Message"
    
    # Create logs directory if it doesn't exist
    $logDir = Join-Path $PSScriptRoot '..\logs'
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }
    
    # Log to file
    $logFile = Join-Path $logDir "MyModule-$(Get-Date -Format 'yyyyMMdd').log"
    Add-Content -Path $logFile -Value $logMessage
    
    # Console output (if not silent)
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
    <#
    .SYNOPSIS
        Check if running with administrator privileges
    #>
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-MyCustomInformation {
    <#
    .SYNOPSIS
        Main data collection function
    .DESCRIPTION
        Replace this with your actual data collection logic
    #>
    Write-Log "Starting custom information collection..." "INFO"
    
    try {
        # TODO: Replace with your data collection logic
        # Example:
        # $data = Get-SomeWindowsComponent
        
        # Build your custom object with collected data
        $customInfo = [PSCustomObject]@{
            # Standard metadata (always include these)
            CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            ToolkitVersion = '1.0.0'
            CollectedBy = $env:USERNAME
            ComputerName = $env:COMPUTERNAME
            
            # Your custom fields
            CustomField1 = "Value1"
            CustomField2 = "Value2"
            CustomDataArray = @(
                [PSCustomObject]@{ Name = "Item1"; Value = "Data1" }
                [PSCustomObject]@{ Name = "Item2"; Value = "Data2" }
            )
        }
        
        Write-Log "Custom information collected successfully" "SUCCESS"
        return $customInfo
        
    } catch {
        Write-Log "Error collecting custom information: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Export-ToJSON {
    <#
    .SYNOPSIS
        Export data to JSON format
    #>
    param($Data, $Path)
    
    $jsonFile = Join-Path $Path "MyModule-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $Data | ConvertTo-Json -Depth 10 | Out-File -FilePath $jsonFile -Encoding UTF8
    Write-Log "JSON export saved: $jsonFile" "SUCCESS"
    return $jsonFile
}

function Export-ToCSV {
    <#
    .SYNOPSIS
        Export data to CSV format
    #>
    param($Data, $Path)
    
    $csvFile = Join-Path $Path "MyModule-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
    
    # Flatten your data structure for CSV
    # Adjust based on your data structure
    $flatData = [PSCustomObject]@{
        CollectionTimestamp = $Data.CollectionTimestamp
        ComputerName = $Data.ComputerName
        CustomField1 = $Data.CustomField1
        CustomField2 = $Data.CustomField2
        # Add more fields as needed
    }
    
    $flatData | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
    Write-Log "CSV export saved: $csvFile" "SUCCESS"
    return $csvFile
}

function Export-ToXML {
    <#
    .SYNOPSIS
        Export data to XML format
    #>
    param($Data, $Path)
    
    $xmlFile = Join-Path $Path "MyModule-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').xml"
    $Data | Export-Clixml -Path $xmlFile -Encoding UTF8
    Write-Log "XML export saved: $xmlFile" "SUCCESS"
    return $xmlFile
}

function Export-ToHTML {
    <#
    .SYNOPSIS
        Export data to HTML report format
    #>
    param($Data, $Path)
    
    $htmlFile = Join-Path $Path "MyModule-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    
    # Build HTML content - customize based on your data
    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>Custom Module Report - $($Data.ComputerName)</title>
    <style>
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            margin: 20px; 
            background-color: #f5f5f5; 
        }
        .header { 
            background-color: #0078D4; 
            color: white; 
            padding: 20px; 
            border-radius: 5px; 
            margin-bottom: 20px; 
        }
        .header h1 { margin: 0; }
        .header p { margin: 5px 0; opacity: 0.9; }
        .section { 
            background-color: white; 
            padding: 20px; 
            margin-bottom: 20px; 
            border-radius: 5px; 
            box-shadow: 0 2px 4px rgba(0,0,0,0.1); 
        }
        .section h2 { 
            color: #0078D4; 
            border-bottom: 2px solid #0078D4; 
            padding-bottom: 10px; 
            margin-top: 0; 
        }
        table { 
            width: 100%; 
            border-collapse: collapse; 
            margin-top: 15px; 
        }
        th { 
            background-color: #f0f0f0; 
            text-align: left; 
            padding: 12px; 
            border-bottom: 2px solid #ddd; 
        }
        td { 
            padding: 10px 12px; 
            border-bottom: 1px solid #eee; 
        }
        tr:hover { background-color: #f9f9f9; }
        .label { font-weight: bold; width: 40%; color: #333; }
        .value { color: #666; }
        .footer { 
            text-align: center; 
            color: #999; 
            margin-top: 30px; 
            padding: 20px; 
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Custom Module Report</h1>
        <p>Computer: $($Data.ComputerName) | Generated: $($Data.CollectionTimestamp)</p>
        <p>Asset Discovery Toolkit v$($Data.ToolkitVersion) | Collected by: $($Data.CollectedBy)</p>
    </div>
    
    <div class="section">
        <h2>Summary</h2>
        <table>
            <tr>
                <td class="label">Custom Field 1</td>
                <td class="value">$($Data.CustomField1)</td>
            </tr>
            <tr>
                <td class="label">Custom Field 2</td>
                <td class="value">$($Data.CustomField2)</td>
            </tr>
        </table>
    </div>
    
    <div class="section">
        <h2>Detailed Data</h2>
        <table>
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Value</th>
                </tr>
            </thead>
            <tbody>
"@
    
    # Add table rows from your data array
    foreach ($item in $Data.CustomDataArray) {
        $html += @"
                <tr>
                    <td>$($item.Name)</td>
                    <td>$($item.Value)</td>
                </tr>
"@
    }
    
    $html += @"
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
    # Display banner
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Cyan
        Write-Host "         CUSTOM MODULE NAME" -ForegroundColor Cyan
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
    
    # Collect your custom information
    $customInfo = Get-MyCustomInformation
    
    # Export to requested formats
    $exportedFiles = @()
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'JSON') {
        $exportedFiles += Export-ToJSON -Data $customInfo -Path (Join-Path $OutputPath 'json')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'CSV') {
        $exportedFiles += Export-ToCSV -Data $customInfo -Path (Join-Path $OutputPath 'csv')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'XML') {
        $exportedFiles += Export-ToXML -Data $customInfo -Path (Join-Path $OutputPath 'xml')
    }
    
    if ($OutputFormat -eq 'ALL' -or $OutputFormat -eq 'HTML') {
        $exportedFiles += Export-ToHTML -Data $customInfo -Path (Join-Path $OutputPath 'reports')
    }
    
    # Summary output
    if (-not $Silent) {
        Write-Host ""
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host "         COLLECTION COMPLETE" -ForegroundColor Green
        Write-Host "======================================================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Computer: " -NoNewline
        Write-Host $customInfo.ComputerName -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Files created:" -ForegroundColor Cyan
        foreach ($file in $exportedFiles) {
            Write-Host "  $file" -ForegroundColor Gray
        }
        Write-Host ""
    }
    
    Write-Log "Custom module collection completed successfully" "SUCCESS"
    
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

<#
================================================================================
MODULE DEVELOPMENT NOTES
================================================================================

1. GETTING STARTED
   - Copy this template to create your new module
   - Rename the file appropriately (e.g., PrinterInventory.ps1)
   - Update all "MyModule" references to your module name

2. DATA COLLECTION
   - Implement Get-MyCustomInformation function
   - Use standard PowerShell cmdlets (Get-CimInstance, Get-WmiObject, etc.)
   - Always include error handling (try-catch blocks)

3. TESTING YOUR MODULE
   - Test with both Standard User and Administrator privileges
   - Verify all output formats generate correctly
   - Check log files for errors
   - Validate data accuracy

4. INTEGRATION
   - Module will auto-appear in Custom Module Runner (option 8)
   - To add to main menu, edit AssetToolkit.bat
   - Update README.md with module description

5. BEST PRACTICES
   - Follow consistent naming conventions
   - Include comprehensive error handling
   - Log all significant operations
   - Test on multiple systems before deployment
   - Document any special requirements or prerequisites

6. COMMON DATA SOURCES
   - Win32_* Classes: Get-CimInstance Win32_[Component]
   - Registry: Get-ItemProperty "HKLM:\Path\To\Key"
   - Files: Get-ChildItem, Get-Content
   - Network: Get-Net* cmdlets
   - Services: Get-Service
   - Processes: Get-Process

7. TROUBLESHOOTING
   - Check logs: .\logs\MyModule-*.log
   - Run with -Verbose flag for detailed output
   - Test data collection function independently
   - Verify permissions for data sources

================================================================================
#>
