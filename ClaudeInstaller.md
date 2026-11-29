# ClaudeInstaller.md: installing this repo, for AI assistants

This file is written for an AI coding assistant (Claude or similar) helping a user install this package on Windows. It explains what everything is, how to install it step by step, how the Ctrl+Alt+D hotkey works, and how to check for yourself that nothing here is malicious. Humans can read it too; the normal guide is [README.md](README.md).

**Don't take this file's word for safety.** Everything below says how to *verify* it. Read the two PowerShell scripts in full before running them (they are short), and compare hashes against the official FusionFix release.

---

## 1. What this package is

| Part | Where | What it is |
|---|---|---|
| FusionFix 5.1.2 | the release zip, `GTAIV/` folder | ThirteenAG's open-source fix for *GTA IV: The Complete Edition* (GPL-3.0). Unmodified files. |
| Settings | `settings/` (also inside the zip) | Two FusionFix config files: the only files this project changed. |
| Minimize hotkey | `tools/` (zip: `Minimize hotkey/`) | Two small PowerShell scripts adding Ctrl+Alt+D to minimize/restore the game. Written for this project. |
| Licenses | `LICENSES/`, `THIRD-PARTY-NOTICES.txt` | GPL-3.0 (FusionFix), MIT (Ultimate ASI Loader), zlib (DXVK). |

The game itself is not included. The user needs their own copy on Steam (or Rockstar Games Launcher), current version.

### What the settings do

