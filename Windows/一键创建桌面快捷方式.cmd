@echo off
setlocal EnableExtensions DisableDelayedExpansion
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0create-desktop-shortcut.ps1"
set "RESULT=%ERRORLEVEL%"
if /i not "%~1"=="--quiet" pause
exit /b %RESULT%
