@echo off
setlocal
title Build USB Internet Pro Plus Installer
set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
  echo Inno Setup 6 was not found.
  echo Install Inno Setup 6, then run this file again.
  echo https://jrsoftware.org/isinfo.php
  pause
  exit /b 2
)
cd /d "%~dp0"
"%ISCC%" "USB-Internet-Pro-Plus-Installer.iss"
if errorlevel 1 (
  echo Installer build failed. Review the compiler messages above.
  pause
  exit /b 1
)
echo.
echo Installer created in the Output folder.
pause
endlocal
