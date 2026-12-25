> [!IMPORTANT]
> **本仓库已合并迁移至统一工程仓：[Audrey-cn/beyond-intel-mac](https://github.com/Audrey-cn/beyond-intel-mac)**（目录：[`machines/cf-sv9-icl`](https://github.com/Audrey-cn/beyond-intel-mac/tree/main/machines/cf-sv9-icl)）。
> 新仓整合了 Intel 10–14 代跨代黑苹果方法论、避坑图谱、超越末代 Intel Mac 自研工具链与 CF-SV9 / CF-SV1 / Z690 三台实机档案。本仓库现已只读归档，后续更新请移步新仓。

<div align="center">

# 🍎 Panasonic Let's Note CF-SV9 Hackintosh

**macOS 14.7.7 Sonoma & 15.6 Sequoia Verified · OpenCore 1.0.8 · SIP Enabled · True Hardware S3 Sleep · Built-in Intel SST DMIC Mic**

*松下 Let's Note CF-SV9 黑苹果日用完全体（macOS 14.7.7 & 15.6 双版本实测全通）：开启 SIP · **真·硬件 S3 深度睡眠（合盖呼吸灯停风扇 + 2.5s 开盖秒醒）** · 原生系统 Wi-Fi · 圆形触摸板防误触调优 · Type-C/HDMI 外接屏 · 内置阵列麦克风（Intel SST DMIC）*

[![macOS](https://img.shields.io/badge/macOS-14.7.7%20%7C%2015.6%20Verified-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.8-2E7D32)](https://github.com/acidanthera/OpenCorePkg)
[![SIP](https://img.shields.io/badge/SIP-Enabled-0288D1)](#)
[![S3 Sleep](https://img.shields.io/badge/Hardware%20S3%20Sleep-Unlocked%20(2.47s%20Wake)-2E7D32)](#2-解锁真硬件-s3-深度睡眠合盖呼吸灯--风扇停转)
[![Intel SST DMIC](https://img.shields.io/badge/Built--in%20DMIC-Working%20(cAVS%201.8)-7B1FA2)](https://github.com/qqaoshi888/IntelSSTDMIC)
[![Licenses](https://img.shields.io/badge/Licenses-MITNC_%7C_MIT_%7C_upstream-blue.svg)](LICENSES.md)

[**简体中文**](README.md) · [**English**](README_EN.md) · [**完整排错与工程推论笔记**](docs/engineering-notes.md) · [**姐妹仓：CF-SV1 (11代 Tiger Lake)**](https://github.com/Audrey-cn/sv1-hackintosh)

</div>

---

> [!IMPORTANT]
> 本仓库 `EFI/OC/config.plist` 中的 `SystemSerialNumber`、`MLB`、`SystemUUID` 和 `ROM` 均为占位值。
> 装机前请务必使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成属于你自己的 `MacBookPro16,3` 三码并填入 `PlatformInfo -> Generic`。

---

## 💻 硬件配置（实测基准机）

| 模块 | 规格 | 硬件 ID / 备注 |
| :--- | :--- | :--- |
| **机型 / BIOS** | Panasonic Let's Note `CF-SV9` (`CFSV9-2`) | BIOS `V2.00L16` |
| **处理器** | Intel Core i5-10310U | 10 代 Comet Lake-U（4 核 8 线程） |
| **核显 / 屏幕** | Intel UHD Graphics · 12.1" 1920×1200 (16:10) eDP | `8086:9b41` |
| **内存 / 存储** | 16 GB 板载内存 · 512 GB M.2 SATA SSD | — |
| **声卡 / 内置麦** | Realtek ALC295 + Intel cAVS 1.8 SST DMIC | `0x10f78369` / `8086:02c8` |
| **无线 / 蓝牙** | Intel Wi-Fi 6 AX201 (CNVio2) | `8086:02f0` |
| **有线网卡** | Intel Ethernet Connection I219-LM | `8086:0d4e` |
| **圆形触摸板** | Synaptics TM3562-003 (I2C-HID / RMI4) | `06CB:CDEA`（`UsagePage 0xFF00`） |
| **Type-C / 雷电 3** | Intel JHL7540 Titan Ridge | `8086:15e7 / 15e8 / 15e9` |
| **SD 读卡器** | O2 Micro OZ777 | `1217:8520` |

---

## ✅ 硬件支持状态（证据优先 · 实测分级）

| 功能项 | 状态 | 驱动 / 关键方案 | 备注 |
| :--- | :---: | :--- | :--- |
| **核显硬解 & 内屏亮度** | ✅ 实测完美 | `WhateverGreen 1.7.1` + `SSDT-PNLF` (`_UID=0x13`) | `0900A53E` + `enable-backlight-registers-fix` |
| **Type-C 一线通外接屏** | ✅ 实测完美 | `igfxonln=1 igfxagdc=0` | 解除 AGDC 雷电握手拦截，即插即亮 |
| **扬声器输出** | ✅ 实测完美 | `AppleALC 1.9.8` (`alcid=28`) | 内置扬声器正常 |
| **内置阵列麦克风 (DMIC)** | ✅ 实测完美 | 自编译 `IntelSSTDMIC` (`main @ 552b9a8`) | **`DspAlive=Yes`, `OK FW_READY`，合盖唤醒后仍正常，输入滑块同步** |
| **圆形触摸板** | ✅ 实测完美 | `VoodooI2C 2.9.1` + `VoodooRMI 1.4.3` (`RMII2C`) | 单指防抖 + 双指流畅滚动（已调优圆盘边缘防误触） |
| **原生 Wi-Fi & 蓝牙** | ✅ 已核对加载版本 | `AirportItlwm 2.4.0` + `IntelBluetoothFirmware` | 主分支对应 Sequoia 15.6，Sonoma 版本见 v1.7.0 |
| **有线千兆网口** | ✅ 实测完美 | `IntelMausi 1.0.8` | 即插即用 |
| **电池管理 & 真 S3 睡眠** | ✅ 实测完美 | `BIOS Setup(1):0x14=0x00` + `SSDT-S3` + `SSDT-GPRW` + `ECEnabler` | **已破除松下 S0ix 封印！** 合盖呼吸灯 + 风扇 0 转；**14 小时纯电池合盖实测仅掉电 4.1%（`~0.29%/h`，约 0.2 W，醒时 29.3°C）**，累计 25 次睡/醒 0 崩溃，开盖 `LID0` 自动唤醒（`2.47s`） |
| **F 排亮度/调度/音量键** | ✅ 实测完美 | [`Extras/karabiner.json`](Extras/karabiner.json) | `F1/F2` 亮度 · `F3` 调度中心 · `F4/F5/F6` 音量 |
| **摄像头 & USB-A / Type-C** | ✅ 实测完美 | `USBToolBox` + `UTBDefault` | 供电、数据、摄像头均正常 |
| **SD 卡读卡器** | 🟡 驱动已挂 | `compatible=pci14e4,16bc` → 原生 `AppleSDXC 3.5.2` | `ioreg` 已注册 `AppleSDXCSlot@1`，待实插 SD 卡复核 |
| **HDMI 视频输出** | ✅ 实测通过 | `0900A53E` 默认 `con2 = DP (00040000)` | 板载 MegaChips `MCDP2900` 芯片：冷启动插线需合盖休眠 3 秒唤醒后热插即清晰（支持解锁 BIOS 64 MB DVMT 消除 `Pipe Underrun`，详见工程笔记） |
| **AirDrop / 隔空投送** | 🟡 实测可用（同网/同账号） | `IntelBluetoothFirmware` BLE 发现 + macOS 15 局域网/iCloud 通道 | 虽无原生 `awdl0`（不支持离线无网传给陌生人），但 **macOS 15.6 实测可直接扫描到同 Apple ID 下的 Mac / iPad mini 并秒传照片与文件**；离线互传可配 [**LocalSend**](https://localsend.org/) |
| **雷电 3 纯 PCIe 隧道** | ❌ 未折腾 | JHL7540 eGPU / 雷电阵列热插拔 | Type-C 视频 / USB / PD 充电均已满血，纯 PCIe 隧道未做 |
| **VGA 老模拟口** | ❌ 未实测 | 板载 `DP-to-VGA` 转换芯片 | macOS 已淘汰原生 VGA，推荐 Type-C 转 VGA 线 |

---

## 🚀 快速使用指南

### 1. 准备 EFI 与生成三码
1. **Sequoia 15.6** 使用 [主分支 EFI](EFI/)，已包含 AirportItlwm 2.4.0。**Sonoma 14.7.7** 使用 [v1.7.0 发布包](https://github.com/Audrey-cn/cf-sv9-hackintosh/releases/tag/v1.7.0)，该版本包含 AirportItlwm 2.3.0。
2. 用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成 `MacBookPro16,3` 的三码，填入 `EFI/OC/config.plist` → `PlatformInfo -> Generic`（`MLB`、`ROM`、`SystemSerialNumber`、`SystemUUID`）。
3. 先备份当前可启动的 EFI。只合并 `EFI/BOOT` 和 `EFI/OC`，保留 ESP 上的其他系统与厂商目录。自定义 Windows 11 启动项默认关闭，路径中的分区 GUID 已置零。如需使用，请先按本机磁盘重建路径。

**2026-12-16 实机核对**　运行环境为 macOS 15.6、OpenCore 1.0.8，已核对启动参数和背光平滑属性。24 个已启用且含可执行文件的内核扩展，其构建 UUID 均与实机加载记录一致。这里保留实机使用的 AirportItlwm 2.4.0，它与[上游 Sequoia alpha 7204c69](https://github.com/laobamac/itlwm/releases/tag/v2.4.0-alpha) 的 RELEASE 二进制哈希不同。HibernationFixup 随包保留，实机配置中未启用。公开配置按 OpenCore 1.0.8 样例补齐 `HibernateSkipsPicker=false` 和 OpenCanopy 的 `HideVerbose=false`，通过同版本 `ocvalidate`。本次未用脱敏配置重启测试。

### 2. 解锁真·硬件 S3 深度睡眠（合盖呼吸灯 + 风扇停转）
松下 CF-SV9 出厂 BIOS 默认开启 S0ix（Modern Standby）并隐藏了 DSDT 中的 `_S3` 对象，导致 macOS 报 `kPMPCIUnsupported` 无法真正停风扇。本仓库 EFI 已内置 **`SSDT-S3.aml` + `SSDT-GPRW.aml`（含 `GPRW → XPRW` 重命名屏蔽 `XDCI/XHC` 秒醒）**，你只需配合一次 BIOS 变量修改 + 一次 `pmset` 加固即可彻底解锁真 S3：

1. **在 UEFI Shell 中用 `setup_var.efi` 关闭 S0ix（只需执行一次）**：
   ```text
   setup_var.efi 0x14 0x00 -n Setup -i 1
   ```
   > `Setup` 变量（ID `0x1`，GUID `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`，Size `0xC8E`）偏移 `0x14` 为 `Low Power S0 Idle Capability`（默认 `0x01` → 改为 `0x00`）。
2. **在 macOS 终端执行纯 S3 电源加固（只需执行一次）**：
   ```bash
   sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 ttyskeepawake 0 proximitywake 0 tcpkeepalive 0 lidwake 1
   ```
3. **验证效果**：合盖约 30 秒（macOS 标准 `Clamshell Sleep` 收尾期）后，电源灯变为**缓慢呼吸灯**、风扇彻底停转；掀开屏幕自动由 `LID0` 触发 `Normal Sleep` 唤醒（实测 **14 小时纯电池合盖仅掉电 4.1%，约 `0.29%/h`**）。
4. **进阶日用体验推荐（准 MacBook Air 调优）**：
   - **电池静音续航**：`sudo pmset -b lowpowermode 1`（仅电池模式开启低电量静音，插电保持满血）；
   - **内屏 HiDPI 锐利字体**：安装 [**BetterDisplay v4.3.7**](https://github.com/waydabber/BetterDisplay/releases/tag/v4.3.7)（注意官方 `v5.x` 要求 macOS 26+，macOS 15 请选 `v4.3.7`）开启 HiDPI 缩放。

### 3. 配置松下 F 排快捷键（亮度 / 调度中心 / 音量）
1. 安装 [Karabiner-Elements](https://karabiner-elements.pqrs.org/)（实测 `15.3.0`）。
2. 复制本仓库的 [`Extras/karabiner.json`](Extras/karabiner.json) 到 `~/.config/karabiner/karabiner.json`。
3. 打开 **系统设置 → 通用 → 登录项与扩展**，在「允许在后台」开启 `Fumihiko Takayama`（`Karabiner-Elements Privileged Daemons`），在「驱动程序扩展」点 `i` 开启 `Karabiner-DriverKit-VirtualHIDDevice`，并在 **隐私与安全性 → 输入监控** 勾选 `karabiner_grabber`。
4. 无需重启即可使用整排苹果标准 F 键布局（并自动将日版 JIS 键盘空格两侧的 `無変換`/`変換` 键映射为苹果原生 `Fn`，菜单栏图标已默认隐藏）。

---

## 📂 仓库结构

```text
cf-sv9-hackintosh/
├── EFI/
│   ├── BOOT/BOOTx64.efi
│   └── OC/
│       ├── ACPI/                  # 8 个定制 SSDT（PLUG / EC-USBX / PNLF / XOSI / PMC / GPI0 / S3 / GPRW）
│       ├── Drivers/               # OpenRuntime / OpenHfsPlus / OpenCanopy / ResetNvramEntry
│       ├── Kexts/                 # 完整精简驱动集（含自编译 IntelSSTDMIC main@552b9a8）
│       ├── Resources/             # OpenCanopy GoldenGate 主题（含定制 Apple.icns 访达图标）
│       └── config.plist           # OpenCore 1.0.8 配置（三码已脱敏 · ScanPolicy=0x290303 隐藏多余 FAT 项）
├── Extras/
│   └── karabiner.json             # F1~F6 苹果原生亮度/调度中心/音量键映射
├── docs/
│   └── engineering-notes.md       # 完整排错、踩坑与攻关推论过程（强烈推荐开发者阅读）
├── README.md
├── README_EN.md
├── LICENSES.md
├── LICENSE-MITNC
└── LICENSE
```

---

## 🧠 核心技术亮点（详见 [工程推论笔记](docs/engineering-notes.md)）

- **突破松下 S0ix 固件封锁，解锁真·硬件 S3 深度睡眠**：反编译 CF-SV9 AMI Aptio V BIOS IFR 定位 `Setup(1):0x14`（`Low Power S0 Idle Capability`）置 `0x00`，注入 `SSDT-S3.aml` 补齐缺失的 `_S3` 睡眠态以消除 `kPMPCIUnsupported`，再通过反编译 DSDT 定位全表唯一 `GPRW` 字节码（`4750525702`）配对 `SSDT-GPRW.aml` 拦截 `XDCI/XHC` 0.8 ms 瞬时误唤醒，最终实现合盖硬件呼吸灯 + 风扇 0 转停机 + 开盖 `LID0` 2.47 秒秒醒。
- **内置阵列麦（Intel SST DMIC）死磕闭环**：定位到 `IntelSSTDMIC v1.0.4` 发布版仅匹配 `"DevShortNameIMic"` 而跳过松下 `AppleALC layout-id=28` 上报的 `"DevShortNameIn"` + `"InternalMic"`；拉取上游 `main (552b9a8)` 自编译后，Comet Lake `cAVS 1.8` DSP 一次点亮，且合盖睡眠唤醒后依然稳定收音。
- **圆形触摸板防抖调优**：确认松下 `Synaptics TM3562-003` 走的是 **RMI4-over-I2C-HID (`0xFF00`)** 而非标准 PTP (`0x0D`)，切到 `VoodooRMI` 并针对圆盘边框电容特性平衡防误触参数（`PalmRejectionWidth=12, PalmRejectionHeight=35, MinYDiffThumbDetection=300`），彻底消除单指光标抖动与双指失灵。
- **避坑记录公开**：完整记录了会导致 1920×1200 eDP 面板必现内核崩溃的 `enable-dpcd-max-link-rate-fix`、导致启动异常的 `-vi2c-force-polling`，以及让 Type-C 外接屏瞬间起死回生的 `igfxagdc=0`。

---

## 许可与维护者立场

[MITNC-1.0](LICENSE-MITNC) 只覆盖[清单](LICENSES.md)中可独立分离的自有原创指南、工程笔记和安装后辅助脚本。EFI、驱动、固件、配置及上游代码沿用各自许可，原有 [MIT](LICENSE) 授权不变。

我支持开放研究，反对 [Anthropic 于 2026 年 12 月 18 日公布的计划](https://www.anthropic.com/news/expanding-safeguards-ai-research)。该计划从下一代公开版 Opus 起限制用户借助它开展大语言模型预训练研究，内部研究模型却不受同样限制。

MITNC 不向 Anthropic 等被排除方授权，不符合 [OSI 开源定义](https://opensource.org/osd)。独立用户为自己做与 Anthropic 无关的工作时可自选工具，包括 Claude Code，仍须遵守[第 2 条](LICENSE-MITNC#L23-L79)关于向被排除方提供作品的限制。

---

## 🙏 致谢上游项目

- [Acidanthera](https://github.com/acidanthera) — `OpenCorePkg`、`Lilu`、`VirtualSMC`、`WhateverGreen`、`AppleALC`、`IntelMausi`、`VoodooPS2`、`VoodooInput`
- [qqaoshi888/IntelSSTDMIC](https://github.com/qqaoshi888/IntelSSTDMIC) — 让 Intel cAVS SST 内置阵列麦克风在 macOS 成为现实的核心驱动
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & [VoodooRMI](https://github.com/VoodooSMBus/VoodooRMI) — 松下圆形 RMI4 触摸板的底层支持
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — `AirportItlwm` & `IntelBluetoothFirmware`
- [1Revenger1/ECEnabler](https://github.com/1Revenger1/ECEnabler) & [USBToolBox](https://github.com/USBToolBox)
- [pqrs-org/Karabiner-Elements](https://github.com/pqrs-org/Karabiner-Elements)

---

<div align="center">
  <sub>欢迎 Fork、提 Issue 交流或提交 PR（尤其欢迎补充 HDMI / SD 卡槽实测反馈与 macOS 15 Sequoia 适配报告）✨</sub>
</div>
