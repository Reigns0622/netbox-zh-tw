#!/usr/bin/env bash
# NetBox 繁體中文翻譯安裝腳本
# NetBox Traditional Chinese translation installer
#
# 適用版本 / Tested on : NetBox 4.4.0
# 轉換來源 / Source     : OpenCC s2twp (簡體 → 繁體台灣詞彙)
#
# 用法 / Usage:
#   sudo ./install.sh                    # 預設 /opt/netbox
#   sudo ./install.sh /path/to/netbox    # 自訂路徑
#   sudo ./install.sh --uninstall        # 還原備份

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NETBOX_BASE="${1:-/opt/netbox}"
ACTION="install"

if [[ "${1:-}" == "--uninstall" ]]; then
    ACTION="uninstall"
    NETBOX_BASE="${2:-/opt/netbox}"
fi

DEST="$NETBOX_BASE/netbox/translations/zh/LC_MESSAGES"
SRC="$SCRIPT_DIR/translations/zh/LC_MESSAGES"

# ---------- 前置檢查 / pre-flight ----------
if [[ ! -d "$NETBOX_BASE" ]]; then
    echo "✗ 找不到 NetBox 目錄 / NetBox not found: $NETBOX_BASE" >&2
    echo "  用法 / Usage: $0 [/path/to/netbox]" >&2
    exit 1
fi

if [[ ! -d "$NETBOX_BASE/netbox/translations" ]]; then
    echo "✗ 這個目錄不像 NetBox / Not a NetBox install: $NETBOX_BASE" >&2
    exit 1
fi

# ---------- 解除安裝 / uninstall ----------
if [[ "$ACTION" == "uninstall" ]]; then
    LATEST_BAK=$(ls -t "$DEST"/django.po.bak.* 2>/dev/null | head -n1 || true)
    if [[ -z "$LATEST_BAK" ]]; then
        echo "✗ 找不到備份檔 / No backup found in $DEST" >&2
        exit 1
    fi
    echo "→ 還原備份 / Restoring: $LATEST_BAK"
    cp "$LATEST_BAK" "$DEST/django.po"
    # 重新編譯 .mo
    if command -v msgfmt >/dev/null 2>&1; then
        msgfmt -o "$DEST/django.mo" "$DEST/django.po"
    fi
    echo "✓ 已還原 / Restored. 請重啟 NetBox / Please restart NetBox:"
    echo "  sudo systemctl restart netbox netbox-rq"
    exit 0
fi

# ---------- 安裝 / install ----------
if [[ ! -f "$SRC/django.po" || ! -f "$SRC/django.mo" ]]; then
    echo "✗ 找不到翻譯檔 / Missing translation files in $SRC" >&2
    exit 1
fi

echo "→ 安裝目標 / Target: $DEST"
mkdir -p "$DEST"

# 備份舊檔 / backup existing
TS=$(date +%Y%m%d%H%M%S)
for f in django.po django.mo; do
    if [[ -f "$DEST/$f" ]]; then
        cp "$DEST/$f" "$DEST/$f.bak.$TS"
        echo "  ✓ 已備份 / backed up: $f → $f.bak.$TS"
    fi
done

# 複製新檔 / copy new files
cp "$SRC/django.po" "$DEST/django.po"
cp "$SRC/django.mo" "$DEST/django.mo"
echo "  ✓ 已複製翻譯檔 / translation files copied"

# 設定權限(若 NetBox 用 netbox 使用者執行)
if id netbox >/dev/null 2>&1; then
    chown -R netbox:netbox "$DEST/django.po" "$DEST/django.mo" 2>/dev/null || true
fi

cat <<EOF

✓ 安裝完成 / Installation complete!

下一步 / Next steps:
  1. 重啟 NetBox 服務 / Restart NetBox:
       sudo systemctl restart netbox netbox-rq

  2. 進入 NetBox 設定 → User Profile → Preferences → Language
     選擇 "Chinese" 並儲存
     Choose "Chinese" and save.

  3. 還原原始簡體中文 / To revert to original Simplified Chinese:
       sudo $0 --uninstall $NETBOX_BASE
EOF
