# Minimizes GTA IV, or brings it back if it's already minimized. Run by the Ctrl+Alt+D shortcut
# that "Install hotkey.ps1" creates. Windows handles the key, so the game can't block it.
param([string]$Process = 'GTAIV')

Add-Type -Namespace KSE -Name Win -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
'@

$p = Get-Process $Process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (-not $p) { exit }
$h = $p.MainWindowHandle
if ([KSE.Win]::IsIconic($h)) {
    [void][KSE.Win]::ShowWindow($h, 9)        # SW_RESTORE
    [void][KSE.Win]::SetForegroundWindow($h)
} else {
    [void][KSE.Win]::ShowWindow($h, 6)        # SW_MINIMIZE
}
