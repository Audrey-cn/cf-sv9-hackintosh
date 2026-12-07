# CF-SV9 黑苹果工程排错与攻关推论笔记

> 本文档完整记录松下 Let's Note **CF-SV9（i5-10310U / Comet Lake-U）** 在 **macOS 14.7.7 Sonoma** 上从点亮到“全功能日用完全体”的每一次故障现象、排查假设、踩坑避雷与最终根因验证，供其他松下黑苹果玩家与开发者参考。

---

## 1. 核显、内屏背光与 Type-C 一线通外接屏

### 1.1 致命避坑：`enable-dpcd-max-link-rate-fix`
- **现象**：在早期迭代（`v1.2` / `v1.4`）中尝试加入 `enable-dpcd-max-link-rate-fix`，在 CF-SV9 的 `1920×1200 (16:10)` eDP 内屏上会**100% 触发启动内核崩溃（Kernel Panic）**，无法进入桌面。
- **结论**：**严禁**在本机 `DeviceProperties -> PciRoot(0x0)/Pci(0x2,0x0)` 中添加 `enable-dpcd-max-link-rate-fix`。内屏亮度仅需 `SSDT-PNLF`（`_UID = 0x13`）+ `enable-backlight-registers-fix = 01000000` 即可原生平滑调节。

### 1.2 攻克 Type-C DP Alt Mode 外接便携屏
- **现象**：核显使用 `AAPL,ig-platform-id = 0900A53E` + `device-id = A53E0000` 后内屏正常，但插入 Type-C 一线通便携屏**仅能供电，完全无画面信号**。
- **推论**：CF-SV9 的 Type-C 口经由 Intel JHL7540 Titan Ridge 雷电控制器输出 DP 信号；macOS 的 Apple AGDC（Apple Graphics Device Control）会对非白果雷电/DP 链路执行握手校验，导致输出被静默拦截。
- **最终解**：在 `boot-args` 中加入 **`igfxonln=1 igfxagdc=0`**（配合 `0900A53E` 原生 CFL DP busid），重启后 Type-C 一线通便携屏瞬间点亮，支持热插拔与扩展/镜像显示。

### 1.3 HDMI 底层芯片透视（MegaChips `MCDP2900`）与 BIOS 64 MB DVMT 解锁
- **硬件拓扑实锤（Linux `i915_display_info` + PCI `00:02.0 @ 0x50`）**：
  1. 松下 CF-SV9 的 HDMI 2.0 口背后是挂在 `DDI C / DP-2`（`con2`）上的 **MegaChips `MCDP2900`（DP 1.4 → HDMI 2.0 主动协议转换芯片）**，核显必须发送原生 **`00040000`（DP）** 信号（强行改为 `00080000` 会黑屏/花屏）。
  2. 松下原厂 BIOS（`V2.00L16`）默认将 **DVMT Pre-Allocated 锁死在 32 MB**（PCI `00:02.0 @ 0x50` `GMS = 0x01`），未解锁前必须在 `config.plist` 中保留 `framebuffer-stolenmem = 19 MB / fbmem = 9 MB` 才能启动（本仓库公开 EFI 默认保留该安全补丁，确保新手开箱必亮）。
- **BIOS 64 MB DVMT 精确解锁偏移（实测通过，不刷写 BIOS 芯片）**：
  - 从松下官方 `BIOS_SV9_V200L27.exe` 提取 AMI Aptio V IFR 确认：
    - VarStore: **`SaSetup`**（GUID `72C5E28C-7783-43A1-8767-FAD73FCCAFA4`，Size `0x21B`）
    - `0xF5` = `DVMT Pre-Allocated`（默认 `0x01` = 32M，改为 **`0x02` = 64M**）
    - `0xF6` = `DVMT Total Gfx Mem`（默认 `0x03` = MAX，可用于写前双字节校验）
  - 使用 `setup_var.efi (v0.3.1)` 在 `OpenShell` 中校验并写入 `SaSetup:0xF5=0x02` 后，可移除 `stolenmem/fbmem` 限速补丁，内核 `Display Pipe Underrun` 直接从 15 次降为 **0 次**。
- **HDMI 使用要点**：
  - 冷启动时若已插着 HDMI 线，`MCDP2900` 会停留在 BIOS GOP 异常状态；**合盖休眠 3 秒唤醒后再插 HDMI**（或进桌面后再热插）即可让 `MCDP2900` 复位并瞬间清晰输出，所有分辨率稳定无 `Underrun`。日常更推荐直接使用已 100% 满血的 **Type-C 一线通**。

