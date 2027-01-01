cd /d "%~dp0"
start "" cmd /c "timeout /t 3 >nul & start http://localhost:3000/health"
npm start
pause