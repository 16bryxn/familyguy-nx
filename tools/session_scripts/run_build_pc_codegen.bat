@echo off
cd /d D:\fgbttm\familyguy-nx
set JOBS=2
call D:\fgbttm\familyguy-nx\tools\build_pc.bat --target renut_codegen > D:\fgbttm\familyguy-nx\out\build_pc_codegen.log 2>&1
exit /b %ERRORLEVEL%
