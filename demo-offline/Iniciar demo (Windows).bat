@echo off
title Delicia Doces - demonstracao offline
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo.
  echo  O Node.js nao esta instalado neste computador.
  echo  Instale a versao LTS em https://nodejs.org e rode de novo.
  echo.
  pause
  exit /b 1
)
node iniciar.mjs
pause
