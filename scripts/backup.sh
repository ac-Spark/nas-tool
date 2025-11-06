#!/bin/bash
# 備份處理好的檔案到 NAS

set -e

# shellcheck source=scripts/nas/lib/common.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

nas::load_env
nas::require_vars NAS_IP NAS_SHARE NAS_USER NAS_PASSWORD

REMOTE_SUBPATH="${NAS_CORPUS_PATH:-ml-material/naer_corpus}"
REMOTE_SUBPATH="${REMOTE_SUBPATH#/}"
REMOTE_SUBPATH="${REMOTE_SUBPATH%/}"
LOCAL_DIR_RESOLVED="$(nas::resolve_path "${LOCAL_DIR:-./corpus_downloads/extracted/}")"

# Windows 預設使用 Z:, Linux 使用 /mnt/nas
if nas::is_windows; then
    MOUNT_POINT="${NAS_MOUNT_POINT:-Z:}"
    MOUNT_POINT_BASH="$(nas::win_to_bash_path "$MOUNT_POINT")"
else
    MOUNT_POINT="${NAS_MOUNT_POINT:-/mnt/nas}"
    MOUNT_POINT_BASH="$MOUNT_POINT"
fi

echo "📤 備份資料到 NAS"
echo "================================"
echo ""

# 檢查來源目錄
if [ ! -d "$LOCAL_DIR_RESOLVED" ]; then
    echo "❌ 來源目錄不存在: $LOCAL_DIR_RESOLVED"
    exit 1
fi

# 統計檔案
file_count=$(find "$LOCAL_DIR_RESOLVED" -type f | wc -l)
total_size=$(du -sh "$LOCAL_DIR_RESOLVED" | cut -f1)

echo "📊 本地檔案統計:"
echo "  目錄: $LOCAL_DIR_RESOLVED"
echo "  檔案數: $file_count 個"
echo "  總大小: $total_size"
echo ""

if [ "$file_count" -eq 0 ]; then
    echo "⚠️  沒有檔案需要備份"
    exit 0
fi

# 檢查 NAS 是否已掛載
if nas::is_windows; then
    if ! net use | grep -q "$MOUNT_POINT"; then
        echo "⚠️  NAS 尚未掛載，正在執行掛載..."
        "$SCRIPT_DIR/mount.sh"
    fi
else
    if ! mount | grep -q " $MOUNT_POINT "; then
        echo "⚠️  NAS 尚未掛載，正在執行掛載..."
        "$SCRIPT_DIR/mount.sh"
    fi
fi

# 確保 NAS 目標目錄存在 (使用 Bash 路徑)
NAS_TARGET="$MOUNT_POINT_BASH/$REMOTE_SUBPATH"
echo "📁 檢查 NAS 目標目錄: $NAS_TARGET"

if [ ! -d "$NAS_TARGET" ]; then
    echo "🔧 建立 NAS 目錄..."
    mkdir -p "$NAS_TARGET" || {
        echo "❌ 無法建立目錄，可能需要寫入權限"
        exit 1
    }
fi

echo ""
echo "💾 開始備份..."
echo "來源: $LOCAL_DIR_RESOLVED/"
echo "目標: $NAS_TARGET/"
echo ""

# 詢問備份模式
echo "選擇備份模式："
echo "  1. 僅備份新檔案（不覆蓋已存在）[推薦]"
echo "  2. 同步所有檔案（覆蓋舊檔案）"
echo -n "請選擇 [1/2，預設: 1]: "
read mode
mode="${mode:-1}"

if [ "$mode" = "2" ]; then
    # 完整同步（會覆蓋）
    echo ""
    echo "⚠️  此操作會覆蓋 NAS 上已存在的檔案"
    echo -n "確定要繼續嗎？[y/N]: "
    read confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        echo "取消備份"
        exit 0
    fi
    rsync -avh --progress "$LOCAL_DIR_RESOLVED/" "$NAS_TARGET/"
else
    # 僅備份新檔案（不覆蓋）
    rsync -avh --progress --ignore-existing "$LOCAL_DIR_RESOLVED/" "$NAS_TARGET/"
fi

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 備份完成！"
    echo ""
    echo "📊 NAS 目錄統計："
    du -sh "$NAS_TARGET"
    find "$NAS_TARGET" -type f | wc -l | xargs echo "檔案數量："
else
    echo ""
    echo "❌ 備份失敗"
    exit 1
fi
