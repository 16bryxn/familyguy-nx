# familyguy-nx: running notes

Family Guy: Back to the Multiverse (Xbox 360, Heavy Iron Studios / Activision, 2012, title 415608C5) on the Switch.
Cloned from legobatman3-nx (the user's own port, GPL-3.0; its history kept, b1928f68) on 2026-12-25.
docs/lb3-notes.md and docs/notes.md are LEGO Batman 3's and LEGO Movie's records, kept as worked examples; this file
is Family Guy's. The same rules (docs/CONTINUING.md "Rules the project kept").

## Layout

| Path | What |
|---|---|
| `D:\fgbttm\Family Guy - Back to the Multiverse (USA)` | the user's extracted disc (read only): DEFAULT.XEX, FGUY\ (.ho archives), FMV\ (Bink), Media\ (FMOD), nxeart, $SystemUpdate |
| `D:\fgbttm\familyguy-nx` | this repository |
| `D:\fgbttm\work` | dumps and scratch (game data, never committed): image.bin, shader dumps |

## 2026-12-25: Phase 0

- DEFAULT.XEX: 11,907,072 bytes; XEX2, encrypted, compressed; image 0xC80000 at 0x82000000 (MZ ok,
  legomovie-nx's tools/phase0/xex_unpack.c), entry 0x8214C3B8. Sections: .rdata 0.90 MB, .pdata 24,674 functions,
  .text 9.24 MB, .data 1.46 MB, .tls, and RAD's BINK / BINKCONS / BINKBSS / BINKDATA / RADCODE / RADDATA (Bink linked in).
- XDK 2.0.21119 for every library (XAPILIB, XBOXKRNL, D3DX9, XGRAPHC, XAUDIO2, XAPOBA, XNET, XMP, XONLINE, XMIC,
  XCAM, XMCOREL), and **D3D9LTCG**: Direct3D linked with link-time code generation, as ncaa14-nx's (2.0.21250), not
  the LEGO ports' plain D3D9. The renderer map follows ncaa14-nx's method (ncaa14-nx docs/findings.md finding 4,
  docs/ncaa14-notes.md "Renut's renderer at NCAA's addresses"), its addresses re-derived for 21119.
- Imports (tools/phase0/import_census.py against this SDK): 241 (xam 69, xboxkrnl 172); 210 implemented, 14 stubs
  (the Io* device calls, MicDeviceRequest, RmcDeviceRequest, NtWriteFileGather, ObIsTitleObject, ObReferenceObject,
  RtlUpcaseUnicodeChar, XamShowGamerCardUIForXUID), 13 variables, and the same 4 missing as every port (DbgPrint,
  _snprintf, _vsnprintf, sprintf).
- setjmp / longjmp by shape (tools/phase0/setjmp_shape.py): 0x82A42720 (87 instructions), 0x82A421C0 (95).
- Data: FGUY\ holds 69 .ho archives ("HEB\x1a", version 1, a build date of October 2012, 0x800-byte header);
  FMV\ 36 Bink videos; Media\<language>\ FMOD Designer banks (.fev) and sound banks (.fsb) for EN_US, EN_UK, DE_DE.
- Shaders: 15 containers in the image (7 vertex, 9 pixel headers); tools/renut_shader_dump.py --scan over every .ho
  finds them stored raw: 488 distinct (157 vertex, 331 pixel) with the image's. The player's shader tool can scan the
  archives; PC runs' shader misses will show whether any are stored compressed.

## The renderer map: the plan (from ncaa14-nx, read 2026-12-25)

- ncaa14-nx (21250, D3D9LTCG) mapped by hand: tools/renut_hook_map_ncaa14.txt (82 entries, Katamari sub -> NCAA sub
  with evidence, read with tools/ppc_dis.py and its scratch tools in its out/renut_map/tools), the state map
  tools/renut_state_map_ncaa14.txt (222 render / sampler setters from InitializeApiState's two tables, paired by their
  defaults with tools/renut_state_tables.py), tools/renut_hook_remap_ncaa14.py (bakes the addresses into the
  BANJO_RENUT_HOOK lines of app/src/renut_engine/gpu/d3d/hooks/*.cpp and gpu/guest/*.cpp) and
  tools/renut_device_remap_ncaa14.py (device offsets). The XDK signature tables are leads only (they mismatch across
  XDK builds: docs/xdk-notes.md).
- LTCG pitfalls it met: Present, BeginRingBig / BeginRingManual, CBlocker_Check and InsertCallback inlined (nothing to
  hook); draws cloned over one inlined dirty-state flush; CreateVertexShader / CreatePixelShader told apart only by the
  object offset (+0x368 / +0x28; swapped = black screen, "vertex shader not known"); CreateVertexDeclaration placed by
  hand; BeginCommandBuffer's 7-argument form (a wrapper); extra LTCG arguments (the dirty mask in SetStreamSource r8,
  SetTexture r6: tools/ncaa14_hook_arg_reads.py); the game's own constant layer inside the D3D address range.
- LEGO Batman 3's renderer data still in this tree, to re-derive for Family Guy: tools/renut_hook_map_lb3.txt,
  tools/renut_device_data_lb3.txt, tools/renut_hook_remap_lb3.py; the data addresses in d3d_native_state.cpp (state
  and format tables), hooks/device.cpp (kGlobalQwordVa, kVdGlobalDeviceImportSlot, GuestGetCurrentThreadId),
  hooks/draw.cpp (kFullViewport), hooks/resource.cpp (GameXMemFree, kGameNoLargePagesVa, kFormatTable, kHiZOwnerVa),
  kDeviceCapsVa; the kDeviceOffset* constants (gpu/d3d/d3d.h), kStateTagChunks (d3d_native.h), kDeviceDeclarationOffset
  (render/draw.cpp), kDeltaReadChunks (backend/queued.cpp).
- Checks after the remap (ncaa14-nx): direct_calls.py --redo, post_codegen in full once, hook_bypass_check.py (0),
  built_ptr_scan.py (0), direct_calls.py --check, strong overrides = hooks + query hooks, hook_collisions.py
  --only-starts. Tools for 21119: xdk_sigmatch.py find (with legomovie-nx's out/renut_map/xdk_2.0.21250_ncaa_sigs.json
  as leads), d3d_field_votes.py / device_offset_votes.py, hook_arg_audit.py.

## 2026-12-25: M1 code generation

- Host tools copied from legobatman3-nx's tree (git-ignored there too): sdk/out (rexglue.exe and the SDK build),
  XenosRecomp's dxc-bin, out/deko3d_tools, out/glslang, out/tools, fnv1a64.dll; app/assets/default.xex a copy of the
  disc's DEFAULT.XEX.
- Pass 1: 14 unresolved branches ("target not in any function"), each a .pdata gap: 4 functions after a closing b, 6
  vtable thunks (lwz / lwz +N / mtctr / bctr) at 0x82A20430-0x82A20588, one at the end of a .pdata entry, and three
  gaps holding a function .pdata does not list (0x82A137A0, 0x82A30520, 0x82A30638: the branch targets inside them).
  Pass 2: one unresolved conditional branch (0x8266F60C -> 0x8266F5FC): the function 0x8266F5E8 in a gap of thunks.
  All 15 in app/config/renut_funcs.toml with their evidence; then clean (323 files, 20 s).
- pointer_fixpoint (empty overrides): pass 1 18,794 gaps, 144 candidates, 128 accepted (14 no code, 2 fragments);
  pass 2 at the fixpoint. built_ptr_scan then 2 (compare callbacks built with lis / addi and passed in r5 / r6:
  0x82155058, 0x82813550), added to overrides.toml; then 0 candidates. 37,013 functions registered (24,674 in .pdata).

## 2026-12-25: the renderer map, first leads

- tools/xdk_sigmatch.py find with ncaa14-nx's 21250 table (legomovie-nx's out/renut_map/xdk_2.0.21250_ncaa_sigs.json,
  copied to out/renut_map): 285 of 307 hooks found once each (leads: another XDK), 22 not found; the list in
  out/renut_map/sigmatch_21250_on_fg.txt. Family Guy's Direct3D (21119 LTCG) is nearly NCAA's: the map is checking
  leads (each against FG's own state tables and callers, as ncaa14-nx did) plus the 22 by hand.
- Open: the hook code in this tree is LEGO's (plain D3D9 forms); NCAA's LTCG forms (the BeginCommandBuffer wrapper,
  the extra-argument hooks, the raw constant hooks) are to be taken from ncaa14-nx where FG needs them.

## 2026-12-25: the renderer map (tools/renut_hook_map_fg.txt, tools/renut_hook_remap_fg.py)

- The map is LB3's 340 lines with FG's addresses: 285 signature leads, 13 placed by hand, 42 left unhooked
  (295 hooked, 45 unhooked after the remap; a rerun changes nothing). Every state lead checked against FG's
  InitializeApiState 8213CF78 tables (render 0x82AC3150, sampler 0x82AC3610): 220 of 220 the same record, every
  default equal to NCAA's. The two the signatures missed placed by their table records: SetRenderState_BlendFactor
  82120C68 (render 17), SetSamplerState_MipMapLodBias 82122560 (sampler 7).
- By hand (renut_best_match against ncaa14-nx's generated tree, then read): InitializePresentationParameters 8213D1E8
  (0.94; the device init 8213DB88 calls XenonGpu_Initialize 8213CD68, it, InitializeApiState 8213CF78: NCAA's order),
  KickOff 82137CB8 (0.85; calls KickOffSegment 82137878 and BlockOnFence 82137DB8; 82 D3D callers), KickOffSegment
  82137878 (0.86), LockResource 8212F5D8, LockSurface 8212CFB8, Lock2DSurface 8212D078, Lock3DSurface 8212D108.
- Gamma: the sigmatch's one double hit (82123480, 82123550) split by the converters: SetGammaRamp 82123480 (converter
  82138C48 loops 256), SetPWLGamma 82123550 (82138CE0 loops 128), both the two-argument form (ramp in r4), not LB3's
  Flags form: bound to D3DDevice_SetGammaRamp_hook / D3DDevice_SetPWLGamma_hook.
- **The locks are the base's form**, not NCAA's or LB3's: LockResource(resource, type r4 = 14, level r5, base r6,
  mips r7, address r8, size r9, flags r10, cache flags sp+84), LockSurface(texture, slice r4, level r5, flags r6,
  outputs r7-r10), Lock2DSurface(texture, slice r4, level r5, locked rect r6, rect r7, flags r8): no unused second
  argument. Bound to LockResource_hook, D3D_LockSurface_hook, D3D_Lock2DSurface_hook (not the _unused forms).
- Shader creates checked (NCAA's had them swapped): CreateVertexShader 82126048 memsets and copies to +0x368 and calls
  XGRegisterVertexShader 82125F50; CreatePixelShader 82125C68 copies to +0x28 and calls XGRegisterPixelShader 82125C30.
- Not linked as functions (LTCG put them in the game's code): CreateVertexBuffer / CreateIndexBuffer (no 0x82800000
  data attributes in the D3D range), the buffer locks and unlocks (LockResource's only caller is LockSurface,
  UnlockResource 8212F8F0's only callers are the texture unlock 8212D9A8 and Surface_UnlockRect 8212DD80). The buffer
  unlock handler only drops the lock count, which the inline code does too. No AcquireThreadOwnership /
  ReleaseThreadOwnership: the owner word +11016 is stored by CreateDevice and a Suspend / Resume shaped pair
  (82132DC8 / 82132E60: the device lock +15348, a notify routine called with 2 / 1; one game caller each).
- Left unhooked as NCAA leaves them (the same LTCG family): InsertCallback, BeginRingBig / Manual, CBlocker_Check,
  Present, Surface_GetDesc, ResetAllState, BlockUntilIdle, the boolean and integer constant setters, Begin / EndExport,
  DrawIndexedTessellatedVertices. FG's D3D code never stores the command buffer word +13920 (only reads it): no
  command buffer recording, so Begin / End / RunCommandBuffer stay unhooked as in LB3. BeginIndexedVertices (NCAA's
  raw hook) is not placed: open, if a PC run shows missing immediate-mode draws.
- Data addresses (tools/renut_device_data_fg.txt): render / sampler tables above, format table 0x820D3590 (equal to
  NCAA's), global qword 0x82AC3820, VdGlobalDevice slot 0x820007BC, full viewport 0x820D3614, HiZ owner 0x82BEA968,
  no-large-pages 0x82B9E344, memexport switches 0 (not hooked); GetCurrentThreadId sub_826D4C88, XMemFree
  sub_826D5570. No D3DQuery hooks (no 0xFFFFFEED sentinel in the D3D code; NCAA registers none). The device is
  0x6080 bytes as LB3's and NCAA's (0x6100 allocated and aligned to 128); every device offset spot-checked is the same.

## 2026-12-25: the first PC build and boots (out/pc_runs/boot1-8)

- Shaders: tools/renut_shader_dump.py --scan over the 69 .ho archives gave 487. XenosRecomp crashed (a segfault, no
  message) on three: vs_3733249011f282e2, a valid header over filler (c5 6e c5 2d ff ff ff ff; 12,938,949 inputs: the
  dump's scan now rejects a vertex shader whose input list does not fit its info or names a usage past 13), and two
  real shaders, ps_ad5821c1cb6ae486 and vs_e2eea14f935daf75 (well-formed containers; the translator crashes early,
  with no output, run alone). Those two are in out/renut_shader_quarantine: open (no debugger here, a release
  translator). One more, 0x229959B47B811A2F (a runtime capture), fails DXC: the translator writes `ps = saturate();`
  with no operand: open. The PC build first stopped at the shader cache step; renut.exe links after (89.8 MB).
- boot1: the game starts, plays audio, reads FMV\V100.BIK; 49 shaders the game makes at run time missing (captured
  to app/out/pc/shader_capture; the next build adds them) and 477 draws dropped for them; black frames.
- boot3 (the captures built in): every draw drawn. **The "LOADING ." screen and the legal screen (Activision, Fox,
  Heavy Iron, the middleware credits) are right.** Then no more frames, the audio going on.
- The stall: the census (prototype_kernel_wait_census) showed no guest thread blocked on the game's side, so a spin.
  The PC has no stall watchdog (the Switch's), so `familyguy_wait_census_call_chains` (sdk xboxkrnl_threading.cpp;
  off by default) logs every guest thread's call chain with each census report. The render thread F8000060 sat in
  82636888 (a movie frame's draw: SetRenderTarget 82122DD8, Clear 82134130), in three loops on
  D3DDevice_GetRasterStatus 82130870 (wait for the vertical blank, for its end, for the next one, while
  0x82AC3914 = 1). GetRasterStatus reads the display's V_COUNTER (0x7FC86530) and viewport (0x7FC86584): the SDK
  returned the display height for V_COUNTER always, so "in the blank" for ever. **Fixed in the SDK
  (graphics_system.cpp): V_COUNTER sweeps the frame with the refresh, height + height / 24 lines (720p 750).**
- boot8, past the blank: `KeBugCheckEx 0xF5` from 8213AAA4 (the SDK's KeBugCheck, RtlRaiseException and C++
  exception paths now log an error with the guest lr before their break: the earlier runs that stopped with
  0x80000003 in rex::debug::Break were this). 8213AAA4 is in the D3D draw flush 8213A7A8 (a shader with the export
  bit, +40 & 0x10, and no export begun: device +13904 = 0). Its callers: BeginVertices, DrawVertices,
  DrawIndexedVertices (hooked) and 8212E470, unhooked: **BeginIndexedVertices** (NCAA's 824A2038 line for line:
  +12904 from r9 / 4, the flushes 16384 / 17408 / 8213A7A8, the 8704 / 8576 / 8192 packets). Bound raw (the map's
  line sub_824A2038, as ncaa14-nx keys it); 324 hooked addresses, 0 bypassed.
- boot9-10: past the bugcheck, the same stall: the render thread still in 82636888's raster loops. The V_COUNTER change
  in the SDK's graphics_system.cpp did nothing: with Renut the app installs no graphics system (config.graphics =
  nullptr), so no handler maps 0x7FC80000 and REX_MM_LOAD_U32 there reads one value always. Reverted; instead
  **D3DDevice_GetRasterStatus is bound natively (82130870, D3DDevice_GetRasterStatus_hook in hooks/device.cpp)**: the
  scanline sweeps the frame with the display's refresh (the guest's mode height from +14056 / +14048 / +13952, then a
  blank of height / 24 lines), InVBlank or ScanLine as the guest's. 325 hooked addresses, 0 bypassed.
- **boot11: the intro movie plays to the end of the run (150 s), right**: the pirate ship, the split-screen fight,
  "Press the START button to skip" over it. About 6 game frames a second on the PC throughout (speed is the console's
  to measure). Next: skip the intro (driven input) to the title and the menus.
- boot12-14 (driven input, `--input_script`): START past the intro and the title ("Press START to play"), the save
  ("Saving..."), the main menu, Story Mode, New Game, the loading screen, the first cutscene (skipped with START), then
  **the first level (the college party) plays**: "New objective: Talk to Mort", walking (left stick), the camera
  (right stick), shooting (RT: the ray gun's ammo 18 -> 15 -> 12), the weapon change (Y: the frying pan), the pause
  menu (START) and back. The picture is right in every capture (outlines, shadows, the HUD, the blurred pause
  background). No error in 300 s; no shader missing (0 waiting; no new capture in the level). In the level the PC
  runs at 60.0 game frames a second (601 a 10 s); the 6 fps of boot11 was the movie and menus only. The game folder
  is unchanged (its 351 files' sizes and times as before the first run).
- The one shader that never translated, the runtime vertex shader 229959B47B811A2F (in out/renut_shader_dump from a
  PC run's capture): its declared microcode size (0xCC) runs past its real code into words of 0xC56EC52D / 0xFFFFFFFF
  (a free-fill pattern, by its look: the capture likely read the shader's memory after the game had released it). The
  0xFFFFFFFF slots decode as scalar opcode 63, which the Xenos does not define; the translator had no case for it and
  wrote "ps = saturate();", which DXC refused. XenosRecomp now keeps ps for an undefined scalar opcode (a default
  case; every defined opcode prints as before, so the other 532 shaders are unchanged). The shader still fails, now
  on DXC's validation: it never writes the position and reads registers nothing set, so the copy itself is broken.
  No run has logged a draw waiting for a shader and every picture is right; left out of the cache, as before.

## 2026-12-26: console run 1, the final build, the release's shaders

- Console run 1 (the user; the training NRO of 7f5e05c4, stock clocks, a Sphaira forwarder with four cores: process
  cores 0xF, the command stage on core 3; about 40 minutes: all menus, the first level, the start of the second).
  Levels at 20-29 fps (median about 24), the renderer's thread busy 15-29 ms a frame (about 1,000-1,200 draws a frame),
  the GPU 7-10 ms. The main thread about 80 % busy, mostly in the game's render setup (sub_821ED278 5.2 %,
  sub_822001C8 4.6 %, sub_821B73A0 4.2 %, sub_821E7150 3.2 %). No error in the log; no audio error or dropped data.
  The user: subtitles behind the voices (turned off), and one of Mort's lines silent once.
- pgo_merge: one stream, 594 .gcda files into pgo-inplace. The PGO-use build (LTO, in place): no profile mismatch,
  fixed_ctx_check 0 of 38,094, the NRO 73 MB (the training one 97 MB). Ryujinx (fg_emu7_use, 620 s): no error, the
  main menu, the first level and the pause menu right.
- Run 2 (the user; that NRO, the fps counter only): "ran great with a few frame dips 24fps ish but plays mostly around
  29" at stock clocks; at CPU 1428 MHz / memory 1600 MHz "played flawlessly", a mild stutter only while shaders
  compile.
- The release's shaders. 49 of the 533 the PC build knows are made by the game at run time: the D3DX HLSL compiler
  and the Xbox 360 microcode compiler are linked into DEFAULT.XEX, and the sources are text in its image (Scaleform's:
  cxadd, cxmul, srctex, texgen, mvp; Bink's YUV to RGB: tex0-tex3, consta). Their containers are in no file of the
  disc (a search of every .ho and the image for each container's first and last bytes: 4 of 49 found, as parts of
  other containers). Translations of them would be game data in the package, so (the user's choice) the release
  NRO captures them on the console (Renut's CaptureMissingShader at the shader's create: sdmc:/switch/familyguy-nx/
  shader_capture/, all of them in the first seconds, as on the PC's boot1) and the player's tool runs a second time
  with `--captures`. tools/fg_switch_shaders.py: DEFAULT.XEX's image (xex_unpack: identical to the code generator's),
  the 69 .ho archives raw, the captures; the two quarantined containers left out; vs_229959b47b811a2f left out when a
  capture holds it. On this PC (with the PC run's captures): 546 containers (500 on the disc: 13 more than the build's
  dump, all translated), 545 shaders, 1.0 MB, 99 s.
- The release NRO (renut_release_shaders.py --empty-table, build_switch_release.bat: PGO use, LTO, in place,
  BANJO_RENUT_RELEASE_SHADERS=ON; 72 MB; no profile mismatch; fixed_ctx_check 0 of 38,094). Ryujinx as a new
  player's card (the DKSH cache, pipeline list and cache folder moved aside): the tool's first run (497 shaders, 102 s)
  and a 150 s start (a black screen, as expected): shader_capture/ held 48 containers, each byte for byte the PC
  run's (the 49th, ps_9dc6b1c2a028f421, is on the disc); the second run with --captures on that folder (545, 103 s)
  and a 620 s run: the title, the menus, the save menu, the first level and its pause menu right, no error, no
  shader_capture written again.
