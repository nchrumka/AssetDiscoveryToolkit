<#
.SYNOPSIS
    User Information Collector for Asset Discovery Toolkit
.DESCRIPTION
    Collects user account and profile information
.NOTES
    Version: 1.0.0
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
    $logFile = Join-Path $logDir "UserInfo-$(Get-Date -Format 'yyyyMMdd').log"
    Add-Content -Path $logFile -Value "[$timestamp] [$Level] $Message"
    if (-not $Silent) {
        $color = switch ($Level) { 'ERROR'{'Red'} 'WARN'{'Yellow'} 'SUCCESS'{'Green'} default{'White'} }
        Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
    }
}

function Get-UserInformation {
    Write-Log "Collecting user information..." "INFO"
    
    $localUsers = Get-LocalUser | ForEach-Object {
        [PSCustomObject]@{
            Name = $_.Name
            FullName = $_.FullName
            Enabled = $_.Enabled
            LastLogon = $_.LastLogon
            PasswordLastSet = $_.PasswordLastSet
            PasswordRequired = $_.PasswordRequired
            Description = $_.Description
            SID = $_.SID
        }
    }
    
    $userProfiles = Get-CimInstance Win32_UserProfile | Where-Object { -not $_.Special } | ForEach-Object {
        try {
            $sid = New-Object System.Security.Principal.SecurityIdentifier($_.SID)
            $userName = $sid.Translate([System.Security.Principal.NTAccount]).Value
        } catch {
            $userName = "Unknown"
        }
        
        [PSCustomObject]@{
            UserName = $userName
            LocalPath = $_.LocalPath
            LastUseTime = $_.LastUseTime
            Loaded = $_.Loaded
            SID = $_.SID
        }
    }
    
    $currentUser = [PSCustomObject]@{
        UserName = $env:USERNAME
        UserDomain = $env:USERDOMAIN
        UserProfile = $env:USERPROFILE
        ComputerName = $env:COMPUTERNAME
    }
    
    $loggedOnUsers = @()
    try {
        $sessions = query user 2>$null
        if ($sessions) {
            $sessions | Select-Object -Skip 1 | ForEach-Object {
                if ($_ -match '^\s*(\S+)\s+(\S+)\s+(\d+)\s+(\S+)') {
                    $loggedOnUsers += [PSCustomObject]@{
                        UserName = $matches[1]
                        SessionName = $matches[2]
                        ID = $matches[3]
                        State = $matches[4]
                    }
                }
            }
        }
    } catch {}
    
    return [PSCustomObject]@{
        CollectionTimestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        ToolkitVersion = '1.0.0'
        CollectedBy = $env:USERNAME
        ComputerName = $env:COMPUTERNAME
        CurrentUser = $currentUser
        LocalUsers = $localUsers
        UserProfiles = $userProfiles
        LoggedOnUsers = $loggedOnUsers
        LocalUserCount = $localUsers.Count
        ProfileCount = $userProfiles.Count
    }
}

function Export-ToJSON { param($Data, $Path)
    $file = Join-Path $Path "UserInfo-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $Data | ConvertTo-Json -Depth 10 | Out-File $file -Encoding UTF8
    Write-Log "JSON: $file" "SUCCESS"
    return $file
}

function Export-ToHTML { param($Data, $Path)
    $file = Join-Path $Path "UserInfo-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    $userRows = ($Data.LocalUsers | ForEach-Object { 
        "<tr><td>$($_.Name)</td><td>$($_.Enabled)</td><td>$($_.LastLogon)</td></tr>" 
    }) -join "`n"
    
    @"
<!DOCTYPE html>
<html><head><title>User Information - $($Data.ComputerName)</title>
<style>body{font-family:'Segoe UI',sans-serif;margin:20px;background:#f5f5f5;}
.header{background:#0078D4;color:white;padding:20px;border-radius:5px;margin-bottom:20px;}
.section{background:white;padding:20px;margin-bottom:20px;border-radius:5px;box-shadow:0 2px 4px rgba(0,0,0,0.1);}
table{width:100%;border-collapse:collapse;margin-top:15px;}
th{background:#f0f0f0;text-align:left;padding:12px;border-bottom:2px solid #ddd;}
td{padding:10px 12px;border-bottom:1px solid #eee;}
tr:hover{background:#f9f9f9;}
</style></head><body>
<div class="header"><h1>User Information Report</h1>
<p>Computer: $($Data.ComputerName) | Current User: $($Data.CurrentUser.UserName) | Time: $($Data.CollectionTimestamp)</p></div>
<div class="section"><h2>Summary</h2>
<p><strong>Local Users:</strong> $($Data.LocalUserCount)</p>
<p><strong>User Profiles:</strong> $($Data.ProfileCount)</p></div>
<div class="section"><h2>Local Users</h2>
<table><tr><th>Name</th><th>Enabled</th><th>Last Logon</th></tr>$userRows</table></div>
</body></html>
"@ | Out-File $file -Encoding UTF8
    Write-Log "HTML: $file" "SUCCESS"
    return $file
}

try {
    if (-not $Silent) {
        Write-Host "`n======================================================================"
        Write-Host "         USER INFORMATION COLLECTOR" -ForegroundColor Cyan
        Write-Host "======================================================================`n"
    }
    
    foreach ($dir in @('json','csv','xml','reports')) {
        $path = Join-Path $OutputPath $dir
        if (-not (Test-Path $path)) { New-Item -ItemType Directory -Path $path -Force | Out-Null }
    }
    
    $userInfo = Get-UserInformation
    $files = @()
    
    if ($OutputFormat -in @('ALL','JSON')) { $files += Export-ToJSON $userInfo (Join-Path $OutputPath 'json') }
    if ($OutputFormat -in @('ALL','HTML')) { $files += Export-ToHTML $userInfo (Join-Path $OutputPath 'reports') }
    
    if (-not $Silent) {
        Write-Host "`n======================================================================" -ForegroundColor Green
        Write-Host "Users: $($userInfo.LocalUserCount)" -ForegroundColor Yellow
        Write-Host "Files created:" -ForegroundColor Cyan
        $files | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
        Write-Host ""
    }
} catch {
    Write-Log "Fatal error: $($_.Exception.Message)" "ERROR"
    exit 1
}
