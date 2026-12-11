@echo off
setlocal
title Build USB Internet Pro Plus Installer
set "ISCC="
for %%V in (7 6) do (
  if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup %%V\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup %%V\ISCC.exe"
  if not defined ISCC if exist "%ProgramFiles%\Inno Setup %%V\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup %%V\ISCC.exe"
)
if not defined ISCC (
  echo Inno Setup 7 was not found.
  echo Install Inno Setup 7, then run this file again.
  echo https://jrsoftware.org/isinfo.php
  pause
  exit /b 2
)
echo Using: "%ISCC%"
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