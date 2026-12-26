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
