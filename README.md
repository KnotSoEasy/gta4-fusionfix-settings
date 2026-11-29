# GTA IV: FusionFix with ready-made settings

[FusionFix 5.1.2](https://github.com/ThirteenAG/GTAIV.EFLC.FusionFix) by ThirteenAG, packaged with settings that make **GTA IV: The Complete Edition (Steam)** run well on modern PCs:

- gameplay capped at **120 FPS** (uncapped, the game runs in "super speed")
- cutscenes capped at **60 FPS**, with cutscene audio sync on (no fast-forwarding or audio lag)
- **borderless fullscreen**
- **Vulkan** graphics (smoother, and alt-tabbing no longer freezes every screen)
- the game **pauses when you alt-tab**

FusionFix itself fixes stutter, high-FPS bugs, shadows and effects, gives the game more memory (fewer crashes) and more.

## Download

Get **`GTA IV FusionFix (my settings).zip`** from the [Releases](../../releases) page. It has the full fix plus these settings.

Already have FusionFix? Just copy the two files in [`settings/`](settings) into your `GTAIV\plugins` folder.

## Install

1. You need **GTA IV: The Complete Edition** on Steam (the current version, not an old 1.0.7 / 1.0.8 copy). Start it once, then close it.
2. In Steam: right-click Grand Theft Auto IV → **Manage → Browse local files**, then open the **GTAIV** folder (the one with `GTAIV.exe`).
3. Copy everything from the zip's `GTAIV` folder into it (`d3d9.dll`, `dinput8.dll`, `vulkan.dll`, `d3d9.cfg`, `plugins`, `update`). Choose **Replace** if asked.
4. Start the game, then go to **Pause → Settings → Graphics** and set:
   - **Frame Limit → Custom** (should already be set; uses the 120 FPS cap, "Off" causes super speed)
   - **Cutscene Audio Sync → On**
   - If it isn't borderless: turn on **Windowed** and **Borderless**
5. Quit the game fully and start it again.

## Optional: Ctrl+Alt+D to minimize the game

Win+D ("Show desktop") doesn't work while GTA IV has focus. The [`tools`](tools) folder adds **Ctrl+Alt+D** to minimize the game, and press it again to bring it back:

1. Download `tools/Install hotkey.ps1` and `tools/GTA IV hotkey.ps1` into the same folder.
2. Right-click `Install hotkey.ps1` → **Run with PowerShell**.

It runs hidden in the background (starts when you sign in, no CPU while idle). To remove it, run `Install hotkey.ps1 -Uninstall`.

## Troubleshooting

| Problem | Fix |
|---|---|
| Still too fast | Set Frame Limit to 60 |
| Cutscenes drift | In `plugins\GTAIV.EFLC.FusionFix.ini`, change `CutsceneFpsLimit = 60` to `30` |
| Different cap | Change `FpsLimit = 120` in the same file (Frame Limit must be on Custom) |
| Uninstall | Delete the files above, then Steam → Properties → Installed Files → **Verify integrity of game files** |

**Antivirus:** Windows Defender sometimes flags game mods with "!ml" names (Wacatac, Phonzy). That's a machine-learning guess and a common false alarm with mod files. If you're unsure, get FusionFix from its [official releases](https://github.com/ThirteenAG/GTAIV.EFLC.FusionFix/releases) and use only the `settings/` files from here.

## Licenses

FusionFix is GPL-3.0, Ultimate ASI Loader (`dinput8.dll`) is MIT and DXVK (`vulkan.dll`) is zlib. See [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) and the [LICENSES](LICENSES) folder. All credit for the fix goes to ThirteenAG and the FusionFix contributors.

Grand Theft Auto IV is © Rockstar Games / Take-Two Interactive. This project isn't affiliated with or endorsed by them, and you need your own legal copy of the game.

## For AI assistants

[ClaudeInstaller.md](ClaudeInstaller.md) explains how to install this, how the hotkey works, and how to verify the files aren't malicious.
