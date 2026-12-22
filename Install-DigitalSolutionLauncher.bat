@echo off
setlocal EnableExtensions
title DIGITAL SOLUTION ^| PERISERVICE INSTALLER v1.0.60
color 0B
cd /d "%~dp0"

cls
echo.
echo  ========================================================================
echo       DIGITAL SOLUTION  ^|  GUJARAT
echo       PERISERVICE MASTER INSTALLER
echo       VERSION 1.0.60
echo  ------------------------------------------------------------------------
echo       PREMIUM DOWNLOAD  ^|  VERIFIED INSTALLATION  ^|  AUTOMATED
echo  ========================================================================
echo.

net session >nul 2>&1
if not "%errorlevel%"=="0" (
  echo  [ADMIN] Requesting Administrator permission...
  powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

set "PS1=%~dp0DigitalSolution_PeriService_Install_v1.0.60_AUTOCLOSE.ps1"
if not exist "%PS1%" (
  color 0C
  echo  [ERROR] Premium PowerShell companion file is missing.
  echo  Keep both PREMIUM files together in the same folder.
  pause
  exit /b 10
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" (
  color 0C
  echo  ========================================================================
  echo                    INSTALLATION FAILED - CODE %RC%
  echo  ========================================================================
) else (
  color 0A
  echo  ========================================================================
  echo             DIGITAL SOLUTION - INSTALLATION SUCCESS
  echo                   PERISERVICE VERSION 1.0.60
  echo  ========================================================================
)
echo.
pause
exit /b %RC%
