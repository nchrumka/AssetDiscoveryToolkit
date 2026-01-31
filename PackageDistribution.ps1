<#
.SYNOPSIS
    Distribution Package Builder for Asset Discovery Toolkit

.DESCRIPTION
    Creates distributable packages of the toolkit for team deployment.
    Options include:
    - Full package with all modules
    - Minimal package (core modules only)
    - Custom package (selected modules)
    - USB-ready package
    - Network share package

.PARAMETER PackageType
    Type of package to create: Full, Minimal, Custom

.PARAMETER OutputPath
    Where to create the distribution package

.PARAMETER IncludeModules
    Specific modules to include (for Custom package type)

.PARAMETER TeamName
    Team or department name for package customization

.EXAMPLE
    .\PackageDistribution.ps1 -PackageType Full
    .\PackageDistribution.ps1 -PackageType Custom -IncludeModules @('SystemInfo','NetworkInfo')

.NOTES
    Version:        1.0.0
    Author:         Michigan Medicine HITS - Device Lifecycle Management
    Purpose:        Team distribution and deployment
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('Full','Minimal','Custom')]
    [string]$PackageType = 'Full',
    
    [Parameter(Mandatory=$false)]
    [string]$OutputPath = '.\Distribution',
    
    [Parameter(Mandatory=$false)]
    [string[]]$IncludeModules,
    
    [Parameter(Mandatory=$false)]
    [string]$TeamName = "Device Lifecycle Management"
)

function Write-PackageLog {
    param([string]$Message, [string]$Level = 'INFO')
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $color = switch ($Level) { 
        'ERROR' { 'Red' } 
        'WARN' { 'Yellow' } 
        'SUCCESS' { 'Green' } 
        default { 'Cyan' } 
    }
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
}

function New-DistributionPackage {
    Write-PackageLog "==================================================================="
    Write-PackageLog "    ASSET DISCOVERY TOOLKIT - DISTRIBUTION PACKAGE BUILDER"
    Write-PackageLog "==================================================================="
    Write-PackageLog ""
    
    # Create timestamp for package
    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $packageName = "AssetDiscoveryToolkit-$PackageType-$timestamp"
    $packagePath = Join-Path $OutputPath $packageName
    
    Write-PackageLog "Creating package: $packageName" "INFO"
    Write-PackageLog "Package type: $PackageType" "INFO"
    Write-PackageLog "Output path: $packagePath" "INFO"
    Write-PackageLog ""
    
    # Create package directory structure
    Write-PackageLog "Creating directory structure..." "INFO"
    $directories = @(
        $packagePath,
        (Join-Path $packagePath 'modules'),
        (Join-Path $packagePath 'config'),
        (Join-Path $packagePath 'output'),
        (Join-Path $packagePath 'output\json'),
        (Join-Path $packagePath 'output\csv'),
        (Join-Path $packagePath 'output\xml'),
        (Join-Path $packagePath 'output\reports'),
        (Join-Path $packagePath 'logs'),
        (Join-Path $packagePath 'docs'),
        (Join-Path $packagePath 'templates')
    )
    
    foreach ($dir in $directories) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
        }
    }
    
    # Copy core files
    Write-PackageLog "Copying core files..." "INFO"
    $coreFiles = @(
        'AssetToolkit.bat',
        'README.md',
        'USAGE_GUIDE.md',
        'LICENSE.md'
    )
    
    foreach ($file in $coreFiles) {
        if (Test-Path $file) {
            Copy-Item -Path $file -Destination $packagePath -Force
            Write-PackageLog "  Copied: $file" "SUCCESS"
        }
    }
    
    # Copy configuration
    Write-PackageLog "Copying configuration files..." "INFO"
    Copy-Item -Path "config\*" -Destination (Join-Path $packagePath 'config') -Force -Recurse
    
    # Determine which modules to include
    $modulesToInclude = @()
    
    switch ($PackageType) {
        'Full' {
            $modulesToInclude = Get-ChildItem -Path "modules\*.ps1" | Where-Object { $_.Name -notlike '_*' }
        }
        'Minimal' {
            $modulesToInclude = Get-ChildItem -Path "modules\*.ps1" | 
                Where-Object { $_.Name -in @('SystemInfo.ps1', 'NetworkInfo.ps1') }
        }
        'Custom' {
            if ($IncludeModules) {
                $modulesToInclude = Get-ChildItem -Path "modules\*.ps1" | 
                    Where-Object { $_.BaseName -in $IncludeModules }
            } else {
                Write-PackageLog "No modules specified for Custom package" "ERROR"
                return
            }
        }
    }
    
    # Copy modules
    Write-PackageLog "Copying modules..." "INFO"
    foreach ($module in $modulesToInclude) {
        Copy-Item -Path $module.FullName -Destination (Join-Path $packagePath 'modules') -Force
        Write-PackageLog "  Included: $($module.Name)" "SUCCESS"
    }
    
    # Always copy module template
    if (Test-Path "modules\_ModuleTemplate.ps1") {
        Copy-Item -Path "modules\_ModuleTemplate.ps1" -Destination (Join-Path $packagePath 'modules') -Force
        Write-PackageLog "  Included: _ModuleTemplate.ps1" "SUCCESS"
    }
    
    # Create deployment guide
    Write-PackageLog "Creating deployment guide..." "INFO"
    $deploymentGuide = @"
# Asset Discovery Toolkit - Deployment Guide
## Package Information

