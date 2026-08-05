@echo off
REM PC Cleaner launcher - by Dev-Fahim-Code - https://github.com/dev-fahim-code
REM Just double-click this file. It launches Clean-PC.ps1, which will
REM prompt for Administrator access (UAC) on its own.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Clean-PC.ps1"
exit
