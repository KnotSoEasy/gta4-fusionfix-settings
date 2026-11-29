# Sets up Ctrl+Alt+D to minimize / restore GTA IV (Win+D "Show desktop" doesn't work while the game has focus).
# Run it once: right-click this file > Run with PowerShell. Run it with -Uninstall to remove it again.
param([switch]$Uninstall)

$dir  = Join-Path $env:LOCALAPPDATA 'GTA4 Minimize Hotkey'
$lnk  = Join-Path ([Environment]::GetFolderPath('Programs')) 'Minimize GTA IV.lnk'

if ($Uninstall) {
    Remove-Item $lnk -ErrorAction SilentlyContinue
    Remove-Item $dir -Recurse -ErrorAction SilentlyContinue
    Write-Host 'Removed the Ctrl+Alt+D hotkey.'
    return
}

New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'Minimize GTA IV.ps1') $dir -Force

# A Start menu shortcut with a hotkey: Windows itself listens for the key, no background program needed.
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$s.TargetPath  = (Get-Command powershell.exe).Source
$s.Arguments   = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dir\Minimize GTA IV.ps1`""
$s.WindowStyle = 7                                  # start minimized, so no window flashes
$s.Hotkey      = 'CTRL+ALT+D'
$s.Description = 'Minimize or restore GTA IV'
$s.Save()
Write-Host 'Done. Press Ctrl+Alt+D in GTA IV to minimize it, and again to bring it back.'
