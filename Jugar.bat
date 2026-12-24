@echo off
rem Abre el juego con doble clic. Antes importa los dibujos y audios nuevos.
rem Si Godot esta en otra carpeta, define la variable de entorno GODOT con su ruta.
setlocal
cd /d "%~dp0"
if not defined GODOT set "GODOT=%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
if not exist "%GODOT%" (
	echo No se encontro Godot en:
	echo   %GODOT%
	pause
	exit /b 1
)
echo Preparando el juego...
"%GODOT%" --headless --path . --import >nul 2>&1
echo Abriendo el juego. Esta ventana se cierra sola al salir.
"%GODOT%" --path . %*
if errorlevel 1 pause
