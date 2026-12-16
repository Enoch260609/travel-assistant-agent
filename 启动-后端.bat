@echo off
chcp 65001 >nul
title Shanglv Travel Assistant - API backend (8000)
set "APPDIR=%~dp0"
set "APPDIR=%APPDIR:~0,-1%"
cd /d "%APPDIR%"
echo Starting API backend on port 8000 ...
echo Wait for "Uvicorn running on http://0.0.0.0:8000". Keep this window open.
echo.
docker run --rm -p 8000:8000 -v "%APPDIR%:/app" -w /app shanglv:ready python -m uvicorn server:app --host 0.0.0.0 --port 8000
echo.
echo Backend stopped. If the port was already in use, close the program using port 8000.
pause
