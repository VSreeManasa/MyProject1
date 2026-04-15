@echo off
title IRUS - One Click Start
color 0A

echo ========================================
echo    STARTING IRUS APPLICATION
echo ========================================
echo.

:: Start MongoDB (if installed)
echo [1/3] Starting MongoDB...
net start MongoDB >nul 2>&1
if errorlevel 1 (
    echo ⚠️ MongoDB service not found, using direct connection...
) else (
    echo ✅ MongoDB started
)

:: Start Backend Server
echo [2/3] Starting Backend Server...
cd backend
start "IRUS Backend Server" cmd /k "npm start"
cd ..

:: Wait for server to start
timeout /t 3 /nobreak >nul

:: Open Dashboard
echo [3/3] Opening Dashboard...
start frontend\dashboard.html

echo.
echo ========================================
echo ✅ IRUS IS RUNNING!
echo ========================================
echo.
echo 📱 Dashboard opened in your browser
echo 🖥️ Backend running on http://localhost:5000
echo.
echo Press any key to close this window (server will keep running)
pause >nul