---

## 2. 松下标志性圆形触摸板（Synaptics TM3562-003）

### 2.1 为什么 `VoodooI2CHID` 完全没反应？
- **取证**：在 Linux 与 `ioreg` 中检查设备 `06CB:CDEA`（`Synaptics TM3562-003`），发现其 HID 描述符的 `UsagePage` 是 **`0xFF00`（Synaptics 私有 RMI4-over-I2C-HID）**，而**不是**微软 Precision Touchpad 的 `0x0D`。
- **方案**：移除 `VoodooI2CHID.kext`，改用 **`VoodooI2C 2.9.1 + VoodooRMI 1.4.3`（`RMII2C.kext` + `VoodooInput 1.1.7`）**，配合 `SSDT-GPI0` 启用原生 GPIO 中断。

### 2.2 避坑：严禁 `-vi2c-force-polling`
- **现象**：曾尝试添加 `-vi2c-force-polling` 排查触控间歇失灵，反而导致启动异常。
- **实测结论**：本机 `VoodooGPIO` + `SSDT-GPI0` 的原生中断完全正常，**绝对不要加 `-vi2c-force-polling`**。

### 2.3 圆盘边框导致的单指光标疯狂抖动与防误触平衡
- **现象**：为扩大圆形小触控板的有效操作区，曾将 `VoodooRMI` 的 `PalmRejectionHeight` 设为 `0`、`PalmRejectionWidth` 设为 `25`。结果单指轻触时鼠标光标**左右疯狂跳动**。
- **根因**：松下圆形触摸板边缘下凹且紧贴掌托边框，关闭高度防误触后，手指边缘与边框产生的寄生电容会被持续识别为多点触控。
- **最终平衡参数**（写入 `VoodooRMI.kext/Contents/Info.plist`）：
  ```text
  PalmRejectionWidth     = 12
  PalmRejectionHeight    = 35
  MinYDiffThumbDetection = 300
  ```
  实测单指精准不抖、双指顺滑滚动，彻底收口。

---

## 3. 内置阵列麦克风（Intel SST DMIC）—— 最大突破

### 3.1 背景
CF-SV9 的板载扬声器接在 Realtek ALC295 模拟编解码器上（`AppleALC 1.9.8` + `alcid=28` 即可发声），但**内置双麦阵列直接挂在 Intel cAVS 1.8 SST DSP（`8086:02c8`）的 PDM/DMIC 总线上**。因此单靠 `AppleALC` 时，系统设置里虽然看得到「内建麦克风」，但电平条永远是一条直线。

### 3.2 深度排查过程（从 `v1.0.4` 失败到锁定源码根因）
1. **第一轮测试（`IntelSSTDMIC v1.0.4` 官方发布版 + `-sstdmiclayout=5`）**：
   - 查 `ioreg -r -n IntelSSTDMIC -l`：驱动已成功识别 Comet Lake 平台（`PlatformFamily=CometLake`, `EngineClass=CmlDspAudioEngine`, `Ready=Yes`, `DspActive=Yes`），但 `DspAlive=No`, `HookCalls=0`, `HookStreamOurs=0`。
2. **第二轮测试（追加 `-sstdmicforce`）**：
   - 重启后录音依然无波动。
   - **关键线索**：通过 `sudo dmesg | grep IntelSSTDMIC` 发现 Lilu 钩子**实际上已经挂上了**，而且被调用了 3 次：
     ```text
     IntelSSTDMIC: hook performAudioEngineStart (native 0x0)
     ```
   - 既然钩子已经触发，为什么 `startSession()` 从未被执行？
3. **翻源码定位真正根因**：
   - 对照 `ioreg -r -c AppleHDAEngineInput -l` 输出：
     ```text
     "IOAudioEngineDescription" = "DevShortNameIn"
     "IOAudioEngineGlobalUniqueID" = "AppleHDAEngineInput:1F,3,0,1,0:1"
     "IOAudioSelectorControlSelectionDescriptionKey" = "InternalMic"
     ```
   - 检查 `v1.0.4` 二进制字符串（`strings IntelSSTDMIC`）：**`v1.0.4` 仅硬编码匹配 `"DevShortNameIMic"`**，遇到 `"DevShortNameIn"` 时 `noteEngine()` 直接返回 `false` 跳过！
   - 进一步检视上游 `qqaoshi888/IntelSSTDMIC` 的 `main` 分支（commit `552b9a8`，合并了 PR #5/#6/#7/#9，当时尚未发新 Release），发现上游刚刚合入：
     - `isInternalMicEngine()` 对 `"DevShortNameIn"` + `offersInternalMicSource("InternalMic")` 的精确匹配；
     - 系统输入音量滑块联动 + 软限幅防爆音（soft-knee limiter）；
     - 休眠唤醒后的 DSP 状态重武装（PR #6）与 `ioreg` 诊断刷新。

