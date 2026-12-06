#!/bin/bash
set -euo pipefail

echo "=== 1/3 应用黑苹果睡眠电源加固 (pmset) ==="
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 ttyskeepawake 0 proximitywake 0 tcpkeepalive 0 lidwake 1
echo "✓ pmset 睡眠参数已写入"

echo ""
echo "=== 2/3 恢复 F1~F6 快捷键配置 (Karabiner-Elements) ==="
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/karabiner"
if [ -f "$SCRIPT_DIR/Config/karabiner.json" ]; then
    cp "$SCRIPT_DIR/Config/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
elif [ -f "$SCRIPT_DIR/karabiner.json" ]; then
    cp "$SCRIPT_DIR/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
fi
echo "✓ 已写入 ~/.config/karabiner/karabiner.json"

echo ""
echo "=== 3/3 安装 Karabiner-Elements 与授权提示 ==="
if [ ! -d "/Applications/Karabiner-Elements.app" ]; then
    if [ -f "$SCRIPT_DIR/Apps/Karabiner-Elements-15.3.0.dmg" ]; then
        echo "正在打开本地备份的 Karabiner-Elements-15.3.0.dmg，请双击 .pkg 完成安装..."
        open "$SCRIPT_DIR/Apps/Karabiner-Elements-15.3.0.dmg"
    else
        echo "请先安装 Karabiner-Elements (https://karabiner-elements.pqrs.org/)"
    fi
else
    echo "✓ 检测到已安装 Karabiner-Elements"
    open -a "Karabiner-Elements" || true
fi

echo ""
echo "=================================================="
echo "完成！最后只需手动点两下授权："
echo "1. 系统设置 → 通用 → 登录项 → 允许在后台 → 开启 Fumihiko Takayama"
echo "2. 系统设置 → 隐私与安全性 → 输入监控 → 勾选 karabiner_grabber"
echo "完成后无需重启，F1/F2(亮度)、F3(调度中心)、F4/F5/F6(音量) 立刻生效！"
echo "=================================================="
