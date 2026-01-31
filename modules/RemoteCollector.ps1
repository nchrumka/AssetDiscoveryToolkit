<#
.SYNOPSIS
    Remote System Collector for Asset Discovery Toolkit
.DESCRIPTION
    Executes toolkit modules on remote computers
    Requires: WinRM enabled, appropriate credentials, network access
.EXAMPLE
    .\RemoteCollector.ps1
    .\RemoteCollector.ps1 -ComputerName PC001,PC002 -Module SystemInfo
.NOTES
    Version: 1.0.0
#>

[CmdletBinding()]
param(
    [string[]]$ComputerName,
    [string]$Module = 'SystemInfo',
    [PSCredential]$Credential,
    [string]$OutputPath = '.\output',
    [switch]$Silent
)

function Write-Log {
    param([string]$Message, [string]$Level = 'INFO')
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $logDir = Join-Path $PSScriptRoot '..\logs'
    if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
    $logFile = Join-Path $logDir "RemoteCollector-$(Get-Date -Format 'yyyyMMdd').log"
    Add-Content -Path $logFile -Value "[$timestamp] [$Level] $Message"
    if (-not $Silent) {
        $color = switch ($Level) { 'ERROR'{'Red'} 'WARN'{'Yellow'} 'SUCCESS'{'Green'} default{'White'} }
        Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
    }
}

function Show-RemoteMenu {
    Clear-Host
    Write-Host "`n======================================================================" -ForegroundColor Cyan
    Write-Host "         REMOTE SYSTEM COLLECTOR" -ForegroundColor Cyan
    Write-Host "======================================================================`n" -ForegroundColor Cyan
    
    Write-Host "This module allows you to collect information from remote computers."
    Write-Host "Requirements:"
    Write-Host "  - WinRM enabled on target computers"
    Write-Host "  - Network connectivity"
    Write-Host "  - Appropriate credentials (if not current user)`n"
    
    Write-Host "Available Modules:" -ForegroundColor Yellow
    Write-Host "  [1] System Information"
    Write-Host "  [2] Network Information"
    Write-Host "  [3] Software Inventory"
    Write-Host "  [4] Security Information"
    Write-Host "  [5] User Information"
    Write-Host "  [6] All Modules (Comprehensive)`n"
    
    $moduleChoice = Read-Host "Select module to run remotely (1-6)"
    
    $moduleMap = @{
        '1' = 'SystemInfo.ps1'
        '2' = 'NetworkInfo.ps1'
        '3' = 'SoftwareInfo.ps1'
        '4' = 'SecurityInfo.ps1'
        '5' = 'UserInfo.ps1'
        '6' = 'ALL'
    }
    
    $selectedModule = $moduleMap[$moduleChoice]
    
    if (-not $selectedModule) {
        Write-Host "Invalid selection" -ForegroundColor Red
        return
    }
    
    Write-Host "`nTarget Computers:" -ForegroundColor Yellow
    Write-Host "  Enter computer names (comma-separated)"
    Write-Host "  Example: PC001, PC002, LAPTOP-ABC123`n"
    
    $computers = Read-Host "Computer names"
    $computerList = $computers -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }
    
    if ($computerList.Count -eq 0) {
        Write-Host "No computers specified" -ForegroundColor Red
        return
    }
    
    Write-Host "`nCredentials:" -ForegroundColor Yellow
    Write-Host "  [1] Use current user credentials"
    Write-Host "  [2] Specify different credentials`n"
    
    $credChoice = Read-Host "Selection (1-2)"
    
    $cred = $null
    if ($credChoice -eq '2') {
        $cred = Get-Credential -Message "Enter credentials for remote computers"
    }
    
    Write-Host "`n======================================================================"
    Write-Host "Starting remote collection..." -ForegroundColor Green
    Write-Host "  Module: $selectedModule"
    Write-Host "  Targets: $($computerList -join ', ')"
    Write-Host "======================================================================`n"
    
    foreach ($computer in $computerList) {
        Write-Host "Processing: $computer" -ForegroundColor Cyan
        
        # Test connectivity
        if (-not (Test-Connection -ComputerName $computer -Count 1 -Quiet)) {
            Write-Log "Cannot reach $computer - skipping" "ERROR"
            continue
        }
        
        # Test WinRM
        try {
            $session = New-PSSession -ComputerName $computer -Credential $cred -ErrorAction Stop
            Write-Log "Connected to $computer" "SUCCESS"
            
            # Copy module to remote system
            $modulePath = Join-Path $PSScriptRoot $selectedModule
            
            if ($selectedModule -eq 'ALL') {
                # Run all modules
                $modules = @('SystemInfo.ps1', 'NetworkInfo.ps1', 'SoftwareInfo.ps1', 'SecurityInfo.ps1', 'UserInfo.ps1')
                foreach ($mod in $modules) {
                    $modPath = Join-Path $PSScriptRoot $mod
                    if (Test-Path $modPath) {
                        Write-Host "  Running $mod..." -ForegroundColor Yellow
                        Invoke-Command -Session $session -FilePath $modPath -ArgumentList '-Silent'
                    }
                }
            } else {
                if (Test-Path $modulePath) {
                    Write-Host "  Executing module..." -ForegroundColor Yellow
                    Invoke-Command -Session $session -FilePath $modulePath -ArgumentList '-Silent'
                    Write-Log "Module executed on $computer" "SUCCESS"
                } else {
                    Write-Log "Module not found: $modulePath" "ERROR"
                }
            }
            
            # Copy results back
            Write-Host "  Retrieving results..." -ForegroundColor Yellow
            $remoteOutput = "C:\Temp\ADT_Output"
            $localOutput = Join-Path $OutputPath "remote\$computer"
            
            if (-not (Test-Path $localOutput)) {
                New-Item -ItemType Directory -Path $localOutput -Force | Out-Null
            }
            
            Copy-Item -FromSession $session -Path "$remoteOutput\*" -Destination $localOutput -Recurse -ErrorAction SilentlyContinue
            
            Remove-PSSession -Session $session
            Write-Host "  Complete!`n" -ForegroundColor Green
            
        } catch {
            Write-Log "Error connecting to $computer : $($_.Exception.Message)" "ERROR"
        }
    }
    
    Write-Host "`n======================================================================"
    Write-Host "Remote collection complete!" -ForegroundColor Green
    Write-Host "Results saved to: $OutputPath\remote\"
    Write-Host "======================================================================`n"
}

# Main execution
if ($ComputerName) {
    # Script mode - parameters provided
    Write-Log "Running in script mode" "INFO"
} else {
    # Interactive mode
    Show-RemoteMenu
}

Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
