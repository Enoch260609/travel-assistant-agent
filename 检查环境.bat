@echo off
chcp 65001 >nul
title Shanglv Travel Assistant - Health check
set "APPDIR=%~dp0"
set "APPDIR=%APPDIR:~0,-1%"
echo ================================================
echo   Shanglv Travel Assistant - environment check
echo ================================================
echo.

echo [1/5] Docker running ...
docker version --format "    Docker client {{.Client.Version}} / server {{.Server.Version}}" 2>nul
if errorlevel 1 echo     [FAIL] Docker is not running. Start Docker Desktop first.
echo.

echo [2/5] Image shanglv:ready installed ...
docker image inspect shanglv:ready --format "    [OK] installed, size {{.Size}} bytes" 2>nul
if errorlevel 1 echo     [FAIL] image shanglv:ready not found
echo.

echo [3/5] Embedding model data\models\bge-m3 ...
if exist "%APPDIR%\data\models\bge-m3\pytorch_model.bin" echo     [OK] found
if not exist "%APPDIR%\data\models\bge-m3\pytorch_model.bin" echo     [FAIL] missing - knowledge-base Q and A will fail
echo.

echo [4/5] Frontend dependencies web-next\node_modules ...
if exist "%APPDIR%\web-next\node_modules" echo     [OK] installed
if not exist "%APPDIR%\web-next\node_modules" echo     [INFO] missing - the frontend script will install them
echo.

echo [5/5] Node / npm version ...
node -v 2>nul
if errorlevel 1 echo     [INFO] Node.js not found - web UI unavailable, CLI still works
call npm -v 2>nul
echo.

echo [extra] API key filled in config.py ...
findstr /C:"sk-" "%APPDIR%\config.py" >nul 2>&1
if errorlevel 1 echo     [FAIL] no key yet - edit config.py first, see guide section 4
if not errorlevel 1 echo     [OK] key found
echo.
echo ================================================
echo   Done. If everything is OK, run the CLI script.
echo ================================================
pause
