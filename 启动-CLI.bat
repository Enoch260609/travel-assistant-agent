@echo off
chcp 65001 >nul
title Shanglv Travel Assistant - CLI
set "APPDIR=%~dp0"
set "APPDIR=%APPDIR:~0,-1%"
cd /d "%APPDIR%"
echo Starting Shanglv Travel Assistant (CLI mode) ...
echo If image "shanglv:ready" is missing, start Docker Desktop first.
echo.
docker run --rm -it -v "%APPDIR%:/app" -w /app shanglv:ready python cli.py
echo.
echo Exited. If there was an error, see section 8 of the Windows guide.
pause
