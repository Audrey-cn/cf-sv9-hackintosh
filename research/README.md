# CF-SV9 Research, Recovery & Build Archive

This directory preserves the hardware dumps, BIOS IFR analysis, kext source trees, and post-install recovery toolkit collected while bringing up macOS 15 Sequoia on the Panasonic Let's Note CF-SV9.

## Contents

- `evidence/` — Original Linux/macOS hardware dumps (`lspci`, `lsusb`, `acpi-paths`, `audio-codecs`, `input-devices`, `power-supply`, and raw ACPI tables).
- `bios-ifr/` — Panasonic CF-SV9 `V200L27` BIOS update guide (`BIOS_UpdateProcedure_26-0104_jp.pdf`), extracted `setup_ffs.bin`, and decoded UEFI IFR (`setup_ffs.bin.0.0.en-US.uefi.ifr.txt`) used for DVMT / CFG Lock / S3 research.
- `src/` — Reference kext source snapshots (`IntelSSTDMIC`, `Lilu`, `MacKernelSDK`, `itlwm`) used during custom driver compilation and debugging.
- `WinPE-Recovery-Kit/` — Recovery checklist (`重装与恢复清单.md`), `post-install.sh`, `Config/`, and `Apps/` utilities. (Duplicate legacy un-sanitized `EFI` copies were intentionally excluded; always use the sanitized `v1.7.0+` `/EFI` at the repository root.)
