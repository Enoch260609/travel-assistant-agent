@echo off
chcp 65001 >nul
title Shanglv Travel Assistant - Rebuild knowledge base
set "APPDIR=%~dp0"
set "APPDIR=%APPDIR:~0,-1%"
cd /d "%APPDIR%"
echo Rebuilding knowledge base index (requires data\models\bge-m3) ...
echo This takes 1-3 minutes. Please wait.
echo.
docker run --rm -e AIGC_APP_ID=kb-init-placeholder -v "%APPDIR%:/app" -w /app shanglv:ready python skills/ask-question/script/init_knowledge_base.py
echo.
echo Done. Success line ends with the knowledge base init completed banner.
pause