### 3.3 本地编译与实测验证
- 使用 Apple Command Line Tools（`clang++`）+ `MacKernelSDK` + `Lilu 1.7.2 DEBUG SDK` 本地编译 `main @ 552b9a8`（内嵌 6 套布局含 Comet Lake Layout 5 & 6）。
- 部署到 EFI 重启后，实测语音备忘录与系统声音输入面板**一次收音成功**，`ioreg` 遥测数据：
  ```text
  "DspAlive"       = Yes
  "LastError"      = "OK FW_READY"
  "LayoutId"       = 5
  "ImicTag"        = 1
  "HookCalls"      = 32
  "HookStreamOurs" = 31
  "HookFills"      = 31
  "HookFrames"     = 15872
  "SliderGain"     = 368556
  ```
- **合盖 S3 睡眠 → 唤醒复测**：唤醒后麦克风依然正常收音，无掉线、无爆音。

---

## 4. F 排快捷键（亮度 / 调度中心 / 音量）

- **踩坑 1**：最初在 Karabiner 中映射到 `consumer_key_code: display_brightness_decrement/increment` 与 `key_code: f14/f15`，在 macOS 14.7.7 + PS2 键盘上均未触发系统亮度条。
- **踩坑 2**：排查 `sudo sfltool dumpbtm` 发现 `Karabiner-Elements Privileged Daemons`（`karabiner_grabber`）处于 `disallowed` 状态，导致所有自定义键位均未拦截（用户按 `Fn+F4/F5/F6` 生效其实走的是松下主板硬件媒体键）。
- **最终解**：
  1. 在 [`Extras/karabiner.json`](../Extras/karabiner.json) 中将 `F1/F2/F3` 映射为苹果原生内建键盘码 `apple_vendor_keyboard_key_code`（`brightness_down` / `brightness_up` / `mission_control`），`F4/F5/F6` 映射为 `consumer_key_code`（`mute` / `volume_decrement` / `volume_increment`）；
  2. 在 **系统设置 → 通用 → 登录项** 允许 `Fumihiko Takayama` 后台运行，并授予 `karabiner_grabber` 输入监控权限。全部 6 颗高频功能键立刻生效。

---

## 5. O2 Micro OZ777 SD 读卡器（`1217:8520`）

- 在 `DeviceProperties` 中对 `PciRoot(0x0)/Pci(0x1D,0x0)/Pci(0x0,0x0)` 注入：
  - `compatible = "pci14e4,16bc"`（仿冒 Broadcom 原生 SDXC 控制器）
- 重启后在 `ioreg` 中已确认 macOS 原生 **`AppleSDXC (3.5.2)`** 与 **`AppleSDXCSlot@1`** 成功加载激活（因手头暂无物理 SD 卡，实卡读写待后续补测，欢迎社区反馈）。

---

## 6. 电源与合盖 S3 睡眠加固

