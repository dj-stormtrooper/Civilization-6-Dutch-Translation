@echo off
title Civilization VI in Dutch - Uninstall
if not exist "%~dp0tools\setup.ps1" (
  echo Unzip the whole zip first, then run Uninstall from the unzipped folder.
  pause
  exit /b 1
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup.ps1" -Action Uninstall
echo.
pause
