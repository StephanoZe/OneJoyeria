@echo off
REM ============================================================
REM  One Joyeria - arranca el backend en tu PC
REM  Sin variables DB_URL usa una base H2 en la carpeta data.
REM ============================================================
cd /d "%~dp0"
title One Joyeria

where java >nul 2>&1
if errorlevel 1 if "%JAVA_HOME%"=="" (
    echo No se encontro Java. Instala el JDK 21 desde https://adoptium.net
    echo y marca la opcion "Set JAVA_HOME" durante la instalacion.
    pause
    exit /b 1
)

echo Iniciando One Joyeria... la primera vez tarda unos minutos.
echo Cuando aparezca "Started OneJoyeriaApplication", la API estara en http://localhost:8089/api
echo Para detenerlo presiona Ctrl + C.
echo.
call "%~dp0mvnw.cmd" spring-boot:run
pause
