@echo off
rem familyguy-nx (2026-12-26): the player's shader tool on this PC's game folder (from the repository's build trees),
rem with the PC run's captures as the SD's shader_capture folder; the output in out\shader_tool_test.
cd /d D:\fgbttm\familyguy-nx
python tools\fg_switch_shaders.py --game D:\fgbttm\game --captures app\out\pc\shader_capture --out out\shader_tool_test --keep-work
