# QFCP1 — read-only native bootstrap capsule

This is a bounded **display-only receipt interface** from an actual saved QFabric Studio QJournal text export; not a guest-executable quantum language and not an authentication scheme.

- File size 24 bytes at image file offsets 4608–4631, loaded into guest physical memory 0x11000 by the fixed read-only BIOS disk READ.
- Bytes 0–7: `QFCP1` plus three zero bytes.
- Bytes 8–9: unsigned 16-bit version = 1 (LE).
- Bytes 10–11: unsigned 16-bit length = 24 (LE).
- Bytes 12–13: 16-bit width = 3; bytes 14–15 event count = 3.
- Bytes 16,17,18: actual recorded classical measurement values for Q0/Q1/Q2; strict range {0,1}.
- Byte 19 reserved zero; bytes 20–21 CRC16-CCITT-FALSE over bytes [0:20], init 0xFFFF, poly 0x1021, no reflection, no final xor; bytes 22–23 zero.
- Native assembly validates every field, CRC16 and bit ranges before display. Corrupt packets are rejected in UI. *CRC16 is for accidental corruption detection only.*
- Host build-time source is pinned by SHA-256 to `DATA/qfabric_basin101_original.studio.txt`; the in-guest monitor does not cryptographically authenticate it.
- This capsule displays **stored evidence** only. Fresh QISA computation requires the future freestanding QFabric port.
