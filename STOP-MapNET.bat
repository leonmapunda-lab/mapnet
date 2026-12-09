@echo off
cd /d "%~dp0"
docker compose stop
echo MapNET stopped. Your data is kept; run START-MapNET.bat to start again.
pause