```bash
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
配合 `SSDT-PLUG`、`SSDT-EC-USBX`、`SSDT-PMC` 与 `ECEnabler 1.0.6`，电池百分比准确，唤醒后 Wi-Fi、触摸板与内置麦克风全部在线。

---

## 7. 重大突破：破除松下 S0ix 固件封锁，解锁真·硬件 S3 深度睡眠（v1.7.0）

### 7.1 现象与根因定位
松下 CF-SV9 出厂 BIOS 默认启用 Windows Modern Standby（S0ix），在原厂 `DSDT` 中完全省略了 `_S3` 睡眠对象（仅有 `_S0` / `_S4` / `_S5`，且 `SS3_ = Zero`）。这导致 macOS `IOPMrootDomain` 始终打印：
```text
PMRD: System sleep prevented by kPMPCIUnsupported
```
结果合盖或点击睡眠后仅熄屏不降功耗（电源灯常亮、风扇持续运转、6 小时掉电约 20%，无法安全装入内胆包）。

### 7.2 三步精准破局（证据链闭环）
1. **BIOS IFR 隐藏项关闭 S0ix**：
   解包松下官方 AMI Aptio V BIOS（`V2.00L27`）IFR 文本，定位 `Setup` 变量库（GUID `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`，ID `0x1`，Size `0xC8E`）偏移 **`0x14`（`Low Power S0 Idle Capability`）**，在 UEFI Shell 中执行：
   ```text
   setup_var.efi 0x14 0x00 -n Setup -i 1
   ```
2. **注入 `SSDT-S3.aml` 补齐 `_S3` 睡眠对象**：
   定义 `Name (_S3, Package (0x04) { 0x05, 0x05, Zero, Zero })`，重启后 `kPMPCIUnsupported` 立刻消失，`IOSleepSupported = Yes`。
3. **抓包定位 `XDCI` 0.8 ms 秒醒并注入 `SSDT-GPRW.aml`**：
   仅注入 `SSDT-S3.aml` 时，内核日志显示系统虽成功进入 `ACPI SLEEP`，但在 **0.8 ms** 后立刻被 USB 控制器踢醒：
   ```text
   AppleACPIPlatformPower Wake reason: XDCI
   PMRD: system wake events: XDCI XHC
   ```
   反编译 CF-SV9 原厂 `DSDT`，发现全表存在 32 处 `GPRW` 调用（`XDCI` / `XHC` 的 `_PRW` 均调用 `GPRW (0x6D, 0x04)`），且 `Method (GPRW, 2, NotSerialized)` 字节码 `4750525702` 全表唯一。添加 OpenCore `ACPI -> Patch`（`4750525702 → 5850525702`，即 `GPRW → XPRW`）并配对 `SSDT-GPRW.aml`（拦截 `0x6D` / `0x0D` 返回 `Zero`）。

### 7.3 实机终验日志（macOS 15.6 Sequoia）
切回纯 S3 电源参数（`hibernatemode 0 standby 0 autopoweroff 0 powernap 0 ttyskeepawake 0 proximitywake 0 tcpkeepalive 0 lidwake 1`）并移除 `HibernationFixup` 后实测：
```text
2026-12-05 21:06:05  Display is turned off
2026-12-05 21:06:35  Entering Sleep state due to 'Clamshell Sleep':TCPKeepAlive=disabled Using Batt (Charge:90%)
2026-12-05 21:06:50  Display is turned on
2026-12-05 21:06:52  Wake from Normal Sleep [CDNVA] : due to LID0/HID Activity Using BATT (Charge:90%)
                     WakeTime: 2.473 sec
```
- **睡眠态**：合盖 30 秒标准缓冲后进入真·硬件 S3，**电源指示灯呈缓慢呼吸灯闪烁、风扇彻底停转**；
- **唤醒态**：展开屏幕自动触发 `LID0` 唤醒，**`WakeTime: 2.473 sec`**，桌面应用、Wi-Fi、触控板、内置 DMIC 全部无损在线；
- **14 小时过夜续航实测（`2026-12-06 07:41` → `21:48`，纯电池合盖 14h 07m）**：
  - `uptime: up 1 day, 45 mins`，累计 25 次睡/醒 0 崩溃、0 次 `XDCI` 误唤醒；
  - `AppleSmartBattery` 底层原始容量 `6017 / 6275 mAh`（真实剩余 `95.9%`），**14 小时总共仅掉电 4.1%（`~0.29%/h`，约 0.2 W）**，唤醒瞬间电池温度 `29.3°C`，较 S0 息屏（6h 掉 20%）省电 11 倍以上。

### 7.4 意外收获：macOS 15 下 AirDrop 实测可用（同网 / 同 Apple ID）
- `ifconfig awdl0` 确认 Intel AX201 无原生 AWDL 接口（不支持离线无网 P2P 传给陌生人）；
- 但实机在 **macOS 15.6 + `AirportItlwm-Sequoia` + `IntelBluetoothFirmware`** 下，BLE 近场发现完全正常，实测可直接扫描到同 Apple ID 下的 **Mac 与 iPad mini** 并秒传照片与文件（由 macOS 15 / iOS 17+ 自动走 BLE 发现 + 局域网/iCloud 通道完成传输）。

### 7.5 OpenCore 启动器精修
- 将 `Misc -> Security -> ScanPolicy` 由 `0` 收紧为 **`2687747`（`0x290303`）**，消除误扫本机 FAT32 EFI 分区产生的多余 `NO NAME` 占位项；
- 为 `GoldenGate` 主题补充 Retina 规格 `Apple.icns`（`ic07` 128×128 + `ic13` 256×256），使 macOS 系统盘在启动界面直接显示原生访达图标。
