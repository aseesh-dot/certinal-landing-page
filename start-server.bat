@echo off
cd /d "%~dp0"
echo.
echo Starting Live Server at http://localhost:8000/
echo Open this URL in your browser. Press Ctrl+C to stop.
echo.
python -m http.server 8000
pause
