@echo off
cd /d "%~dp0"
set /p CUENTA=Cuenta de GitHub de ESTE equipo: 
set /p DUENO=Cuenta duena del hub (Enter = gustavws12): 
if "%DUENO%"=="" set DUENO=gustavws12
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\enviar_al_hub.ps1" -Cuenta %CUENTA% -Dueno %DUENO%
pause
