<#
.SYNOPSIS
    Security Information Collector for Asset Discovery Toolkit

.DESCRIPTION
    Collects security configuration including:
    - BitLocker status and recovery keys (admin only)
    - TPM information
    - Certificate store inventory
    - Windows Defender settings
    - Firewall configuration
    - Security policies

.NOTES
    Version:        1.0.0
    Author:         Michigan Medicine HITS - Device Lifecycle Management
    Requires:       Administrator privileges for BitLocker keys
#>

[CmdletBinding()]
param(
    [ValidateSet('JSON','CSV','XML','HTML','ALL')]
    [string]$OutputFormat = 'ALL',
    [string]$OutputPath = '.\output',
    [switch]$Silent
)

function Write-Log {
    param([string]$Message, [string]$Level = 'INFO')
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $logDir = Join-Path $PSScriptRoot '..\logs'
    if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
    $logFile = Join-Path $logDir "SecurityInfo-$(Get-Date -Format 'yyyyMMdd').log"
    Add-Content -Path $logFile -Value "[$timestamp] [$Level] $Message"
    if (-not $Silent) {
        $color = switch ($Level) { 'ERROR' { 'Red' } 'WARN' { 'Yellow' } 'SUCCESS' { 'Green' } default { 'White' } }
        Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
    }
}

