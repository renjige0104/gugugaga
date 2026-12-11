@echo off
setlocal
title GuguGaga - Download and install to desktop
echo GuguGaga desktop companion - one-click installer
echo Windows 10/11 x64 and ARM64. No Git, Node.js or administrator rights needed.
echo.
set "GUGU_SCRIPT=%~dp0install.ps1"
if exist "%GUGU_SCRIPT%" goto install
set "GUGU_SCRIPT=%TEMP%\gugugaga-install-%RANDOM%-%RANDOM%.ps1"
powershell.exe -NoLogo -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/renjige0104/gugugaga/main/install.ps1' -OutFile $env:GUGU_SCRIPT -TimeoutSec 120 } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 goto failed
:install
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%GUGU_SCRIPT%"
if errorlevel 1 goto failed
echo.
echo Completed. Use the GuguGaga shortcut on your desktop next time.
pause
exit /b 0
:failed
echo.
echo Installation failed. Please keep this error message for troubleshooting.
echo Manual download: https://github.com/renjige0104/gugugaga/releases/latest
pause
exit /b 1
