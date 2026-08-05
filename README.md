# Clean-TempAndSystem

A small, single-file PowerShell maintenance script that frees up disk space on Windows in one click. The repository includes `Clean-TempAndSystem.ps1`, which empties temporary folders and runs a full Disk Cleanup pass on system files.

## Features

- **Auto-elevation** — relaunches itself with administrator rights via UAC so you don't need to "Run as administrator".
- **Temp cleanup** — recursively deletes files and folders from `%TEMP%` and `%TMP%`.
- **Disk Cleanup automation** — enables Disk Cleanup categories for system files and runs `cleanmgr.exe` silently.
- **Styled output** — centered status messages printed in light red for better visibility in modern terminals.

## Requirements

- Windows 10 or Windows 11
- PowerShell 5.1 or newer (PowerShell 7 / Windows Terminal recommended for best color support)
- Administrator access (the script will prompt for elevation if needed)

## Usage

### Option 1 — Right-click
1. Right-click `Clean-TempAndSystem.ps1` → _Run with PowerShell_
2. Approve the UAC prompt when asked

### Option 2 — From a terminal
From any PowerShell prompt (the script will self-elevate if needed):

```powershell
powershell -ExecutionPolicy Bypass -File "Clean-TempAndSystem.ps1"
