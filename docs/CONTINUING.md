# Continuing familyguy-nx

This page is for anyone who picks the port up. It covers where it stands, how to build and test it, what is still
open, and where to find the evidence for each decision. It was written on 2026-12-26, at release 0.1.0 (the final
build: PGO from one console training run, LTO, the copies in place; no machine copies or hand-written natives yet).

## Where it stands

**Plays on the console.** Family Guy: Back to the Multiverse (Xbox 360, title 415608C5) plays on a real Switch: the
menus, the cutscenes, the first level and the start of the second in console run 1 (2026-12-26, about 40 minutes,
four cores). At stock clocks about 29 fps most of the time, with dips to about 24 in the heaviest scenes; at CPU
1428 MHz and memory 1600 MHz a steady 30. What is still open:

- **The dips at stock clocks.** In console run 1 (the training build, stock clocks) the main thread was about 80 %
  busy, mostly in the game's own render-setup code (sub_821ED278, sub_822001C8, sub_821B73A0, sub_821E7150, each
  3-5 %), and the renderer's thread was busy 15-29 ms a frame in levels (about 1,000-1,200 draws a frame).
- **The shaders take two runs of the player's tool.** 49 of the game's shaders are compiled at run time by the D3DX
  compiler linked into the game, from HLSL text in DEFAULT.XEX: Scaleform's (cxmul, cxadd, srctex...) and Bink's
  YUV-to-RGB ones. No disc file holds their containers, and translations of them would be game data, so the release
  NRO saves them to `shader_capture/` on the SD (Renut's CaptureMissingShader, at create time; the game makes all of
  them in its first seconds) and the tool's second run (`--captures`) adds them.
- **Subtitles fell behind the voices** in run 1 (the training build, stock clocks); in run 2 at CPU 1428 MHz / memory
  1600 MHz they keep up (the user, 2026-12-26), at stock clocks not checked yet. Not looked into: the guess is a game
  clock that advances by a clamped frame time while the voices play in real time.
