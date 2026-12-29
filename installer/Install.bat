@echo off
title Civilization VI in Dutch - Install
if not exist "%~dp0tools\setup.ps1" (
  echo Unzip the whole zip first, then run Install from the unzipped folder.
  pause
  exit /b 1
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup.ps1" -Action Install
echo.
pause
