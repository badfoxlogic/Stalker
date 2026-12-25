@echo off
set "GODOT=%~dp0..\GODOT\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" set "GODOT=%~dp0..\..\TOOLS\Godot_4.8\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
    echo Godot 4.8 was not found at:
    echo %GODOT%
    pause
    exit /b 1
)
"%GODOT%" --rendering-method mobile --path "%~dp0." "res://scenes/pripyat_city.tscn"
