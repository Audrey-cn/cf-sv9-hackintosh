> [!IMPORTANT]
> **This repository has been merged into [Audrey-cn/beyond-intel-mac](https://github.com/Audrey-cn/beyond-intel-mac)** (see [`machines/cf-sv9-icl`](https://github.com/Audrey-cn/beyond-intel-mac/tree/main/machines/cf-sv9-icl)).
> This repository is now archived (read-only). Please follow the unified repository for future updates and issues.

<div align="center">

# 🍎 Panasonic Let's Note CF-SV9 Hackintosh

**macOS 14.7.7 Sonoma & 15.6 Sequoia Verified · OpenCore 1.0.8 · SIP Enabled · True Hardware S3 Sleep · Built-in Intel SST DMIC Mic**

*Daily-driver Hackintosh EFI & full engineering notes for Panasonic Let's Note CF-SV9 (10th Gen Comet Lake-U), verified on both macOS 14.7.7 Sonoma and macOS 15.6 Sequoia: SIP enabled, **true hardware S3 deep sleep (breathing LED, 0 RPM fan, 2.47s lid-open wake)**, native Wi-Fi, tuned circular RMI4 touchpad, USB-C/HDMI display, and working built-in Intel SST DMIC array microphone.*

[![macOS](https://img.shields.io/badge/macOS-14.7.7%20%7C%2015.6%20Verified-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.8-2E7D32)](https://github.com/acidanthera/OpenCorePkg)
[![SIP](https://img.shields.io/badge/SIP-Enabled-0288D1)](#)
[![S3 Sleep](https://img.shields.io/badge/Hardware%20S3%20Sleep-Unlocked%20(2.47s%20Wake)-2E7D32)](#quick-start)
[![Intel SST DMIC](https://img.shields.io/badge/Built--in%20DMIC-Working%20(cAVS%201.8)-7B1FA2)](https://github.com/qqaoshi888/IntelSSTDMIC)
[![Licenses](https://img.shields.io/badge/Licenses-MITNC_%7C_MIT_%7C_upstream-blue.svg)](LICENSES.md)

[**简体中文**](README.md) · [**English**](README_EN.md) · [**Engineering Notes (ZH)**](docs/engineering-notes.md) · [**Sister Repo: CF-SV1 (11th Gen Tiger Lake)**](https://github.com/Audrey-cn/sv1-hackintosh)

</div>

---

> [!IMPORTANT]
> All SMBIOS identifiers (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`) in `EFI/OC/config.plist` are sanitized placeholders.  
> Before booting, generate your own `MacBookPro16,3` SMBIOS using [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and fill in `PlatformInfo -> Generic`.

---

## 💻 Hardware Specifications (Verified Unit)

| Component | Model / Spec | Hardware ID / Notes |
| :--- | :--- | :--- |
| **Model / BIOS** | Panasonic Let's Note `CF-SV9` (`CFSV9-2`) | BIOS `V2.00L16` |
| **CPU** | Intel Core i5-10310U | 10th Gen Comet Lake-U (4C/8T) |
| **iGPU / Display** | Intel UHD Graphics · 12.1" 1920×1200 (16:10) eDP | `8086:9b41` |
| **RAM / Storage** | 16 GB Onboard · 512 GB M.2 SATA SSD | — |
| **Audio / Built-in Mic** | Realtek ALC295 + Intel cAVS 1.8 SST DMIC | `0x10f78369` / `8086:02c8` |
| **Wi-Fi / Bluetooth** | Intel Wi-Fi 6 AX201 (CNVio2) | `8086:02f0` |
| **Ethernet** | Intel Ethernet Connection I219-LM | `8086:0d4e` |
| **Circular Touchpad** | Synaptics TM3562-003 (RMI4-over-I2C-HID) | `06CB:CDEA` (`UsagePage 0xFF00`) |
| **USB-C / TB3** | Intel JHL7540 Titan Ridge | `8086:15e7 / 15e8 / 15e9` |
| **SD Card Reader** | O2 Micro OZ777 | `1217:8520` |

---

## ✅ Hardware Support Matrix (Evidence-First)

| Feature | Status | Solution | Notes |
| :--- | :---: | :--- | :--- |
| **iGPU Acceleration & Backlight** | ✅ Working | `WhateverGreen 1.7.1` + `SSDT-PNLF` (`_UID=0x13`) | `0900A53E` + `enable-backlight-registers-fix` |
| **USB-C DP Alt Mode Display** | ✅ Working | `igfxonln=1 igfxagdc=0` | Disables AGDC Thunderbolt handshake blocking |
| **Internal Speakers** | ✅ Working | `AppleALC 1.9.8` (`alcid=28`) | Clean audio output |
| **Built-in DMIC Array Mic** | ✅ Working | Custom-built `IntelSSTDMIC` (`main @ 552b9a8`) | **`DspAlive=Yes`, `OK FW_READY`, survives S3 sleep/wake, synced input slider** |
| **Circular Touchpad** | ✅ Working | `VoodooI2C 2.9.1` + `VoodooRMI 1.4.3` (`RMII2C`) | Tuned rim palm rejection — smooth 1-finger & 2-finger scroll |
| **Native Wi-Fi & Bluetooth** | ✅ Loaded versions checked | `AirportItlwm 2.4.0` + `IntelBluetoothFirmware` | Main targets Sequoia 15.6. Use v1.7.0 for Sonoma. |
| **Gigabit Ethernet** | ✅ Working | `IntelMausi 1.0.8` | Plug and play |
| **Battery & Hardware S3 Sleep** | ✅ Working | `BIOS Setup(1):0x14=0x00` + `SSDT-S3` + `SSDT-GPRW` + `ECEnabler` | **True hardware S3 unlocked!** Breathing LED, 0 RPM fan; **14h battery lid-closed test drained only 4.1% (`~0.29%/h`, ~0.2 W, 29.3°C on wake)** across 25 sleep/wake cycles, instant `LID0` wake (`2.47s`) |
| **F-Row Media/Brightness Keys** | ✅ Working | [`Extras/karabiner.json`](Extras/karabiner.json) | `F1/F2` Brightness · `F3` Mission Control · `F4/F5/F6` Volume |
| **Webcam, USB-A & USB-C** | ✅ Working | `USBToolBox` + `UTBDefault` | Data, PD charging, and webcam all working |
| **SD Card Reader** | 🟡 Driver Bound | `compatible=pci14e4,16bc` → native `AppleSDXC 3.5.2` | `AppleSDXCSlot@1` active in `ioreg`; physical SD card R/W untested |
| **HDMI Output** | ✅ Working | Keep `0900A53E` native `con2 = DP (00040000)` | Onboard MegaChips `MCDP2900` DP 1.4→HDMI 2.0 bridge: hotplug after 3s S3 lid sleep works cleanly at all resolutions (BIOS 64 MB DVMT `SaSetup:0xF5=0x02` eliminates `Pipe Underrun`) |
| **AirDrop** | 🟡 Works (Same Apple ID / LAN) | `IntelBluetoothFirmware` BLE discovery + macOS 15 LAN/iCloud transfer | No native `awdl0` (no offline P2P to strangers), but **verified working on macOS 15.6 between own Mac / iPad mini** (instant photo & file transfer via BLE + LAN/iCloud). Use [**LocalSend**](https://localsend.org/) for offline transfers |
| **TB3 Pure PCIe Tunneling** | ❌ Out of Scope | JHL7540 eGPU / TB3 PCIe hotplug | USB-C display, USB data, and PD charging all work natively |
| **VGA Port** | ❌ Untested | Onboard `DP-to-VGA` bridge | macOS dropped native VGA; use a USB-C-to-VGA adapter |

---

## 🚀 Quick Start

1. For **Sequoia 15.6**, use [EFI on main](EFI/) with AirportItlwm 2.4.0. For **Sonoma 14.7.7**, use the [v1.7.0 release](https://github.com/Audrey-cn/cf-sv9-hackintosh/releases/tag/v1.7.0) with AirportItlwm 2.3.0. Generate your own `MacBookPro16,3` identifiers and update `PlatformInfo → Generic`.
2. Back up the working EFI first. Merge only `EFI/BOOT` and `EFI/OC`, preserving other operating systems and vendor directories. The custom Windows 11 entry is disabled and its partition GUID is zeroed. Rebuild the path for your disk before enabling it.

   **Hardware check, 2026-12-16.** The CF-SV9 was running macOS 15.6 and OpenCore 1.0.8. We checked boot arguments and backlight smoothing. Build UUIDs matched the running system for all 24 enabled kernel extensions with executables. This snapshot preserves the loaded AirportItlwm 2.4.0 build. Its binary hash differs from the [upstream Sequoia alpha 7204c69 RELEASE build](https://github.com/laobamac/itlwm/releases/tag/v2.4.0-alpha). HibernationFixup is bundled and disabled. The public config adds `HibernateSkipsPicker=false` and OpenCanopy's `HideVerbose=false` from the OpenCore 1.0.8 sample. It passed the matching `ocvalidate` check. We did not reboot with the sanitized configuration.

3. **Unlock True Hardware S3 Sleep** (one-time BIOS variable + `pmset`):
   - In UEFI Shell with `setup_var.efi`, disable S0ix (`Low Power S0 Idle Capability` in `Setup` varstore ID `0x1`, Size `0xC8E`):
     ```text
     setup_var.efi 0x14 0x00 -n Setup -i 1
     ```
   - In macOS Terminal, apply pure S3 sleep settings (`SSDT-S3.aml` + `SSDT-GPRW.aml` are already pre-configured in this EFI):
     ```bash
     sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 ttyskeepawake 0 proximitywake 0 tcpkeepalive 0 lidwake 1
     ```
   - *(Optional daily-driver polish)* Run `sudo pmset -b lowpowermode 1` for whisper-quiet battery life (AC stays full speed), and use [**BetterDisplay v4.3.7**](https://github.com/waydabber/BetterDisplay/releases/tag/v4.3.7) (last release supporting macOS 15 Sequoia; `v5.x` requires macOS 26+) to enable crisp Retina HiDPI scaling on the 12.1" 1920×1200 panel.
4. **Enable F-Row Shortcuts** (optional):
   - Install [Karabiner-Elements](https://karabiner-elements.pqrs.org/) (`15.3.0` tested).
   - Copy [`Extras/karabiner.json`](Extras/karabiner.json) to `~/.config/karabiner/karabiner.json`.
   - Enable `Fumihiko Takayama` (`Karabiner-Elements Privileged Daemons`) in **System Settings → General → Login Items** and grant **Input Monitoring** to `karabiner_grabber`.

---

## 🔍 Key Engineering Highlights

Full step-by-step diagnostics, dead ends, and root-cause analyses are documented in [`docs/engineering-notes.md`](docs/engineering-notes.md):
- **Unlocking True Hardware S3 Sleep on an S0ix-Default Panasonic BIOS**: Disabling `Low Power S0 Idle Capability` (`Setup(1):0x14 = 0x00` via AMI Aptio V IFR), injecting `SSDT-S3.aml` to clear `kPMPCIUnsupported`, and adding `SSDT-GPRW.aml` + exact `GPRW → XPRW` (`4750525702 → 5850525702`) rename to block `XDCI/XHC` 0.8 ms instant wake unlocked true hardware S3 (breathing LED, 0 RPM fan, `Wake from Normal Sleep : due to LID0`, `WakeTime: 2.473s`).
- **Why `IntelSSTDMIC v1.0.4` stayed silent**: `AppleALC layout-id=28` exposes `AppleHDAEngineInput` with `IOAudioEngineDescription = "DevShortNameIn"` + `"InternalMic"`, while the `v1.0.4` release binary only matched `"DevShortNameIMic"`. Building from upstream `main` (`552b9a8`) unlocked `DevShortNameIn` matching, input gain slider sync, soft-knee limiting, and post-sleep DSP re-arming.
- **Why `VoodooI2CHID` failed on the circular touchpad**: Synaptics `TM3562-003` (`06CB:CDEA`) uses RMI4-over-I2C-HID (`UsagePage 0xFF00`), requiring `VoodooRMI` (`RMII2C.kext`) + balanced circular-rim palm rejection (`PalmRejectionWidth=12, PalmRejectionHeight=35, MinYDiffThumbDetection=300`).
- **Critical Panic Avoidances**: Never add `enable-dpcd-max-link-rate-fix` (boot kernel panic on the 1920×1200 eDP panel) or `-vi2c-force-polling` (unnecessary and breaks boot; native GPIO interrupts via `SSDT-GPI0` work cleanly).

---

## Licensing and maintainer position

[MITNC-1.0](LICENSE-MITNC) covers only our separable original work in the [listed guides, engineering notes and post-install scripts](LICENSES.md). EFI, drivers, firmware, configuration files and upstream code keep their licenses. Earlier [MIT](LICENSE) grants remain unchanged.

I support open research and oppose [Anthropic’s December 18, 2026 plan](https://www.anthropic.com/news/expanding-safeguards-ai-research) to restrict LLM pretraining research starting with its next public Opus model while exempting its internal research models.

MITNC excludes Anthropic and other parties defined in [Section 2](LICENSE-MITNC#L23-L79) and does not meet the [OSI Open Source Definition](https://opensource.org/osd). Independent users may choose tools such as Claude Code for their own non-Anthropic purposes, subject to Section 2’s restrictions on sharing covered work.

---

## 🙏 Credits

- [Acidanthera](https://github.com/acidanthera) (`OpenCorePkg`, `Lilu`, `VirtualSMC`, `WhateverGreen`, `AppleALC`, `IntelMausi`, `VoodooPS2`, `VoodooInput`)
- [qqaoshi888/IntelSSTDMIC](https://github.com/qqaoshi888/IntelSSTDMIC)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & [VoodooRMI](https://github.com/VoodooSMBus/VoodooRMI)
- [OpenIntelWireless](https://github.com/OpenIntelWireless) (`AirportItlwm`, `IntelBluetoothFirmware`)
- [1Revenger1/ECEnabler](https://github.com/1Revenger1/ECEnabler) & [USBToolBox](https://github.com/USBToolBox)
- [pqrs-org/Karabiner-Elements](https://github.com/pqrs-org/Karabiner-Elements)
