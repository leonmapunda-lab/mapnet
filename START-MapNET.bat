@echo off
setlocal EnableDelayedExpansion
title MapNET - starting
cd /d "%~dp0"
echo.
echo  MapNET Hotspot Platform - local demo
echo  ------------------------------------
where docker >nul 2>nul || (echo Docker Desktop is not installed. Get it from https://www.docker.com/products/docker-desktop/ then run this file again. & pause & exit /b 1)
docker info >nul 2>nul || (echo Docker Desktop is not running. Open Docker Desktop, wait until it says "Running", then run this file again. & pause & exit /b 1)
if not exist "apps\api\.env" copy "apps\api\.env.example" "apps\api\.env" >nul

rem Use the first free web port (port 80 is often taken or blocked on Windows)
docker compose stop web >nul 2>nul
set WEB_PORT=
for %%P in (8080 8088 8888 9080 18080) do (
  if not defined WEB_PORT (
    netstat -ano | findstr /R /C:"TCP  *[0-9.]*:%%P  *.*LISTENING" /C:"TCP  *\[::\]:%%P  *.*LISTENING" >nul || set WEB_PORT=%%P
  )
)
if not defined WEB_PORT set WEB_PORT=18080
echo Using web port !WEB_PORT!

echo Building and starting the services (first run takes 5-10 minutes)...
docker compose up -d --build postgres redis api web
if errorlevel 1 (
  echo.
  echo Start failed - see messages above.
  echo If it says the port is not available, close the program using port !WEB_PORT! or restart Windows and try again.
  pause & exit /b 1
)
echo Waiting for the API...
set /a TRIES=0
:wait
set /a TRIES+=1
if !TRIES! GTR 60 (echo The API did not start. Run: docker compose logs api & pause & exit /b 1)
timeout /t 3 >nul
curl -s http://localhost:!WEB_PORT!/api/v1/health | find "ok" >nul || goto wait
echo Loading demo data...
docker compose exec -T -e SEED_DEMO=true api node dist/infrastructure/database/seed.js
(
echo ^<html^>^<head^>^<meta charset="utf-8"^>^<title^>MapNET links^</title^>^</head^>^<body style="font-family:Arial;padding:30px"^>
echo ^<h2^>MapNET is running on port !WEB_PORT!^</h2^>
echo ^<p^>^<a href="http://localhost:!WEB_PORT!/login"^>Staff login (operator, partner, admin)^</a^>^</p^>
echo ^<p^>^<a href="http://localhost:!WEB_PORT!/p/MN-DEMO0001"^>Hotspot page - try a purchase^</a^>^</p^>
echo ^<p^>^<a href="http://localhost:!WEB_PORT!/app"^>Customer web app^</a^>^</p^>
echo ^<p^>^<a href="http://localhost:!WEB_PORT!/api/docs"^>API documentation^</a^>^</p^>
echo ^</body^>^</html^>
) > "MapNET links.html"
start "" "MapNET links.html"
start "" http://localhost:!WEB_PORT!/p/MN-DEMO0001
echo.
echo  MapNET is running at   http://localhost:!WEB_PORT!
echo  Captive portal demo:   http://localhost:!WEB_PORT!/p/MN-DEMO0001
echo  API documentation:     http://localhost:!WEB_PORT!/api/docs
echo  Mobile app server:     your-computer-IP:!WEB_PORT!   (see ipconfig)
echo  Database (DataGrip):   localhost:55432  db mapnet  user mapnet  password mapnet
echo  Log in: ops@mapnet.co.tz / MapNet@2026  (authenticator secret in README)
echo  To stop: run STOP-MapNET.bat
pause
