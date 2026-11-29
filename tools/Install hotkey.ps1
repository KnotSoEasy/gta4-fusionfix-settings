# Sets up Ctrl+Alt+D to minimize / restore GTA IV (Win+D "Show desktop" doesn't work while the game has focus).
# Run it once: right-click this file > Run with PowerShell. Run it with -Uninstall to remove it again.
param([switch]$Uninstall)

$dir    = Join-Path $env:LOCALAPPDATA 'GTA4 Minimize Hotkey'
$script = Join-Path $dir 'GTA IV hotkey.ps1'
$lnk    = Join-Path ([Environment]::GetFolderPath('Startup')) 'GTA IV hotkey.lnk'
$old    = Join-Path ([Environment]::GetFolderPath('Programs')) 'Minimize GTA IV.lnk'   # earlier version's shortcut

function Stop-Hotkey { Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*GTA IV hotkey.ps1*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force } }

Stop-Hotkey
Remove-Item $old -ErrorAction SilentlyContinue
if ($Uninstall) {
    Remove-Item $lnk -ErrorAction SilentlyContinue
    Remove-Item $dir -Recurse -ErrorAction SilentlyContinue
    Write-Host 'Removed the Ctrl+Alt+D hotkey.'
    return
}

New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'GTA IV hotkey.ps1') $dir -Force
Remove-Item (Join-Path $dir 'Minimize GTA IV.ps1') -ErrorAction SilentlyContinue

$ps   = (Get-Command powershell.exe).Source
$argline = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`""
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)   # starts it hidden each time you sign in
$s.TargetPath = $ps; $s.Arguments = $argline; $s.WindowStyle = 7; $s.Description = 'Ctrl+Alt+D minimizes / restores GTA IV'
$s.Save()
Start-Process $ps -ArgumentList $argline -WindowStyle Hidden
Write-Host 'Done. Press Ctrl+Alt+D in GTA IV to minimize it, and again to bring it back.'
