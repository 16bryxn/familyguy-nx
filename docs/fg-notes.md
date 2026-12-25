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
  the LEGO ports' plain D3D9. The renderer map follows ncaa14-nx's method (docs/xdk-notes.md section 4), its
  addresses re-derived for 21119.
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
