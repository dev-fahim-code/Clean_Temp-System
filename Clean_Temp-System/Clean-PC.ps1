<#
.SYNOPSIS
    PC Cleaner - Clears TEMP/TMP folders and runs a full Disk Cleanup.
.AUTHOR
    Dev-Fahim-Code
.LINK
    https://github.com/dev-fahim-code
.NOTES
    Must be run on Windows. Requires Administrator rights (auto-elevates).
    Auto-exits after cleanup (no keypress required).
#>

# ---------------------------------------------------------------------------
# Self-elevate to Administrator if not already running as admin
# ---------------------------------------------------------------------------
# Use a robust script path (works when invoked with -File and also other ways)
$scriptPath = $MyInvocation.MyCommand.Path
if ([string]::IsNullOrEmpty($scriptPath)) { $scriptPath = $PSCommandPath }

$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-NOT $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    # Use an argument array to correctly handle spaces in paths
    $elevArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptPath)
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $elevArgs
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
try {
    Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
} catch {
    Write-Host "[!] Failed to fully clean %TEMP%: $_" -ForegroundColor Yellow
}

Write-Host "[*] Cleaning %TMP% folder..." -ForegroundColor Red
try {
    Remove-Item -Path "$env:TMP\*" -Recurse -Force -ErrorAction SilentlyContinue
} catch {
    Write-Host "[!] Failed to fully clean %TMP%: $_" -ForegroundColor Yellow
}

Write-Host "[*] Cleaning Windows\Temp folder..." -ForegroundColor Red
try {
    Remove-Item -Path "$env:WINDIR\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
} catch {
    Write-Host "[!] Failed to fully clean Windows\Temp: $_" -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
# Configure Disk Cleanup to select ALL categories, then run it silently
# (This is the automated equivalent of opening Disk Cleanup, clicking
#  "Clean up system files," and checking every box.)
#
# Fixes applied:
# - Use the .NET Registry API with RegistryView to ensure we write to the 64-bit
#   hive when running 32-bit PowerShell on 64-bit Windows.
# - Use proper DWord registry writes (RegistryValueKind::DWord).
# - When running 32-bit PowerShell on 64-bit Windows, call cleanmgr.exe via
#   Sysnative so we run the 64-bit cleanmgr.
# ---------------------------------------------------------------------------
Write-Host "[*] Selecting all Disk Cleanup categories..." -ForegroundColor Red
$volumeCachesKeyPath = 'SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Explorer\\VolumeCaches'

try {
    if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
        # Running 32-bit PowerShell on 64-bit OS: open the 64-bit view
        $baseKey = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
    } else {
        # 64-bit PowerShell or 32-bit OS: use Default/LocalMachine view
        $baseKey = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Default)
    }

    $volKey = $baseKey.OpenSubKey($volumeCachesKeyPath, $true)
    if ($null -ne $volKey) {
        foreach ($subName in $volKey.GetSubKeyNames()) {
            $sub = $volKey.OpenSubKey($subName, $true)
            if ($null -ne $sub) {
                try {
                    $sub.SetValue('StateFlags0001', 2, [Microsoft.Win32.RegistryValueKind]::DWord)
                } catch {
                    Write-Host "[!] Could not set StateFlags0001 for VolumeCaches\\$subName: $_" -ForegroundColor Yellow
                }
                $sub.Close()
            }
        }
        $volKey.Close()
    } else {
        Write-Host "[!] VolumeCaches registry key not found. Skipping Disk Cleanup configuration." -ForegroundColor Yellow
    }
    $baseKey.Close()
} catch {
    Write-Host "[!] Failed to write VolumeCaches StateFlags: $_" -ForegroundColor Yellow
}

Write-Host "[*] Running Disk Cleanup (this may take a few minutes)..." -ForegroundColor Red
# Prefer System32 cleanmgr.exe. When a 32-bit process is running on 64-bit Windows,
# access the 64-bit System32 via \Sysnative\cleanmgr.exe.
$cleanmgrPath = Join-Path $env:WINDIR 'System32\\cleanmgr.exe'
if (-not (Test-Path $cleanmgrPath) -and [Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
    $cleanmgrPath = Join-Path $env:WINDIR 'Sysnative\\cleanmgr.exe'
}

if (Test-Path $cleanmgrPath) {
    Start-Process -FilePath $cleanmgrPath -ArgumentList '/sagerun:1' -Wait
} else {
    Write-Host "[!] cleanmgr.exe was not found on this system - skipping Disk Cleanup step." -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
# Done - auto-exit (no keypress needed)
# ---------------------------------------------------------------------------
Write-Host ""
Show-CenteredText "============================================"
Show-CenteredText "   Cleanup Complete! Your PC is now clean."
Show-CenteredText "        Dev-Fahim-Code"
Show-CenteredText " github.com/dev-fahim-code"
Show-CenteredText "============================================"
Write-Host ""
Write-Host "Closing in 3 seconds..." -ForegroundColor DarkGray
Start-Sleep -Seconds 3
Exit
