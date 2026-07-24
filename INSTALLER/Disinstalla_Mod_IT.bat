@echo off
chcp 65001 >nul
cd /d "%~dp0"
title Disinstalla mod IT (pulisce solo il gioco)

echo ================================================
echo  Rimuove BepInEx dalla cartella del gioco.
echo  Questa cartella TOOL resta intatta.
echo ================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Uninstall-Mod.ps1" %*
set EC=%ERRORLEVEL%
echo.
pause
exit /b %EC%