**Package Type:** $PackageType
**Created:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
**Created By:** $env:USERNAME
**Team:** $TeamName
**Version:** 1.0.0

## Quick Deployment

### For USB Drive Deployment
1. Copy entire folder to USB drive root
2. Distribute USB drives to team members
3. Users run AssetToolkit.bat from USB

### For Network Share Deployment
1. Copy entire folder to network share (e.g., \\\\server\\share\\AssetToolkit)
2. Grant team members read access
3. Users can run directly from network or copy to local drive

## Included Modules

$($modulesToInclude | ForEach-Object { "- $($_.BaseName)`n" })

## First Use Instructions

1. **Navigate** to toolkit folder
2. **Run** AssetToolkit.bat (right-click → Run as administrator for full features)
3. **Select** desired collection module
4. **Review** output in output\ folder

## Support

- **Documentation:** See README.md and USAGE_GUIDE.md
- **Team Contact:** $TeamName
- **Issues:** Report via internal ticketing system

## Customization

To add custom modules:
1. Copy modules\_ModuleTemplate.ps1
2. Rename and customize
3. Test thoroughly
4. Redistribute updated package

## Version History

- v1.0.0 - Initial deployment package

---
**Michigan Medicine HITS - Device Lifecycle Management**
"@
    
    $deploymentGuide | Out-File -FilePath (Join-Path $packagePath 'DEPLOYMENT_GUIDE.md') -Encoding UTF8
    
    # Create README specific to this package
    Write-PackageLog "Creating package README..." "INFO"
    $packageReadme = @"
# Asset Discovery Toolkit - $PackageType Package

This is a **$PackageType** distribution package of the Asset Discovery Toolkit.

## Package Contents

- **Type:** $PackageType
- **Modules Included:** $($modulesToInclude.Count)
- **Created:** $(Get-Date -Format 'yyyy-MM-dd')
- **For:** $TeamName

## Quick Start

1. **Insert USB or navigate to package location**
2. **Double-click AssetToolkit.bat**
3. **Select module and collect data**
4. **View results in output folder**

## Documentation

- **README.md** - Full toolkit overview
- **USAGE_GUIDE.md** - Comprehensive usage instructions
- **DEPLOYMENT_GUIDE.md** - Deployment and distribution guide

## Support

For assistance, contact $TeamName or refer to documentation.

---
Michigan Medicine HITS - Device Lifecycle Management
"@
    
    $packageReadme | Out-File -FilePath (Join-Path $packagePath 'PACKAGE_README.txt') -Encoding UTF8
    
    # Create ZIP archive
    Write-PackageLog "Creating ZIP archive..." "INFO"
    $zipPath = "$packagePath.zip"
    
    try {
        Compress-Archive -Path $packagePath -DestinationPath $zipPath -Force
        Write-PackageLog "ZIP archive created: $zipPath" "SUCCESS"
    } catch {
        Write-PackageLog "Warning: Could not create ZIP archive: $($_.Exception.Message)" "WARN"
    }
    
    # Generate distribution manifest
    $manifest = [PSCustomObject]@{
        PackageName = $packageName
        PackageType = $PackageType
        CreationDate = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        CreatedBy = $env:USERNAME
        TeamName = $TeamName
        ToolkitVersion = '1.0.0'
        ModulesIncluded = $modulesToInclude.BaseName
        PackagePath = $packagePath
        ZipPath = if (Test-Path $zipPath) { $zipPath } else { "Not created" }
        FileCount = (Get-ChildItem -Path $packagePath -Recurse -File).Count
        TotalSizeMB = [math]::Round((Get-ChildItem -Path $packagePath -Recurse | 
            Measure-Object -Property Length -Sum).Sum / 1MB, 2)
    }
    
    $manifest | ConvertTo-Json -Depth 10 | Out-File -FilePath (Join-Path $packagePath 'manifest.json') -Encoding UTF8
    
    # Summary
    Write-PackageLog ""
    Write-PackageLog "==================================================================="
    Write-PackageLog "    PACKAGE CREATION COMPLETE"
    Write-PackageLog "==================================================================="
    Write-PackageLog ""
    Write-PackageLog "Package Details:" "INFO"
    Write-PackageLog "  Name: $packageName" "INFO"
    Write-PackageLog "  Location: $packagePath" "INFO"
    Write-PackageLog "  Modules: $($modulesToInclude.Count)" "INFO"
    Write-PackageLog "  Total Files: $($manifest.FileCount)" "INFO"
    Write-PackageLog "  Size: $($manifest.TotalSizeMB) MB" "INFO"
    
    if (Test-Path $zipPath) {
        Write-PackageLog "  ZIP Archive: $zipPath" "SUCCESS"
    }
    
    Write-PackageLog ""
    Write-PackageLog "Next Steps:" "INFO"
    Write-PackageLog "  1. Test package on clean system" "INFO"
    Write-PackageLog "  2. Review DEPLOYMENT_GUIDE.md" "INFO"
    Write-PackageLog "  3. Distribute to team members" "INFO"
    Write-PackageLog ""
    
    # Open package folder
    Start-Process explorer.exe -ArgumentList $packagePath
}

# Main execution
try {
    New-DistributionPackage
} catch {
    Write-PackageLog "FATAL ERROR: $($_.Exception.Message)" "ERROR"
    Write-PackageLog "Stack Trace: $($_.ScriptStackTrace)" "ERROR"
    exit 1
}
