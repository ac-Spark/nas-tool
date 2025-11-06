#!/bin/bash

# NAS 同步腳本
# 從 Synology NAS 拉取 uvr5_separated 資料

set -e

# shellcheck source=scripts/nas/lib/common.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

echo "🔧 檢查 SMB 工具..."
if ! command -v smbclient &> /dev/null; then
    echo "⚠️  需要安裝 SMB 工具"
    echo "請執行以下指令安裝："
    echo "  sudo apt-get update"
    echo "  sudo apt-get install -y cifs-utils smbclient"
    exit 1
fi

nas::load_env
nas::require_vars NAS_IP NAS_SHARE NAS_USER NAS_PASSWORD

# Windows 預設使用 Z:, Linux 使用 /mnt/nas
if nas::is_windows; then
    MOUNT_POINT="${NAS_MOUNT_POINT:-Z:}"
    MOUNT_POINT_BASH="$(nas::win_to_bash_path "$MOUNT_POINT")"
else
    MOUNT_POINT="${NAS_MOUNT_POINT:-/mnt/nas}"
    MOUNT_POINT_BASH="$MOUNT_POINT"
fi

REMOTE_SUBPATH="${NAS_CORPUS_PATH:-ml-material/naer_corpus}"
REMOTE_SUBPATH="${REMOTE_SUBPATH#/}"
REMOTE_SUBPATH="${REMOTE_SUBPATH%/}"
LOCAL_TARGET="$(nas::resolve_path "${LOCAL_DIR:-./corpus_downloads/extracted/}")"

echo "📁 建立本地目標目錄..."
mkdir -p "$LOCAL_TARGET"

# 檢查 NAS 是否已掛載
if nas::is_windows; then
    if ! net use | grep -q "$MOUNT_POINT"; then
        echo "⚠️  NAS 尚未掛載，正在執行掛載腳本..."
        "$SCRIPT_DIR/mount.sh"
    else
        echo "✅ NAS 已掛載在 $MOUNT_POINT"
    fi
else
    if ! mount | grep -q " $MOUNT_POINT "; then
        echo "⚠️  NAS 尚未掛載，正在執行掛載腳本..."
        "$SCRIPT_DIR/mount.sh"
    else
        echo "✅ NAS 已掛載在 $MOUNT_POINT"
    fi
fi

echo "✅ 掛載成功"
echo ""
echo "📊 NAS 資料夾內容:"
ls -lh "$MOUNT_POINT_BASH/$REMOTE_SUBPATH/" | head -20

echo ""
echo "💾 開始複製資料..."
echo "來源: $MOUNT_POINT_BASH/$REMOTE_SUBPATH/"
echo "目標: $LOCAL_TARGET/"
echo ""

# 使用 rsync 複製 (保留權限和時間戳記)
rsync -avh --progress "$MOUNT_POINT_BASH/$REMOTE_SUBPATH/" "$LOCAL_TARGET/"

echo ""
echo "ℹ️  保持 NAS 掛載（使用 nas.sh umount 卸載）"

echo ""
echo "✅ 同步完成！"
echo "📁 資料位置: $LOCAL_TARGET"
echo ""
echo "📊 統計："
du -sh "$LOCAL_TARGET"
find "$LOCAL_TARGET" -type f | wc -l | xargs echo "檔案數量："
