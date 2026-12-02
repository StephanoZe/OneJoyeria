@echo off
cd /d "%~dp0"
title Pruebas unitarias - One Joyeria
call "%~dp0mvnw.cmd" test
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0reporte-pruebas.ps1"