- **One voice line was silent once** (Mort's, run 1). The log had no audio error or dropped data. Not reproduced.
- **Shader variants compile on the console** the first time each is drawn (a brief hitch), as in the other ports.
- **Not supported:** online play and title updates. Multiplayer and DLC are untested.

## What it is

A ReXGlue static recompilation. The game's PowerPC code is translated ahead of time to C++ and compiled for the
Switch's ARM cores. The SDK (`sdk/`, a ReXGlue/Xenia fork) answers the Xbox 360's system calls, and Renut answers its
Direct3D calls: a Direct3D-level renderer on deko3d (`app/src/renut_engine/`). It was cloned from legobatman3-nx (its
history kept), itself from legomovie-nx, cut from renut_nx_ultimate_base. Family Guy links the link-time-generated
Direct3D library (D3D9LTCG, XDK 2.0.21119), not the LEGO ports' plain D3D9, so the renderer's hook map was rebuilt on
ncaa14-nx's model (docs/fg-notes.md, "The renderer map").

## Repository map

| Where | What |
|---|---|
| `app/` | the port: CMake project, Renut, tomls (`familyguy_switch_defaults.toml` is compiled into the NRO; `familyguy_switch.toml` is the player's), codegen config (`renut_config.toml`, `renut_manifest.toml`, `config/renut_funcs.toml`) |
| `app/generated/` | the generated C++ (git-ignored: it is made from the game) |
| `app/out/<build>/` | build folders (git-ignored): `pc`, `switch-pgo-gen` (training), `switch-pgo-use` (play and release) |
| `sdk/` | the ReXGlue SDK fork: kernel, XAM, file system, the Switch layer |
| `tools/` | code generation, `post_codegen.py` and its passes, the renderer map (`renut_hook_map_fg.txt`, `renut_device_data_fg.txt`, `renut_hook_remap_fg.py`), shader tools, build scripts, the release packager (`package_release_fg.py`), the player's shader tool (`fg_switch_shaders.py`, `shader_tool/`), the emulator runner (`run_ryujinx.ps1`), the PC runner (`run_pc.ps1`) |
| `tools/session_scripts/` | the build wrappers the last sessions used |
| `pgo-inplace/` | the PGO profile the play builds read: console run 1's counts (not committed: counts of the recompiled game code; make your own, see "PGO") |
| `docs/fg-notes.md` | the running record: every build, run, finding and decision, in order |
| `docs/lb3-notes.md`, `docs/notes.md`, `docs/findings.md` | legobatman3-nx's and legomovie-nx's records: the worked examples this port followed |
| `docs/provenance.md` | where every file not written here came from, and the reference ports' licences |
| `docs/release/` | the release README and INSTALL |

## Building

You need your own extracted copy of the game: the disc's `DEFAULT.XEX` (11,907,072 bytes, SHA-1
`37352c5f900f36674287941a93423383200cba60`), plus the `FGUY` folder (69 `.ho` archives, the shaders stored raw in
them), `FMV` (Bink movies) and `Media` (FMOD banks). Nothing made from it is committed.

Tools (Windows): Visual Studio Build Tools (CMake, Ninja), LLVM clang (MSYS2 clang64), Python 3 (with `xxhash` and
`zstandard` for speed; the shader steps also run without them), and devkitPro (devkitA64, libnx, deko3d, uam,
elf2nro). `tools/pc_env.bat` and `tools/build_switch.bat` name the paths: edit them for your machine.

The order (docs/building.md has the detail):

1. `tools\build_host.bat`: the host code generator.
2. Code generation: `tools/codegen.ps1` in `app/`, then `python tools/post_codegen.py` **in full**. It has no
   `--help`: any call is a full run. Never run it under a timeout or with its output piped into `head`. If it stops
   early, run it again in full. On a fresh build folder, `tools/session_scripts/run_build_pc_codegen.bat` (the
   `renut_codegen` target) runs both once. Then `python tools/renut_hook_remap_fg.py` (297 hooked, 45 unhooked; a
   second run changes 0 files).
3. The PC build (`tools/session_scripts/run_build_pc.bat`). Play it on the PC before any Switch build
   (`tools/run_pc.ps1`, with `--input_script` for driven input): the PC is where picture bugs are found and checked.
   The XenosRecomp it builds needs the Visual Studio environment (`tools/pc_env.bat`): build it through this script.
4. The game's shaders for the Switch: `tools/renut_shader_dump.py --image <image> --scan <every .ho> --dumps
   <the PC's shader_capture> --out out/renut_shader_dump` (the PC run's captures are the 49 run-time shaders), then
   `tools/session_scripts/run_switch_shaders.bat`. Two containers crash XenosRecomp (`ps_ad5821c1cb6ae486`,
   `vs_e2eea14f935daf75`: kept in `out/renut_shader_quarantine`, open) and one capture never translates
   (`vs_229959b47b811a2f`, a freed shader's memory).
5. The Switch build, through a wrapper in `tools/session_scripts/`. A PGO-use build with LTO peaked at about 66 % of
   16 GB at `-j2`. LTO needs devkitPro's `make` at the end of `PATH`.
6. After every Switch build, run `python tools/fixed_ctx_check.py <the unstripped ELF>`. It must report 0 functions
   changing x27 (the guest context register).

### PGO

1. Build the training NRO (`build_switch_pgo_gen.bat`). Play it on the console for 30+ minutes, close it from HOME,
   then bring back `sdmc:/switch/familyguy-nx/pgo/*.stream`.
2. Run `python tools/pgo_merge.py <the streams' folder> pgo-inplace --gen-build app/out/switch-pgo-gen/renut`. It
   refuses to run if `.gcda` files are already there: move the old profile aside first.
3. Build the use NRO (`build_switch_pgo_use.bat`, or `build_switch_release.bat` for the release form). Do not rerun
   `post_codegen.py` between training and use: any function changed after training loses its profile.

## Testing

- **Emulator:** Ryujinx (Ryubing with this port's patch), through `tools/run_ryujinx.ps1`. Always pass `-Toml`: it
  adds `renut_prefetch_selftest = false`, without which the emulator stops at the first frame (the self-test reads
  past the guest heap on purpose, which the console allows and the emulator does not). On a fresh save the title's
  START brings an Autosave notice that needs A, and the title replays its attract movie after about 40 s idle.
  `nfsmw_captura_cada_s` in the toml writes screenshots. Emulator runs only show that nothing broke: speed is measured
  on a console.
- **Console:** a console run package is the NRO, a toml and a short STEPS.txt. Logs come back from
  `sdmc:/switch/familyguy-nx/logs`; the renut log's 10-second lines (frames, render thread ms, GPU ms, draws) give
  the fps distribution. `banjo_cpu_profiler = true` writes a sampled profile, which `tools/switch-cpu-profile.py` names
  with the same build's ELF (devkitA64's `bin` must be on `PATH`).

## Findings worth knowing first

- **D3DDevice_GetRasterStatus is bound natively** (82130870): the movie player waits for the vertical blank in a loop
  on the display's scan-line counter, which no graphics system answers under Renut, so the intro hung.
- **BeginIndexedVertices (8212E470) must be hooked**: unhooked, its flush hit a KeBugCheckEx 0xF5 on the first draw.
- **XenosRecomp keeps ps for an undefined scalar opcode**: a capture's filler words decoded as opcode 63, and the
  translator wrote `ps = saturate();`, which DXC refused.
- `thread_semaphore_address_wait = true` (legobatman3-nx's job-system fix) is on here too.
- docs/fg-notes.md has the rest, each with its evidence.

## The open work, in the order worth doing

1. **The stock-clock dips.** Profile a heavy scene on the console (`banjo_cpu_profiler = true`, the same build's ELF
   kept) and look at the main thread. Machine copies (`tools/switch_hot_bulk.py --pgo pgo-inplace`, then
   `post_codegen.py`) are untried on this port; each must pass the PC guard (`tools/run_pc_verify.ps1`). A new PGO
   round after big changes.
2. **The subtitles below 30 fps.** Find the subtitle timer (the dialogue's start and the subtitle's end) and check
   how it advances when a frame takes longer than 33 ms.
3. **One-step shaders.** The run-time shaders' sources are fixed text in DEFAULT.XEX; a way to make their containers
   on the player's PC (without the Xbox 360's compiler) would remove the second run.
4. **The two quarantined shaders**: find why XenosRecomp crashes on them (a debug build of the translator).
5. **Release upkeep.** `tools/fg_switch_shaders.py` must keep finding every container (about 500 on the disc, 49
   captured). A new build that changes the shader translator or the GLSL passes needs players to remake
   `deko3d_glsl.bin`: say so in the release notes.

## The release

1. `python tools/renut_release_shaders.py --empty-table` (the NRO gets an empty shader table).
2. `tools/session_scripts/build_switch_release.bat`, from a clean, committed tree.
3. Run the shader tool on a game folder, start the release NRO with the `deko3d_glsl.bin` it made, run the tool again
   with the `shader_capture` folder the NRO wrote, and start it again (emulator, then console).
4. `python tools/package_release_fg.py --version X --build app/out/switch-pgo-use`. It refuses a dirty tree, an NRO
   older than its sources, game shaders built in, any game file name, the base's old artwork, or a personal detail
   (home folders, e-mail addresses, home-network addresses) in any text or in the NRO's strings.

## Rules the project kept

- No game data, keys or firmware in the repository, a release or a log. The packager checks names and text.
- One heavy job at a time (a build, a code generation or an emulator run). Builds run at `-j2` on a 16 GB machine.
- Every difference a check reports is a real bug until proven otherwise. For a picture bug, find the exact draw on
  the working build first.
- Pixel-identical to the Xbox 360 by default. Anything that changes the picture is a key, off by default.
- Speed is measured on a console, never in the emulator.
