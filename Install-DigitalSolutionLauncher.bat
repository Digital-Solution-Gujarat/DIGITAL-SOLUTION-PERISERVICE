@echo off
setlocal
title DIGITAL SOLUTION - INSTALL LAUNCHER
color 0B
set "ROOT=%LOCALAPPDATA%\DigitalSolution\Launcher"
set "SCRIPT=%ROOT%\DigitalSolutionLauncher.ps1"
if not exist "%ROOT%" mkdir "%ROOT%"
copy /y "%~dp0DigitalSolutionLauncher.ps1" "%SCRIPT%" >nul
if errorlevel 1 (
  echo Could not install Digital Solution Launcher.
  pause
  exit /b 1
)
reg add "HKCU\Software\Classes\dsinstaller" /ve /d "URL:Digital Solution Installer" /f >nul
reg add "HKCU\Software\Classes\dsinstaller" /v "URL Protocol" /d "" /f >nul
reg add "HKCU\Software\Classes\dsinstaller\DefaultIcon" /ve /d "\"%SystemRoot%\System32\shell32.dll\",2" /f >nul
reg add "HKCU\Software\Classes\dsinstaller\shell\open\command" /ve /d "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Normal -File \"%SCRIPT%\" \"%%1\"" /f >nul
echo.
echo Digital Solution Launcher registered for this Windows user.
echo You can now open the PeriService installation link from the Digital Solution web page.
echo Windows may show a browser confirmation and UAC approval when you install.
pause
