@echo off
setlocal enabledelayedexpansion
title AI Course Learning Assistant - Startup

echo.
echo ============================================================
echo   AI-Powered Course Learning Assistant
echo   REVA University Major Project
echo ============================================================
echo.

:: ── Check Python ────────────────────────────────────────────
echo [1/5] Checking Python installation...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH.
    echo Please install Python 3.10 or higher from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation.
    pause
    exit /b 1
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set PYVER=%%v
echo OK: Python %PYVER% found.

:: ── Check Node.js ───────────────────────────────────────────
echo [2/5] Checking Node.js installation...
node --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js is not installed or not in PATH.
    echo Please install Node.js 18 or higher from https://nodejs.org/
    pause
    exit /b 1
)
for /f %%v in ('node --version') do set NODEVER=%%v
echo OK: Node.js %NODEVER% found.

:: ── Check .env file ─────────────────────────────────────────
echo [3/5] Checking environment configuration...
if not exist "backend\.env" (
    echo INFO: backend\.env not found. Creating from template...
    copy ".env.example" "backend\.env" >nul
    echo.
    echo ============================================================
    echo   ACTION REQUIRED:
    echo   Please edit backend\.env and add your Gemini API key.
    echo   Get a free key at: https://aistudio.google.com/
    echo ============================================================
    echo.
    echo After adding your API key, run this script again.
    pause
    exit /b 0
) else (
    echo OK: backend\.env found.
)

:: ── Create data directories ─────────────────────────────────
echo [4/5] Creating data directories...
if not exist "data\uploads" mkdir "data\uploads"
if not exist "data\chroma_db" mkdir "data\chroma_db"
echo OK: Data directories ready.

:: ── Setup Backend virtualenv if needed ──────────────────────
echo [5/5] Setting up Python virtual environment...
if not exist "backend\venv" (
    echo Creating virtual environment (this may take a minute)...
    cd backend
    python -m venv venv
    cd ..
    echo Virtual environment created.
)

:: ── Install backend dependencies ────────────────────────────
echo Installing/verifying backend dependencies...
cd backend
call venv\Scripts\activate.bat
pip install -r requirements.txt -q --disable-pip-version-check
if errorlevel 1 (
    echo ERROR: Failed to install backend dependencies.
    echo Try running: pip install -r requirements.txt
    pause
    exit /b 1
)
echo OK: Backend dependencies installed.
cd ..

:: ── Install frontend dependencies ────────────────────────────
echo Installing/verifying frontend dependencies...
if not exist "frontend\node_modules" (
    cd frontend
    npm install --silent
    if errorlevel 1 (
        echo ERROR: Failed to install frontend dependencies.
        pause
        exit /b 1
    )
    cd ..
)
echo OK: Frontend dependencies ready.

:: ── Launch servers ──────────────────────────────────────────
echo.
echo ============================================================
echo   Starting servers...
echo   Backend:  http://localhost:8000
echo   Frontend: http://localhost:5173
echo   API Docs: http://localhost:8000/docs
echo ============================================================
echo.
echo NOTE: The first startup may take 1-2 minutes while the
echo       AI embedding model downloads (~90MB).
echo.

:: Start backend in a new window
start "AI Assistant - Backend (FastAPI)" cmd /k "cd /d %~dp0backend && call venv\Scripts\activate.bat && echo Starting FastAPI backend... && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"

:: Wait a moment for backend to start
timeout /t 3 /nobreak >nul

:: Start frontend in a new window
start "AI Assistant - Frontend (Vite)" cmd /k "cd /d %~dp0frontend && echo Starting React frontend... && npm run dev"

:: Wait for frontend to start
timeout /t 5 /nobreak >nul

:: Open browser
echo Opening application in your browser...
start http://localhost:5173

echo.
echo ============================================================
echo   Application is starting!
echo   
echo   - Close the Backend and Frontend windows to stop.
echo   - If the browser opens too early, refresh after 10 seconds.
echo ============================================================
echo.
pause
