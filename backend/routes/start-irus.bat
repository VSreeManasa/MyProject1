@echo off
title IRUS - Auto Setup & Run
color 0A

echo.
echo ╔════════════════════════════════════════╗
echo ║   INDIAN RAILWAYS UNIFORCE SYSTEM      ║
echo ║         ONE-CLICK AUTO SETUP           ║
echo ╚════════════════════════════════════════╝
echo.

:: Check if setup is already done
if exist "backend\node_modules" (
    echo ✅ IRUS already installed!
    echo Starting application...
    call start-irus.bat
    exit /b
)

:: Run setup
echo 📦 First time setup - Installing IRUS...
echo This will take 2-3 minutes...
echo.

call setup-irus.bat

echo.
echo 🎉 Setup complete! Starting application...
timeout /t 2 /nobreak >nul
call start-irus.bat