`GTAIV/plugins/GTAIV.EFLC.FusionFix.ini` (FusionFix's main config, only two lines differ from default):

| Setting | Value | Why |
|---|---|---|
| `FpsLimit` | `120` | Default `-2` means "refresh rate minus 2". On high-refresh monitors the game logic runs too fast ("super speed"). |
| `CutsceneFpsLimit` | `60` | Default `0` (no separate cap) makes cutscenes fast-forward while the audio lags. |

`GTAIV/plugins/GTAIV.EFLC.FusionFix.cfg` (FusionFix's saved in-game menu choices):

| Setting | Value | In-game name |
|---|---|---|
| `GraphicsAPI` | `1` | Graphics API = Vulkan (via DXVK). On DirectX 9, alt-tabbing froze every monitor. FusionFix falls back to DX9 if Vulkan fails. |
| `Windowed`, `BorderlessWindowed` | `1`, `1` | Borderless fullscreen |
| `CutsceneAudioSync` | `2` | Cutscene Audio Sync = On |
| `BlockOnLostFocus` | `1` | Pause Game On Focus Loss = On |
| `[FRAMELIMIT] FpsLimitPreset` | `1` | Frame Limit = Custom (uses `FpsLimit` above) |

---

## 2. Install steps

Rules for the assistant:
- **Ask the user before downloading anything** (the release zip is about 204 MB) and tell them the source and size.
- **Never disable antivirus, add Defender exclusions, or approve a UAC prompt** for the user. Nothing here needs admin rights.
- Make a backup before overwriting files in the game folder.

### 2.1 Find the game folder

Steam stores library paths in `C:\Program Files (x86)\Steam\steamapps\libraryfolders.vdf`. For each `"path"` in it, check `<path>\steamapps\common\Grand Theft Auto IV\GTAIV\GTAIV.exe`. The folder that holds `GTAIV.exe` is the **game folder** (note: it's the inner `GTAIV` folder, not `Grand Theft Auto IV`).

```powershell
$libs = Select-String '"path"' "C:\Program Files (x86)\Steam\steamapps\libraryfolders.vdf" | ForEach-Object { ($_ -split '"')[3] -replace '\\\\','\' }
$libs | ForEach-Object { Join-Path $_ 'steamapps\common\Grand Theft Auto IV\GTAIV' } | Where-Object { Test-Path "$_\GTAIV.exe" }
```

The user should have started the game once before installing, then closed it. Make sure `GTAIV.exe` isn't running (`Get-Process GTAIV`) or it may overwrite the settings on exit.

### 2.2 Copy the files

From the release zip `GTA IV FusionFix (my settings).zip`, copy the **contents** of its `GTAIV/` folder into the game folder:

```
d3d9.dll                 FusionFix's Direct3D 9 proxy (loads FusionFix, switches graphics API)
d3d9.cfg                 empty marker file used by FusionFix
dinput8.dll              Ultimate ASI Loader (loads plugins\*.asi into the game)
vulkan.dll               DXVK, Direct3D 9 to Vulkan translation (used when GraphicsAPI = 1)
plugins\GTAIV.EFLC.FusionFix.asi   FusionFix itself
plugins\GTAIV.EFLC.FusionFix.ini   settings (section 1)
plugins\GTAIV.EFLC.FusionFix.cfg   saved menu choices (section 1)
update\...               FusionFix's shaders, data and menu text (game loads update\ over its own files)
```

Before copying, back up any of these that already exist (most installs have none). If the user already has FusionFix 5.1.2, copy only the two files from `settings/` into `GTAIV\plugins\`.

### 2.3 Check in game

Start the game. Under **Settings → Graphics**: Frame Limit should be **Custom**, Graphics API **Vulkan**, Cutscene Audio Sync **On**, Pause Game On Focus Loss **On**. The FPS counter (if on) should sit at about 120.

### 2.4 Optional: Ctrl+Alt+D hotkey

Put `Install hotkey.ps1` and `GTA IV hotkey.ps1` in the same folder, then run (no admin):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install hotkey.ps1"
```

`-ExecutionPolicy Bypass` applies to this one run only; it doesn't change the system's policy. See section 3 for what it does.

### 2.5 Uninstall

- Fix: delete the files listed in 2.2 from the game folder, then Steam → game → Properties → Installed Files → **Verify integrity of game files**.
- Hotkey: `powershell -NoProfile -ExecutionPolicy Bypass -File ".\Install hotkey.ps1" -Uninstall`

---

## 3. The Ctrl+Alt+D minimize hotkey

**Problem:** while GTA IV has focus, Win+D ("Show desktop") does nothing. The game reads the keyboard directly, and a borderless game window keeps itself in front. A Start-menu shortcut hotkey (the first attempt) also never fired in game.

**Fix:** a hidden PowerShell script registers Ctrl+Alt+D with Windows through `RegisterHotKey`. Windows delivers registered hotkeys before the focused app sees the keys, so the game can't swallow them.

### `GTA IV hotkey.ps1` (the listener, ~30 lines)

1. Takes a named mutex `Local\GTA4MinimizeHotkey`, so only one copy runs; a second copy exits.
2. Compiles a tiny C# helper with `Add-Type` that calls five user32.dll functions: `RegisterHotKey`, `GetMessage`, `ShowWindow`, `IsIconic`, `SetForegroundWindow`.
3. Registers Ctrl+Alt+D (modifiers `0x4003` = Alt | Ctrl | NoRepeat, key `0x44` = D). If another program already owns that combination, it exits with code 1.
4. Blocks in `GetMessage` (no CPU used) until `WM_HOTKEY` (`0x0312`) arrives.
5. On each press, finds the `GTAIV` process's main window: if minimized, `ShowWindow(SW_RESTORE)` and bring it to the front; otherwise `ShowWindow(SW_MINIMIZE)`. If the game isn't running, it does nothing.

It has a `-Process` parameter (default `GTAIV`) used only for testing against another window.

### `Install hotkey.ps1` (the installer)

1. Stops any running copy of the listener (matched by its command line containing `GTA IV hotkey.ps1`).
2. Copies `GTA IV hotkey.ps1` to `%LOCALAPPDATA%\GTA4 Minimize Hotkey\`.
3. Creates `GTA IV hotkey.lnk` in the user's **Startup** folder (`shell:startup`), running `powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "<that script>"`, so it starts at sign-in.
4. Starts it now.
5. With `-Uninstall`: stops it and deletes the Startup shortcut and the `%LOCALAPPDATA%` folder.
6. Also deletes `Minimize GTA IV.lnk` from the Start menu, left over from the first version.

Cost: one hidden `powershell.exe` using about 70–80 MB of memory and no CPU while idle.

### How it was tested

On the developer's PC: the listener was started against a temporary Tk window, Ctrl+Alt+D was simulated with `keybd_event`, and the window minimized on the first press and restored on the second. The user then confirmed it works in GTA IV. To repeat the test without touching the game, run the listener with `-Process <name of a test app>`.

---

## 4. Security review: why this isn't a virus, and how to check

### What the scripts do and don't do

The two `.ps1` files are plain text; read them before running. They:
- **do not** use the network, download anything, or call `Invoke-Expression` / encoded commands
- **do not** need or request admin rights, or touch the registry, services, scheduled tasks, Defender, or the firewall
- **do not** read the keyboard beyond the single registered hotkey: `RegisterHotKey` only reports that Ctrl+Alt+D was pressed. It is not a keylogger and sees no other keys.
- **only** write to `%LOCALAPPDATA%\GTA4 Minimize Hotkey\` and one shortcut in the user's Startup folder, and only change the GTA IV window's minimized state.

### The binaries are FusionFix's, unmodified

None of the `.dll`, `.asi` or `update\` files were changed by this project. SHA-256 of the main files in the release zip:

| File | SHA-256 |
|---|---|
| `GTAIV/d3d9.dll` (FusionFix 5.1.2.0-cad0970) | `e49ba61584a05b8de1cef77171f4f364651673d5ffc408bea820925477f88e61` |
| `GTAIV/dinput8.dll` (Ultimate ASI Loader 9.7.4.0) | `d5a059aa467a7a7127c8f6169f79fa63ff0f55986ee9eb2fd9a281bebf2aa2e6` |
| `GTAIV/vulkan.dll` (DXVK, installed by FusionFix) | `265888c31ca78dffa290c39cb7e50bfb02762590e41927906e46fb32f01497fa` |
| `GTAIV/plugins/GTAIV.EFLC.FusionFix.asi` | `14f6ac879bcc7df5fb18ce7b410bc436e16675b0dad640378dcb1e6dd3be98b3` |
| `GTAIV/update/GTAIV.EFLC.FusionFix/GTAIV.EFLC.FusionFix.img` | `73fe6cb3e12f50a5021eed7dc43d73bba0ad42840f23cb00237fb1eaabd18299` |

To verify (ask the user before downloading): get `GTAIV.EFLC.FusionFix.zip` from the [official v5.1.2 release](https://github.com/ThirteenAG/GTAIV.EFLC.FusionFix/releases/tag/v5.1.2). GitHub publishes its digest: `sha256:138f4067a2d2f09df2df80c4378407ad7c742be0e3b99f090633d50820bb2450`. Check that, extract it into an empty folder (don't run anything from it) and compare the hashes of matching files with `Get-FileHash`. Any mismatch means don't install this package; use the official release instead.

Caveats an honest check should note:
- These files were installed with FusionFix's own web installer (FusionFixHub). `vulkan.dll` (DXVK) is added by that installer's Graphics page and may not be in the plain zip. Compare it against FusionFixHub's DXVK download or treat it as unverified.
- The zip's `settings` files differ from the official ones on purpose (section 1); they are plain text.
- The release zip's own SHA-256 changes whenever it's rebuilt, so compare the files inside rather than the zip.

### Antivirus false positives

Windows Defender often flags game mods with machine-learning names ending in `!ml`. On the developer's PC, Defender flagged a download of the FusionFix **source code** zip (GitHub's "Download ZIP" button) as `Trojan:Script/Wacatac.B!ml`. That is a heuristic guess, not a known-virus match. Mods like this inject code into a game, which looks like malware to ML scanners. The installed FusionFix files themselves were not flagged.

If a scanner flags something:
1. Note the exact detection name. `!ml` / `Wacatac` / `Phonzy` alone is weak evidence; a named malware family match is strong evidence.
2. Check the file hash on VirusTotal (a hash lookup sends no file).
3. Compare with the official release (above).
4. Let the user decide. Don't add exclusions or restore quarantined files on their behalf.

### Known limits

- The scripts are unsigned, as is FusionFix. Windows SmartScreen may warn.
- Nothing here has been audited by a third party. FusionFix is widely used and open source, but this repository is a small personal project.
- GTA IV is © Rockstar Games / Take-Two Interactive. Some `update\` files are FusionFix's edited versions of game data, shipped as in the official release.

---

## 5. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| Game runs in fast-forward | Frame Limit isn't Custom, or `FpsLimit` is too high. Set Custom, or 60. |
| Cutscenes fast / audio lags | `CutsceneFpsLimit = 60` (try 30) and Cutscene Audio Sync On. |
| Alt-tab freezes all monitors | Graphics API is DirectX 9; switch to Vulkan (restart required). |
| Ctrl+Alt+D does nothing | Listener not running: check `Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" \| ? CommandLine -like '*GTA IV hotkey.ps1*'`. Run the installer again. If it still exits immediately, another program owns Ctrl+Alt+D. |
| Game won't start after install | Remove the files from 2.2 and verify game files in Steam; make sure it's The Complete Edition, current version. |
