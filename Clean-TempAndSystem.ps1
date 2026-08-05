# Clean-TempAndSystem.ps1

A PowerShell maintenance script that frees up disk space on Windows in one click. It self-elevates to Administrator, empties `%TEMP%` and `%TMP%`, and runs a full Disk Cleanup pass on system files — with a centered, light-red console UI.

## Features

- **Auto-elevation** — relaunches itself with admin rights via UAC, no need to manually "Run as administrator"
- **Temp cleanup** — recursively deletes all files and folders in `%TEMP%` and `%TMP%`
- **Disk Cleanup automation** — enables every category in Disk Cleanup and runs `cleanmgr.exe` silently, so you don't have to tick checkboxes yourself
- **Styled output** — status messages are centered in the terminal and printed in light red

## Requirements

- Windows 10 or 11
- PowerShell 5.1+ (PowerShell 7 / Windows Terminal recommended for full color support)
- Administrator access (you'll get a UAC prompt)

## Usage

**Option 1 — Right-click**
1. Right-click `Clean-TempAndSystem.ps1` → **Run with PowerShell**
2. Approve the UAC prompt

**Option 2 — From a terminal**
```powershell
powershell -ExecutionPolicy Bypass -File "Clean-TempAndSystem.ps1"
```

**If Windows blocks the file** (flagged as downloaded from the internet), unblock it first:
```powershell
Unblock-File .\Clean-TempAndSystem.ps1
```

## Notes

- Some temp files may be skipped if they're currently in use by a running program — this is expected and safe to ignore.
- Disk Cleanup may take a few minutes depending on how much system data has accumulated (Windows Update leftovers, old logs, etc.).
- Light-red centered output renders best in Windows Terminal or PowerShell 7. Older console hosts may fall back to plain centered text.

## Author

**Dev-Fahim-Code**
GitHub: [https://github.com/dev-fahim-code](https://github.com/dev-fahim-code)
