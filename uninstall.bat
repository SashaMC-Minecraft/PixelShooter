@echo off
rem =====================================================================
rem  PixelShooter uninstaller (Windows)
rem  Removes everything installed by setup.bat:
rem    - %LOCALAPPDATA%\PixelShooter   (program + in-game saves/logs)
rem    - desktop shortcut "PixelShooter.lnk"
rem    - optionally the settings folder  %USERPROFILE%\.pixelshooter
rem  When this script lives inside the install folder it relaunches
rem  itself from TEMP first, so it can delete its own folder.
rem  Repo: https://github.com/SashaMC-Minecraft/PixelShooter
rem =====================================================================
setlocal EnableDelayedExpansion
title PixelShooter Uninstall

set "REPO=SashaMC-Minecraft/PixelShooter"
set "ROOT=%LOCALAPPDATA%\PixelShooter"
set "CFG=%USERPROFILE%\.pixelshooter"

echo  ==========================================
echo    PixelShooter  -  uninstall
echo    (c) SashaMC 2026
echo  ==========================================
echo.

rem ---- self-relocation: run from TEMP if placed inside ROOT ----
echo "%~f0" | findstr /i /c:"%ROOT%" >nul
if not errorlevel 1 (
  if /i not "%~f0"=="%TEMP%\ps-uninstall.bat" (
    copy /y "%~f0" "%TEMP%\ps-uninstall.bat" >nul 2>nul
    if errorlevel 1 (echo [x] cannot stage uninstaller in TEMP & goto :fail)
    cmd /c "%TEMP%\ps-uninstall.bat"
    set "RC=!errorlevel!"
    del /q "%TEMP%\ps-uninstall.bat" 2>nul
    exit /b !RC!
  )
)

rem ---- close a running game ----
taskkill /f /im PixelShooter.exe >nul 2>nul
timeout /t 1 /nobreak >nul 2>nul

rem ---- confirm ----
choice /c YN /m "Remove PixelShooter and all program files"
if errorlevel 2 (echo [..] cancelled. & exit /b 0)

rem ---- desktop shortcut (real Desktop incl. OneDrive, then plain paths) ----
powershell -NoProfile -Command "Remove-Item -LiteralPath ([Environment]::GetFolderPath('Desktop')+'\PixelShooter.lnk') -Force -ErrorAction SilentlyContinue" 2>nul
del /q "%USERPROFILE%\Desktop\PixelShooter.lnk" 2>nul
del /q "%USERPROFILE%\OneDrive\Desktop\PixelShooter.lnk" 2>nul
echo [ok] desktop shortcut removed (if it existed).

rem ---- program folder ----
if exist "%ROOT%" (
  echo [..] removing %ROOT% ...
  rmdir /s /q "%ROOT%" 2>nul
  if exist "%ROOT%" (echo [x] could not remove %ROOT% & goto :fail)
  echo [ok] program files removed.
) else (
  echo [..] %ROOT% not found - nothing installed by setup.bat.
)

rem ---- optional settings ----
if exist "%CFG%" (
  choice /c YN /m "Also remove settings and profile"
  if not errorlevel 2 (
    rmdir /s /q "%CFG%" 2>nul
    echo [ok] settings removed.
  ) else (
    echo [..] settings kept.
  )
)

echo.
echo [ok] uninstall finished. Thanks for playing!
pause
exit /b 0

:fail
echo [x] uninstall aborted. You can remove the folders above by hand:
echo     %ROOT%
echo     %CFG%
pause
exit /b 1
