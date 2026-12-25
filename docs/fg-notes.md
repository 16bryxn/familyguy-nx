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
