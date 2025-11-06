#!/bin/bash
# NAS 掛載腳本
# Windows/Linux 相容版本

# shellcheck source=scripts/nas/lib/common.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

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

echo "🔗 掛載 NAS 到: $MOUNT_POINT"

# Windows: 使用 net use
if nas::is_windows; then
    # 檢查是否已掛載
    if net use | grep -q "$MOUNT_POINT"; then
        echo "✅ NAS 已經掛載在 $MOUNT_POINT"
        ls -lh "$MOUNT_POINT_BASH" 2>/dev/null | head -5 || true
        exit 0
    fi

    # 掛載 NAS
    echo "🔄 正在掛載 NAS (使用 net use)..."
    # 執行 net use 指令
    net use "$MOUNT_POINT" "\\\\${NAS_IP}\\${NAS_SHARE}" "/user:${NAS_USER}" "${NAS_PASSWORD}" /persistent:no

    if [ $? -eq 0 ]; then
        echo "✅ NAS 掛載成功"
        echo "📁 掛載點: $MOUNT_POINT (Bash 路徑: $MOUNT_POINT_BASH)"
        ls -lh "$MOUNT_POINT_BASH" 2>/dev/null | head -5 || true
    else
        echo "❌ NAS 掛載失敗"
        exit 1
    fi

# Linux: 使用 mount
else
    # 檢查掛載點是否存在
    if [ ! -d "$MOUNT_POINT" ]; then
        echo "建立掛載點: $MOUNT_POINT"
        sudo mkdir -p "$MOUNT_POINT"
    fi

    # 檢查是否已經掛載
    if mount | grep -q " $MOUNT_POINT "; then
        echo "✅ NAS 已經掛載在 $MOUNT_POINT"
        exit 0
    fi

    # 掛載 NAS
    echo "🔄 正在掛載 NAS (使用 mount)..."
    sudo mount -t cifs "//$NAS_IP/$NAS_SHARE" "$MOUNT_POINT" \
        -o username="$NAS_USER",password="$NAS_PASSWORD",uid=1000,gid=1000,file_mode=0755,dir_mode=0755

    if [ $? -eq 0 ]; then
        echo "✅ NAS 掛載成功"
        echo "📁 掛載點: $MOUNT_POINT"
        ls -lh "$MOUNT_POINT" | head -5
    else
        echo "❌ NAS 掛載失敗"
        exit 1
    fi
fi
