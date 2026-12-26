@echo off
rem familyguy-nx: makes deko3d_glsl.bin (the game's shaders for the Switch) from your own Family Guy: Back to the
rem Multiverse files. Drag the folder of your extracted disc onto this file, or run it and type the folder.
rem Second run: also give the shader_capture folder from your SD card (sdmc:/switch/familyguy-nx/shader_capture).
setlocal
cd /d "%~dp0"
where python >nul 2>nul
if errorlevel 1 (
  echo Python 3 is needed: install it from https://www.python.org/downloads/ ^(tick "Add python.exe to PATH"^), then run this again.
  pause
  exit /b 1
)
set "GAME=%~1"
set "CAPTURES=%~2"
if "%GAME%"=="" set /p "GAME=Folder of your extracted Family Guy: Back to the Multiverse disc (it has DEFAULT.XEX and FGUY): "
if "%~1"=="" set /p "CAPTURES=The shader_capture folder from your SD card (press Enter on the first run): "
if "%CAPTURES%"=="" (
  python "%~dp0tools\fg_switch_shaders.py" --game "%GAME%"
) else (
  python "%~dp0tools\fg_switch_shaders.py" --game "%GAME%" --captures "%CAPTURES%"
)
echo.
pause
