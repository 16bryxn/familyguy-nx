<h1 align=center>familyguy-nx</h1>

<p align=center>Family Guy: Back to the Multiverse (Xbox 360) on the Nintendo Switch: a static recompilation with a Direct3D-level renderer on deko3d.</p>

> [!NOTE]
> The game plays on a real Switch: at stock clocks about 29 frames a second with dips to about 24 in the heaviest
> scenes, and a steady 30 at CPU 1428 MHz / memory 1600 MHz. See "Known issues" below.

The game's PowerPC code is translated ahead of time to native ARM code (ReXGlue). The SDK answers the Xbox 360's system
calls, and Renut, a renderer on deko3d, answers its Direct3D calls. It is not an emulator. It was cloned from
[legobatman3-nx](https://github.com/16bryxn/legobatman3-nx) (itself from
[legomovie-nx](https://github.com/16bryxn/legomovie-nx), cut from
[renut_nx_ultimate_base](https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base), the base that collects the fixes
of the earlier Switch ports of Xbox 360 games). The game uses the link-time-generated Direct3D library (D3D9LTCG), so
the renderer's Direct3D map follows [ncaa14-nx](https://github.com/16bryxn/ncaa14-nx).

You need your own copy of the game (the Xbox 360 disc, title 415608C5). This repository holds no game files and no code
generated from a game.

## State

- **Plays on the console:** console run 1 (2026-12-26, about 40 minutes): the menus, the cutscenes, the first level
  and the start of the second, with the picture, music, voices and effects right.
- **Speed:** a profile-guided, link-time-optimised build (trained on that console run). At stock clocks about 29 fps most of the time, dipping to about 24 in the heaviest scenes,
  where the game's main thread runs out of time. At CPU 1428 MHz and memory 1600 MHz a steady 30. With four CPU cores
  the renderer's command work moves to the fourth. The first time a shader variant is drawn, it compiles in the
  background and can hitch briefly. It is cached on the SD card.
- **Not supported:** online play, title updates. Multiplayer and DLC are untested.

## Known issues

- The shaders take two runs of the PC tool, with one short start of the game in between: the game compiles 49 of its
  shaders (its Scaleform menus' and its Bink movies') while it runs, from text in DEFAULT.XEX, so no disc file holds
  them. The game saves them to the SD card and the second run adds them.
- The subtitles fell behind the voices on the training build at stock clocks. At CPU 1428 MHz / memory 1600 MHz
  they keep up; at stock clocks on this build it is not checked yet.
- Once, one character's voice line was not heard (the rest of the sound was). Not reproduced yet.
- Brief hitches the first time a shader variant is drawn.

To report a bug, turn the logs on and open an issue with them ([INSTALL.txt](docs/release/INSTALL.txt), "Reporting a
problem").

## Installing

Download the latest release from [Releases](https://github.com/16bryxn/familyguy-nx/releases).
[docs/release/INSTALL.txt](docs/release/INSTALL.txt) has every step: the SD card layout, making the shaders from your
own game on a PC, the forwarder and the CPU cores.

## Building, continuing and improving it

[docs/CONTINUING.md](docs/CONTINUING.md) is the place to start: the repository map, the build order, how each change
was tested, and the open work. [docs/fg-notes.md](docs/fg-notes.md) is this port's full running record, with every
finding, its evidence and its fix. [docs/building.md](docs/building.md) is the base's build guide: the steps are the
same.

## Documentation

| Page | What it is |
| --- | --- |
| [docs/CONTINUING.md](docs/CONTINUING.md) | **This port:** where it stands, building, testing, the open work |
| [docs/fg-notes.md](docs/fg-notes.md) | **This port:** the running record of every build, run, finding and decision |
| [docs/lb3-notes.md](docs/lb3-notes.md), [docs/notes.md](docs/notes.md), [docs/findings.md](docs/findings.md) | **legobatman3-nx's and legomovie-nx's** records and findings, kept as the worked examples this port followed |
| [docs/provenance.md](docs/provenance.md) | Where every file not written here came from, and the references' licences |
| [docs/release/](docs/release/) | **This port:** the release README and INSTALL |
| [docs/README.md](docs/README.md) | The base's index: where to start for each task, and what each page is |
| [docs/building.md](docs/building.md) | Building, code generation, the shaders, the Switch builds, PGO, tests |
| [docs/hand-and-machine-optimising-guide.md](docs/hand-and-machine-optimising-guide.md) | Machine copies and hand-written natives of hot functions, with the guard that checks them |
| [docs/ultimate-fixes.md](docs/ultimate-fixes.md) | Every fix the base took, with its source, evidence, tests and switch |
| [docs/off-by-default.md](docs/off-by-default.md) | The switches that are off by default, and why |

## Credits

- **legobatman3-nx**, **legomovie-nx** and **ncaa14-nx**, the same author's ports: this port was cloned from
  legobatman3-nx, and its Direct3D map follows ncaa14-nx's.
- **ChanseyIsTheBest**: the Switch ports and renut_nx_ultimate_base, which those ports were cut from.
- **ReXGlue SDK** by Tom Clay, with portions from **Xenia** (Ben Vanik and the Xenia contributors): the recompiler and
  the Xbox 360 runtime (BSD-3-Clause).
- **reNut** by masterspike52: the Direct3D-level renderer. **XenosRecomp** by hedge-dev and contributors: the shader
  translator (MIT).
- **nfsmw-nx** by StevensND (the SDK's Switch layer, the profiling and PGO method), **NFSMW Recompiled** by
  madelrandel-blip, **masseffect-nx** by NebadasSwifty, **NetherSX2_nx** by NaGaa95 (the four-core layout, MIT), and
  every port whose fixes the base carries (THIRD_PARTY_NOTICES.md, docs/ultimate-fixes.md).
- **recomp-playbook** by g-brrzzn (MIT). docs/provenance.md lists what each reference informed.
- plume, uam, deko3d and libnx (switchbrew, devkitPro), devkitA64, Dear ImGui, LZ4, ZXC, FFmpeg and libmspack (LGPL-2.1),
  fmt, spdlog, xxHash, toml++, glslang, SPIRV-Tools, SPIRV-Cross, zstd and the other libraries in
  [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Legal

No affiliation with Microsoft, Nintendo, Activision, 20th Century Fox, Fuzzy Door Productions or Heavy Iron Studios.
Family Guy and its characters are trademarks of their owners. This repository contains no game files and no code
generated from a game. Users must provide their own legally obtained copy, and everything made from it
(`app/generated/`, the shaders) is made on their own computer. Running homebrew requires custom firmware, which
violates Nintendo's terms of service and can get a console banned: your call.

Source code is provided under the GPL-3.0 License (see [LICENSE](LICENSE)), like the ports it builds on. The SDK keeps
its BSD-3-Clause license (see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).

Made with help from Claude (Anthropic).
