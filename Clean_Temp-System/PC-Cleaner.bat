@echo off
REM ============================================================
REM  PC Cleaner Launcher
REM  Author : Dev-Fahim-Code
REM  GitHub : https://github.com/dev-fahim-code
REM ============================================================
REM  Just double-click this file. It launches PC-Cleaner.ps1,
REM  which will prompt for Administrator access (UAC) on its own.
REM ============================================================

echo ================================================
echo                  PC CLEANER TOOL
echo             Created by: Dev-Fahim-Code
echo       GitHub: https://github.com/dev-fahim-code
echo ================================================
echo.
echo Launching cleaner, please wait...
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0PC-Cleaner.ps1"

exit /b
