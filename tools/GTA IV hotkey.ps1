# Ctrl+Alt+D minimizes GTA IV, and brings it back when pressed again (Win+D doesn't work while the game has focus).
# Runs hidden in the background; "Install hotkey.ps1" starts it with Windows. Uses very little memory and no CPU while idle.
param([string]$Process = 'GTAIV')

$one = New-Object Threading.Mutex($false, 'Local\GTA4MinimizeHotkey')
if (-not $one.WaitOne(0)) { exit }   # already running

Add-Type -Namespace KSE -Name Hotkey -MemberDefinition @'
[DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h, int id, uint mods, uint vk);
[DllImport("user32.dll")] static extern int GetMessage(out MSG m, IntPtr h, uint min, uint max);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[StructLayout(LayoutKind.Sequential)] public struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam, lParam; public uint time; public int x, y; }
// Waits for Ctrl+Alt+D (MOD_ALT 1 | MOD_CONTROL 2 | MOD_NOREPEAT 0x4000, 'D' = 0x44). False if another program already owns it.
public static bool Register() { return RegisterHotKey(IntPtr.Zero, 1, 0x4003, 0x44); }
public static bool Wait() { MSG m; while (GetMessage(out m, IntPtr.Zero, 0, 0) > 0) if (m.message == 0x0312) return true; return false; }
'@

if (-not [KSE.Hotkey]::Register()) { exit 1 }   # Ctrl+Alt+D is taken by another program
while ([KSE.Hotkey]::Wait()) {
    $p = Get-Process $Process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if (-not $p) { continue }
    $h = $p.MainWindowHandle
    if ([KSE.Hotkey]::IsIconic($h)) { [void][KSE.Hotkey]::ShowWindow($h, 9); [void][KSE.Hotkey]::SetForegroundWindow($h) }   # restore
    else { [void][KSE.Hotkey]::ShowWindow($h, 6) }                                                                            # minimize
}
