<#
.SYNOPSIS
    PC Cleaner - Clears TEMP/TMP folders and runs a full Disk Cleanup.
.AUTHOR
    Dev-Fahim-Code
.LINK
    https://github.com/dev-fahim-code
.NOTES
    Must be run on Windows. Requires Administrator rights (auto-elevates).
#>

# ---------------------------------------------------------------------------
# Self-elevate to Administrator if not already running as admin
# ---------------------------------------------------------------------------
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-NOT $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    Exit
}

# ---------------------------------------------------------------------------
# Helper: print centered, colored text in the console
# ---------------------------------------------------------------------------
function Show-CenteredText {
    param(
        [string]$Text,
        [ConsoleColor]$Color = "Red"   # "Red" = the bright/light red in the console palette
    )
    try {
        $width = $Host.UI.RawUI.WindowSize.Width
    } catch {
        $width = 80
    }
    if ($width -le 0) { $width = 80 }
    $padding = [Math]::Max(0, [Math]::Floor(($width - $Text.Length) / 2))
    Write-Host ((" " * $padding) + $Text) -ForegroundColor $Color
}

# ---------------------------------------------------------------------------
# Banner
# ---------------------------------------------------------------------------
Clear-Host
$Host.UI.RawUI.WindowTitle = "PC Cleaner - by Dev-Fahim-Code"

Show-CenteredText "================================================"
Show-CenteredText "                 PC CLEANER TOOL"
Show-CenteredText "            Created by: Dev-Fahim-Code"
Show-CenteredText "      GitHub: https://github.com/dev-fahim-code"
Show-CenteredText "================================================"
Write-Host ""

# ---------------------------------------------------------------------------
# Clean %TEMP%, %TMP%, and the Windows Temp folder
# ---------------------------------------------------------------------------
Write-Host "[*] Cleaning %TEMP% folder..." -ForegroundColor Red
Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "[*] Cleaning %TMP% folder..." -ForegroundColor Red
Remove-Item -Path "$env:TMP\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "[*] Cleaning Windows\Temp folder..." -ForegroundColor Red
Remove-Item -Path "$env:WINDIR\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

# ---------------------------------------------------------------------------
# Configure Disk Cleanup to select ALL categories, then run it silently
# (This is the automated equivalent of opening Disk Cleanup, clicking
#  "Clean up system files," and checking every box.)
# ---------------------------------------------------------------------------
Write-Host "[*] Selecting all Disk Cleanup categories..." -ForegroundColor Red
$volumeCachesKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches"
if (Test-Path $volumeCachesKey) {
    Get-ChildItem $volumeCachesKey | ForEach-Object {
        Set-ItemProperty -Path $_.PsPath -Name "StateFlags0001" -Value 2 -Type DWord -ErrorAction SilentlyContinue
    }
}

Write-Host "[*] Running Disk Cleanup (this may take a few minutes)..." -ForegroundColor Red
$cleanmgrPath = "$env:WINDIR\System32\cleanmgr.exe"
if (Test-Path $cleanmgrPath) {
    Start-Process -FilePath $cleanmgrPath -ArgumentList "/sagerun:1" -Wait
} else {
    Write-Host "[!] cleanmgr.exe was not found on this system - skipping Disk Cleanup step." -ForegroundColor Red
}

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
Write-Host ""
Show-CenteredText "============================================"
Show-CenteredText "   Cleanup Complete! Your PC is now clean."
Show-CenteredText "        Dev-Fahim-Code"
Show-CenteredText " github.com/dev-fahim-code"
Show-CenteredText "============================================"
Write-Host ""
Read-Host "Press Enter to exit"
