@echo off
rem =====================================================================
rem  PixelShooter one-click installer (Windows)
rem  Detects nothing fancy: downloads latest.yml index, resolves the
rem  Windows package for the requested (or latest) version, downloads,
rem  unpacks to %LOCALAPPDATA%\PixelShooter and creates a desktop shortcut.
rem  Usage:  setup.bat            install latest
rem          setup.bat v2.1       install a specific version
rem  Repo: https://github.com/SashaMC-Minecraft/PixelShooter
rem =====================================================================
setlocal EnableDelayedExpansion
title PixelShooter Setup

set "REPO=SashaMC-Minecraft/PixelShooter"
set "YML=https://raw.githubusercontent.com/%REPO%/main/latest.yml"
set "DEST=%LOCALAPPDATA%\PixelShooter"
set "WANT=%~1"

echo  ==========================================
echo    PixelShooter  -  one-click setup
echo    (c) SashaMC 2026
echo  ==========================================
echo.

rem ---- fetch index ----
echo [..] fetching download index latest.yml ...
set "TMPD=%TEMP%\psetup_%RANDOM%"
mkdir "%TMPD%" 2>nul
curl -fsSL "%YML%" -o "%TMPD%\latest.yml" || (echo [x] cannot fetch latest.yml, check network & goto :fail)

rem ---- resolve latest tag ----
for /f "tokens=2" %%a in ('findstr /b "latest:" "%TMPD%\latest.yml"') do set "LATEST=%%a"
if not defined LATEST (echo [x] bad index & goto :fail)
if "%WANT%"=="" set "WANT=%LATEST%"

rem ---- find windows url for the wanted tag ----
set "URL="
for /f "tokens=2" %%u in ('findstr /c:"releases/download/%WANT%/PixelShooter-Windows" "%TMPD%\latest.yml"') do set "URL=%%u"
if not defined URL (echo [x] no Windows package for version %WANT% & goto :fail)
for %%f in ("%URL%") do set "FILE=%%~nxf"

echo [ok] version %WANT%  file %FILE%
echo [..] downloading (may take a while on slow networks) ...
curl -fsSL "%URL%" -o "%TMPD%\%FILE%" || (echo [x] download failed & goto :fail)

rem ---- unzip to %LOCALAPPDATA%\PixelShooter ----
echo [..] installing to %DEST% ...
if exist "%DEST%" rmdir /s /q "%DEST%" 2>nul
mkdir "%DEST%" 2>nul
powershell -NoProfile -Command "Expand-Archive -LiteralPath '%TMPD%\%FILE%' -DestinationPath '%DEST%' -Force" || (echo [x] unzip failed & goto :fail)

set "EXE=%DEST%\PixelShooter\PixelShooter.exe"
if not exist "%EXE%" set "EXE=%DEST%\PixelShooter.exe"
if not exist "%EXE%" (echo [x] PixelShooter.exe not found in package & goto :fail)

rem ---- desktop shortcut ----
powershell -NoProfile -Command "$ws=New-Object -ComObject WScript.Shell; $s=$ws.CreateShortcut([Environment]::GetFolderPath('Desktop')+'\PixelShooter.lnk'); $s.TargetPath='%EXE%'; $s.WorkingDirectory=(Split-Path '%EXE%'); $s.Save()" 2>nul

rem ---- fetch uninstaller into install folder ----
echo [..] downloading uninstaller ...
curl -fsSL "https://raw.githubusercontent.com/%REPO%/main/uninstall.bat" -o "%DEST%\uninstall.bat" && (echo [ok] saved to %DEST%\uninstall.bat) || (echo [..] uninstaller download failed, not fatal - get it later from the repo)

del /q "%TMPD%\latest.yml" "%TMPD%\%FILE%" 2>nul
rmdir /q "%TMPD%" 2>nul

echo.
echo [ok] installed.  launch: %EXE%
echo      desktop shortcut "PixelShooter" created.  enjoy!
if "%~1"=="" "%EXE%"
exit /b 0

:fail
echo [x] setup aborted. You can still download manually from
echo     https://github.com/%REPO%/releases/latest
exit /b 1
