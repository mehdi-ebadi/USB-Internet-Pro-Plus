@echo off
setlocal enabledelayedexpansion
title Build USB Internet Pro Plus Installer
set "PF=%ProgramFiles%"
set "PF86=%ProgramFiles(x86)%"
set "LAP=%LOCALAPPDATA%\Programs"
set "ISCC="
call :try "%PF%\Inno Setup 7"
call :try "%PF86%\Inno Setup 7"
call :try "%LAP%\Inno Setup 7"
call :try "%PF%\Inno Setup 6"
call :try "%PF86%\Inno Setup 6"
call :try "%LAP%\Inno Setup 6"
if not defined ISCC goto notfound
echo Using compiler: "!ISCC!"
cd /d "%~dp0"
"!ISCC!" "USB-Internet-Pro-Plus-Installer.iss"
if errorlevel 1 (
  echo.
  echo Installer build failed. Review the compiler messages above.
  pause
  exit /b 1
)
echo.
echo Installer created in the Output folder.
pause
endlocal
exit /b 0

:try
if defined ISCC goto :eof
if exist "%~1\ISCC.exe" set "ISCC=%~1\ISCC.exe"
goto :eof

:notfound
echo Inno Setup was not found.
echo Install Inno Setup 7 (or 6), then run this file again.
echo https://jrsoftware.org/isinfo.php
pause
exit /b 2
