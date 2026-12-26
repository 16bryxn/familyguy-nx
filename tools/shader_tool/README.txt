familyguy-nx shader tool
========================

The Switch port carries none of the game's shaders. This tool makes them from your own copy of the game, on your PC:
it writes deko3d_glsl.bin, which goes on the SD card beside familyguy-nx.nro.

You need
- Windows 10 or 11 (64-bit), with the Microsoft Visual C++ Redistributable 2015-2022 (x64), which most PCs have
  (else: https://aka.ms/vs/17/release/vc_redist.x64.exe).
- Python 3.8 or newer (https://www.python.org/downloads/, tick "Add python.exe to PATH"). No extra modules.
- The folder of your extracted Family Guy: Back to the Multiverse disc (it has DEFAULT.XEX and the FGUY, FMV and Media
  folders).
- About 1 GB free on the PC while it works (its working folder is deleted at the end).
- An internet connection the first time: the tool downloads Microsoft's DirectX Shader Compiler (31 MB, from
  github.com/microsoft/DirectXShaderCompiler, release v1.10.2611) and keeps its dxcompiler.dll in bin\. Offline: download
  dxc_2026_11_26.zip from that release page yourself and put it in this folder (beside "Make shaders.bat").

Run it twice
The game makes 49 of its shaders while it runs (its menus' and its movies' shaders), so no file of the disc has them.
The first run makes the other 484; the game then saves the 49 to your SD card, and the second run adds them.

1. Drag your game folder onto "Make shaders.bat" (or double-click it, type the folder, and press Enter at the
   shader_capture question). It takes a few minutes.
2. Copy SD_CARD\switch\familyguy-nx\deko3d_glsl.bin to sdmc:/switch/familyguy-nx/ on your SD card.
3. Start the game on the Switch and let it reach the title screen (about 30 seconds; the intro movie and the first
   screens may be black or have no text this time: that is expected). Close it from the HOME menu.
   The game has now written sdmc:/switch/familyguy-nx/shader_capture/ (about 49 small files).
4. Copy that shader_capture folder to your PC, double-click "Make shaders.bat", type your game folder, then the
   shader_capture folder.
5. Copy the new SD_CARD\switch\familyguy-nx\deko3d_glsl.bin to the SD card again, replacing the first one.
   Done: from now on everything is drawn. (You can delete shader_capture from the SD card.)

The console compiles each shader the first time it is drawn, in the background, and keeps them in its cache: the
first play-through of an area can hitch briefly, later ones do not.
deko3d_glsl.bin and the shader_capture files are made from your game: do not share them.

What is in here: bin\ has Renut's shader translator (XenosRecomp, built from this port's source), SPIRV-Cross, zstd,
and xex_unpack.exe, a small program built from this port's source that reads DEFAULT.XEX (tools/phase0/xex_unpack.c).
tools\ has the Python steps from this port's source (tools\fg_switch_shaders.py describes them). licenses\ has their
licences. Microsoft's DirectX Shader Compiler is not included: the tool downloads it from Microsoft (above), checks it
is the official file, and saves its licence terms in licenses\DirectXShaderCompiler\.
