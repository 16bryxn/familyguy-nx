@echo off
rem familyguy-nx (2026-12-26): the player's shader tool's second run, with the shader_capture folder the release NRO
rem wrote on the (emulator's) SD card.
cd /d D:\fgbttm\familyguy-nx
python tools\fg_switch_shaders.py --game D:\fgbttm\game --captures D:\legomovie\emu\data\sdcard\switch\familyguy-nx\shader_capture --out out\shader_tool_second
