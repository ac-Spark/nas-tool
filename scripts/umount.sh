#!/bin/bash
# NAS 卸載腳本
# Windows/Linux 相容版本

# shellcheck source=scripts/nas/lib/common.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

nas::load_env

# Windows 預設使用 Z:, Linux 使用 /mnt/nas
if nas::is_windows; then
    MOUNT_POINT="${NAS_MOUNT_POINT:-Z:}"
else
    MOUNT_POINT="${NAS_MOUNT_POINT:-/mnt/nas}"
fi

echo "🔓 卸載 NAS: $MOUNT_POINT"

# Windows: 使用 net use /delete
if nas::is_windows; then
    # 檢查是否已掛載
    if ! net use | grep -q "$MOUNT_POINT"; then
        echo "ℹ️  NAS 未掛載"
        exit 0
    fi

    echo "🔄 正在卸載 NAS (使用 net use /delete)..."
    net use "$MOUNT_POINT" /delete /y

    if [ $? -eq 0 ]; then
        echo "✅ NAS 卸載成功"
    else
        echo "❌ NAS 卸載失敗"
        echo "可能有程式正在使用該磁碟機"
        exit 1
    fi

# Linux: 使用 umount
else
    # 檢查是否已掛載
    if ! mount | grep -q " $MOUNT_POINT "; then
        echo "ℹ️  NAS 未掛載"
        exit 0
    fi

    echo "🔄 正在卸載 NAS (使用 umount)..."
    sudo umount "$MOUNT_POINT"

    if [ $? -eq 0 ]; then
        echo "✅ NAS 卸載成功"
    else
        echo "❌ NAS 卸載失敗"
        echo "可能有進程正在使用,嘗試強制卸載:"
        echo "  sudo umount -l $MOUNT_POINT"
        exit 1
    fi
fi
