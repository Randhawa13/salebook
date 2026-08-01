@echo off
REM SaleBook Windows build script (CMD wrapper).
REM Forwards to build_windows.ps1. Use PowerShell directly for full options.
REM
REM Usage:
REM     scripts\build_windows.cmd
REM     scripts\build_windows.cmd -OutputDir release -SkipZip

setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_windows.ps1" %*
endlocal
