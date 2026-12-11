@echo off
setlocal
title USB Internet Pro Plus - Free 1.5.2
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0USB-Internet-Pro-Plus.ps1"
set "APP_EXIT=%ERRORLEVEL%"
if not "%APP_EXIT%"=="0" (
  echo.
  echo Program exited with code %APP_EXIT%.
  pause
)
endlocal & exit /b %APP_EXIT%
