# Removes stale Xbox controller Bluetooth pairings from the registry.
# Backs each key up to a .reg file in the same folder before deleting.

$ErrorActionPreference = 'Stop'

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Not elevated — relaunching as admin..." -ForegroundColor Yellow
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoExit","-ExecutionPolicy","Bypass","-File","`"$PSCommandPath`""
    exit
}

$macs = @('f5165ebff9cf','f5165ec1f9cf')
$base = 'SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Devices'
$backupDir = Split-Path -Parent $PSCommandPath
$me = [Security.Principal.WindowsIdentity]::GetCurrent().Name

foreach ($mac in $macs) {
    $regPath = "HKLM:\$base\$mac"
    Write-Host "`n--- $mac ---" -ForegroundColor Cyan

    if (-not (Test-Path $regPath)) {
        Write-Host "  Key does not exist — skipping." -ForegroundColor DarkGray
        continue
    }

    # Take ownership + grant admin full control (needed because key is owned by SYSTEM)
    Write-Host "  Taking ownership..."
    $null = & takeown.exe /F "HKLM\$base\$mac" /A 2>&1
    $null = & reg.exe add "HKLM\$base\$mac" /v __dummy__ /t REG_SZ /d x /f 2>&1  # forces ACL refresh path
    $null = & reg.exe delete "HKLM\$base\$mac" /v __dummy__ /f 2>&1
    $null = & icacls.exe "HKLM\$base\$mac" 2>&1  # no-op probe; real grant below via .NET

    try {
        $key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$base\$mac", [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree, [System.Security.AccessControl.RegistryRights]::TakeOwnership -bor [System.Security.AccessControl.RegistryRights]::ChangePermissions)
        $acl = $key.GetAccessControl()
        $admins = New-Object Security.Principal.SecurityIdentifier([Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
        $acl.SetOwner($admins)
        $key.SetAccessControl($acl)
        $acl = $key.GetAccessControl()
        $rule = New-Object System.Security.AccessControl.RegistryAccessRule($admins, 'FullControl', 'ContainerInherit', 'None', 'Allow')
        $acl.AddAccessRule($rule)
        $key.SetAccessControl($acl)
        $key.Close()
    } catch {
        Write-Host "  Could not adjust ACL: $_" -ForegroundColor Red
        continue
    }

    # Back up to .reg
    $backupFile = Join-Path $backupDir "bthport-$mac-backup.reg"
    Write-Host "  Backing up to $backupFile"
    & reg.exe export "HKLM\$base\$mac" "$backupFile" /y | Out-Null

    # Delete
    Write-Host "  Deleting key..." -ForegroundColor Yellow
    & reg.exe delete "HKLM\$base\$mac" /f | Out-Null

    if (Test-Path $regPath) {
        Write-Host "  FAILED — key still exists." -ForegroundColor Red
    } else {
        Write-Host "  Removed." -ForegroundColor Green
    }
}

Write-Host "`nRestarting Bluetooth service..." -ForegroundColor Cyan
Restart-Service bthserv -Force
Start-Sleep -Seconds 2
Write-Host "Done. Now:" -ForegroundColor Green
Write-Host "  1. Put a controller in pairing mode (hold pair button until Xbox light flashes fast)"
Write-Host "  2. Settings -> Bluetooth & devices -> Add device -> Bluetooth"
Write-Host "  3. Pick 'Xbox Wireless Controller' when it appears"
Write-Host "`nPress any key to close..."
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