function Test-AdminPrivilege {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-BitLockerInformation {
    $isAdmin = Test-AdminPrivilege
    
    if (-not $isAdmin) {
        Write-Log "BitLocker information requires administrator privileges" "WARN"
        return @{
            Status = "Requires Administrator"
            Volumes = @()
        }
    }
    
    try {
        $volumes = Get-BitLockerVolume -ErrorAction SilentlyContinue
        $bitlockerInfo = @()
        
        foreach ($vol in $volumes) {
            $recoveryKeys = @()
            foreach ($keyProtector in $vol.KeyProtector) {
                if ($keyProtector.KeyProtectorType -eq 'RecoveryPassword') {
                    $recoveryKeys += $keyProtector.RecoveryPassword
                }
            }
            
            $bitlockerInfo += [PSCustomObject]@{
                MountPoint = $vol.MountPoint
                VolumeStatus = $vol.VolumeStatus
                EncryptionPercentage = $vol.EncryptionPercentage
                EncryptionMethod = $vol.EncryptionMethod
                ProtectionStatus = $vol.ProtectionStatus
                RecoveryKeys = $recoveryKeys
            }
        }
        
        Write-Log "BitLocker information collected for $($volumes.Count) volumes" "INFO"
        return @{
            Status = "Collected"
            Volumes = $bitlockerInfo
        }
    } catch {
        Write-Log "Error collecting BitLocker information: $($_.Exception.Message)" "ERROR"
        return @{
            Status = "Error: $($_.Exception.Message)"
            Volumes = @()
        }
    }
}

function Get-TPMInformation {
    try {
        $tpm = Get-Tpm -ErrorAction SilentlyContinue
        if ($tpm) {
            return [PSCustomObject]@{
                Present = $tpm.TpmPresent
                Ready = $tpm.TpmReady
                Enabled = $tpm.TpmEnabled
                Activated = $tpm.TpmActivated
                Owned = $tpm.TpmOwned
                ManufacturerVersion = $tpm.ManufacturerVersion
                ManufacturerVersionInfo = $tpm.ManufacturerVersionInfo
            }
        }
        return $null
    } catch {
        Write-Log "Error collecting TPM information: $($_.Exception.Message)" "WARN"
        return $null
    }
}

function Get-CertificateInformation {
    try {
        $stores = @('My', 'Root', 'CA', 'TrustedPublisher')
        $certificates = @()
        
        foreach ($storeName in $stores) {
            $store = New-Object System.Security.Cryptography.X509Certificates.X509Store($storeName, 'CurrentUser')
            $store.Open('ReadOnly')
            
            foreach ($cert in $store.Certificates) {
                $certificates += [PSCustomObject]@{
                    Subject = $cert.Subject
                    Issuer = $cert.Issuer
                    Thumbprint = $cert.Thumbprint
                    NotBefore = $cert.NotBefore
                    NotAfter = $cert.NotAfter
                    FriendlyName = $cert.FriendlyName
                    Store = $storeName
                }
            }
            $store.Close()
        }
        
        Write-Log "Collected $($certificates.Count) certificates" "INFO"
        return $certificates
    } catch {
        Write-Log "Error collecting certificates: $($_.Exception.Message)" "WARN"
        return @()
    }
}

function Get-DefenderInformation {
    try {
        $defender = Get-MpComputerStatus -ErrorAction SilentlyContinue
        if ($defender) {
            return [PSCustomObject]@{
                AntivirusEnabled = $defender.AntivirusEnabled
                AntispywareEnabled = $defender.AntispywareEnabled
                RealTimeProtectionEnabled = $defender.RealTimeProtectionEnabled
                OnAccessProtectionEnabled = $defender.OnAccessProtectionEnabled
                IoavProtectionEnabled = $defender.IoavProtectionEnabled
                BehaviorMonitorEnabled = $defender.BehaviorMonitorEnabled
                AntivirusSignatureLastUpdated = $defender.AntivirusSignatureLastUpdated
                QuickScanAge = $defender.QuickScanAge
                FullScanAge = $defender.FullScanAge
            }
        }
        return $null
    } catch {
        Write-Log "Error collecting Windows Defender information: $($_.Exception.Message)" "WARN"
        return $null
    }
}

function Get-FirewallInformation {
    try {
        $profiles = Get-NetFirewallProfile
        $firewallInfo = @()
        
        foreach ($profile in $profiles) {
            $firewallInfo += [PSCustomObject]@{
                Profile = $profile.Name
                Enabled = $profile.Enabled
                DefaultInboundAction = $profile.DefaultInboundAction
                DefaultOutboundAction = $profile.DefaultOutboundAction
                AllowInboundRules = $profile.AllowInboundRules
                LogFileName = $profile.LogFileName
            }
        }
        
        return $firewallInfo
    } catch {
        Write-Log "Error collecting firewall information: $($_.Exception.Message)" "WARN"
        return @()
    }
}

function Get-SecurityInformation {
    Write-Log "Starting security information collection..." "INFO"
    
    $bitLocker = Get-BitLockerInformation
    $tpm = Get-TPMInformation
    $certificates = Get-CertificateInformation
    $defender = Get-DefenderInformation
    $firewall = Get-FirewallInformation
    
    $securityInfo = [PSCustomObject]@{
        CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        ToolkitVersion = '1.0.0'
        CollectedBy = $env:USERNAME
        CollectedAsAdmin = Test-AdminPrivilege
        ComputerName = $env:COMPUTERNAME
        
        BitLocker = $bitLocker
        TPM = $tpm
        Certificates = $certificates
        CertificateCount = $certificates.Count
        WindowsDefender = $defender
        Firewall = $firewall
        
        UAC = [PSCustomObject]@{
            Enabled = (Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System -Name EnableLUA).EnableLUA
        }
    }
    
    Write-Log "Security information collected successfully" "SUCCESS"
    return $securityInfo
}

function Export-ToJSON { param($Data, $Path)
    $file = Join-Path $Path "SecurityInfo-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $Data | ConvertTo-Json -Depth 10 | Out-File $file -Encoding UTF8
    Write-Log "JSON: $file" "SUCCESS"
    return $file
}

function Export-ToHTML { param($Data, $Path)
    $file = Join-Path $Path "SecurityInfo-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    @"
<!DOCTYPE html>
<html><head><title>Security Report - $($Data.ComputerName)</title>
<style>body{font-family:'Segoe UI',sans-serif;margin:20px;background:#f5f5f5;}
.header{background:#0078D4;color:white;padding:20px;border-radius:5px;margin-bottom:20px;}
.section{background:white;padding:20px;margin-bottom:20px;border-radius:5px;box-shadow:0 2px 4px rgba(0,0,0,0.1);}
.warning{background:#fff3cd;border-left:4px solid #ffc107;padding:15px;margin:10px 0;}
</style></head><body>
<div class="header"><h1>Security Information Report</h1>
<p>Computer: $($Data.ComputerName) | Admin: $($Data.CollectedAsAdmin) | Time: $($Data.CollectionTimestamp)</p></div>
<div class="section"><h2>BitLocker Status</h2>
<p><strong>Status:</strong> $($Data.BitLocker.Status)</p>
<p><strong>Protected Volumes:</strong> $($Data.BitLocker.Volumes.Count)</p></div>
<div class="section"><h2>Windows Defender</h2>
<p><strong>Real-Time Protection:</strong> $($Data.WindowsDefender.RealTimeProtectionEnabled)</p>
<p><strong>Signature Updated:</strong> $($Data.WindowsDefender.AntivirusSignatureLastUpdated)</p></div>
<div class="section"><h2>Certificates</h2><p><strong>Total:</strong> $($Data.CertificateCount)</p></div>
</body></html>
"@ | Out-File $file -Encoding UTF8
    Write-Log "HTML: $file" "SUCCESS"
    return $file
}

try {
    if (-not $Silent) {
        Write-Host "`n======================================================================"
        Write-Host "         SECURITY INFORMATION COLLECTOR" -ForegroundColor Cyan
        Write-Host "======================================================================`n"
    }
    
    foreach ($dir in @('json','csv','xml','reports')) {
        $path = Join-Path $OutputPath $dir
        if (-not (Test-Path $path)) { New-Item -ItemType Directory -Path $path -Force | Out-Null }
    }
    
    $secInfo = Get-SecurityInformation
    $files = @()
    
    if ($OutputFormat -in @('ALL','JSON')) { $files += Export-ToJSON $secInfo (Join-Path $OutputPath 'json') }
    if ($OutputFormat -in @('ALL','HTML')) { $files += Export-ToHTML $secInfo (Join-Path $OutputPath 'reports') }
    
    if (-not $Silent) {
        Write-Host "`n======================================================================" -ForegroundColor Green
        Write-Host "Files created:" -ForegroundColor Cyan
        $files | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
        Write-Host ""
    }
} catch {
    Write-Log "Fatal error: $($_.Exception.Message)" "ERROR"
    exit 1
}
