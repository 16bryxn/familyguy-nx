@echo off
rem legobatman3-nx: tools/switch_shaders.ps1 with its output in out\switch_shaders.log (run under tools/mem_watchdog.ps1).
cd /d D:\fgbttm\familyguy-nx
powershell -NoProfile -ExecutionPolicy Bypass -File D:\fgbttm\familyguy-nx\tools\switch_shaders.ps1 -Jobs 2 > D:\fgbttm\familyguy-nx\out\switch_shaders.log 2>&1
exit /b %ERRORLEVEL%
