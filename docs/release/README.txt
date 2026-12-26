familyguy-nx: Family Guy: Back to the Multiverse (Xbox 360, title 415608C5) on the Nintendo Switch
==================================================================================================

Version 0.1.0 (2026-12-26): the first release.

A static recompilation of the Xbox 360 game's code to native ARM code for the Switch, with a Direct3D-level renderer
on deko3d (the Switch's own graphics API). It is not an emulator: the game's PowerPC code was translated ahead of
time, and native code answers the Xbox 360's system and graphics calls.

You need your own copy of the game (the Xbox 360 disc). This package holds no game files and no game data: only the
recompiled program, its settings, the PC tool that makes the shaders from your own game, and these texts.
INSTALL.txt has the steps.

State
-----
- The game plays on a real Switch: the story mode's levels, menus, cutscenes, music, voices and effects, with the
  picture right.
- Speed: at stock clocks about 29 frames a second most of the time, with dips to about 24 in the heaviest scenes. At
  CPU 1428 MHz and memory 1600 MHz a steady 30. The first time a shader variant is drawn it compiles in the background
  and can hitch briefly. It is cached on the SD card, so that does not happen again.
- The build is profile-guided and link-time optimised (trained on a 40-minute console play session).
- The game uses all four CPU cores when the launcher gives them (INSTALL.txt, "Launching").
- Not supported: online play, title updates. Multiplayer and DLC are untested.

Known issues
------------
- Setting up the shaders takes two runs of the PC tool, with one short start of the game in between: the game makes
  some of its shaders while it runs (INSTALL.txt, "The shaders").
- The subtitles fell behind the voices on the training build at stock clocks. At CPU 1428 MHz / memory 1600 MHz
  they keep up; at stock clocks on this build it is not checked yet.
- Once, one character's voice line was not heard (the other sounds were). Not reproduced yet.
- Brief hitches the first time a shader variant is drawn (see above).
To report a bug: INSTALL.txt, "Reporting a problem".

Credits
-------
This port stands on the work of many projects and people:

- legobatman3-nx and legomovie-nx, the same author's LEGO ports: this port was cloned from legobatman3-nx. The
  renderer's Direct3D map follows ncaa14-nx, the same author's port of NCAA Football 14 (the same Direct3D library).
- renut_nx_ultimate_base and the Switch ports by ChanseyIsTheBest: the base those ports were cut from, with the fixes
  and optimisations collected from every port before it.
- ReXGlue SDK by Tom Clay, with portions from Xenia (Ben Vanik and the Xenia contributors): the recompiler and the
  Xbox 360 runtime. BSD-3-Clause.
- reNut by masterspike52: the Direct3D-level renderer. XenosRecomp by hedge-dev and contributors: the shader
  translator. MIT.
- nfsmw-nx by StevensND (the SDK's Switch layer, the profiling and PGO method), NFSMW Recompiled by madelrandel-blip,
  masseffect-nx by NebadasSwifty, NetherSX2_nx by NaGaa95 (the four-core layout; MIT), and every port whose fixes the
  base carries (THIRD_PARTY_NOTICES.md lists them).
- recomp-playbook by g-brrzzn (MIT).
- plume, uam, deko3d and libnx (switchbrew, devkitPro), devkitA64, Dear ImGui, LZ4, ZXC, FFmpeg and libmspack
  (LGPL-2.1), fmt, spdlog, xxHash, toml++, glslang, SPIRV-Tools, SPIRV-Cross, zstd and the other libraries listed
  with their licences in THIRD_PARTY_NOTICES.md.

Licence
-------
The port's own code is GPL-3.0 (LICENSE). The SDK keeps its BSD-3-Clause licence, and the shader translator's changes
are MIT, as their folders say. The source of this exact build is published with it (source_<commit>.tgz). FFmpeg and
libmspack are LGPL: the source and docs/building.md have everything needed to rebuild and relink the NRO with a
modified version of them.

No affiliation with Microsoft, Nintendo, Activision, 20th Century Fox, Fuzzy Door Productions or Heavy Iron Studios.
Family Guy and its characters are trademarks of their owners. Running homebrew requires custom firmware, which
violates Nintendo's terms of service and can get a console banned: your call.

Made with help from Claude (Anthropic).
