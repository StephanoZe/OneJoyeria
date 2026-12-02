@echo off
REM ============================================================
REM  One Joyeria - arma todo junto como en Render:
REM  compila Angular, lo copia dentro del backend y genera el JAR.
REM  Luego lo arranca en http://localhost:8089
REM ============================================================
cd /d "%~dp0"
title One Joyeria - empaquetar

echo [1/3] Compilando Angular...
cd frontend
call npm ci || goto error
call npx ng build --configuration production || goto error
cd ..

echo [2/3] Copiando Angular dentro del backend...
if exist backend\src\main\resources\static rmdir /s /q backend\src\main\resources\static
xcopy /e /i /q frontend\dist\onejoyeria-frontend\browser backend\src\main\resources\static >nul || goto error

echo [3/3] Generando el JAR...
cd backend
call mvnw.cmd -B clean package || goto error

echo.
echo Listo. Abre http://localhost:8089  (Ctrl + C para detener)
java -jar target\one-joyeria-1.0.0.jar
pause
exit /b 0

:error
echo.
echo Algo fallo. Revisa el primer error que aparece arriba.
pause
exit /b 1
