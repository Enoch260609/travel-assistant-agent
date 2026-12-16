@echo off
chcp 65001 >nul
title Shanglv Travel Assistant - Web frontend (3001)
set "APPDIR=%~dp0"
set "APPDIR=%APPDIR:~0,-1%"
cd /d "%APPDIR%\web-next"
if not exist node_modules (
  echo First run: installing frontend dependencies, please wait 1-3 minutes ...
  call npm install --no-audit --no-fund
)
echo.
echo Starting web frontend on port 3001 ...
echo When you see "Ready", open http://localhost:3001 in your browser.
echo Keep this window open.
echo.
call npm run dev -- -p 3001
echo.
echo Frontend stopped.
pause
