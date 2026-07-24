@echo off
chcp 65001 >nul
cd /d "%~dp0"
title Pass The Fear - Installa mod Italiana (BepInEx)

echo ================================================
echo  Installazione mod IT (tool portabile)
echo  Rileva automaticamente la cartella del gioco
echo ================================================
echo.

where powershell >nul 2>&1
if errorlevel 1 (
  echo [ERRORE] PowerShell non trovato.
  pause
  exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0mod\Install-Mod.ps1" %*
set EC=%ERRORLEVEL%
echo.
if not "%EC%"=="0" (
  echo Installazione fallita (codice %EC%).
  pause
  exit /b %EC%
)
pause
