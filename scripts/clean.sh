#!/bin/bash
# 清理 NAS 上重複的 JSON 檔案

set -e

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

REMOTE_SUBPATH="${NAS_CORPUS_PATH:-ml-material/naer_corpus}"
REMOTE_SUBPATH="${REMOTE_SUBPATH#/}"
REMOTE_SUBPATH="${REMOTE_SUBPATH%/}"
NAS_BASE="$MOUNT_POINT_BASH/$REMOTE_SUBPATH"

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

echo "======================================================"
echo "清理 NAS 上的重複 JSON 檔案"
echo "======================================================"
echo ""

if [ ! -d "$NAS_BASE" ]; then
    echo "❌ NAS 目錄不存在: $NAS_BASE"
    echo "請確認 NAS 已掛載"
    exit 1
fi

# 檢查 full_corpus/TAT-MOE-train 目錄
TRAIN_DIR="$NAS_BASE/full_corpus/TAT-MOE-train"

if [ ! -d "$TRAIN_DIR" ]; then
    echo "✓ TAT-MOE-train 目錄不存在，無需清理"
    exit 0
fi

# 統計要刪除的目錄
speaker_dirs=$(find "$TRAIN_DIR" -maxdepth 1 -type d -name "*_*" 2>/dev/null | wc -l)

if [ "$speaker_dirs" -eq 0 ]; then
    echo "✓ 沒有重複的說話人目錄需要清理"
    exit 0
fi

echo "發現重複的 JSON 目錄:"
echo "  說話人目錄: $speaker_dirs 個"
echo ""
echo "這些 JSON 已經在 TAT-MOE-train-json 目錄中"
echo ""

read -p "確認刪除 NAS 上的重複 JSON 目錄? [y/N] " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "取消操作"
    exit 0
fi

echo ""
echo "刪除中..."

cd "$TRAIN_DIR"
find . -maxdepth 1 -type d -name "*_*" -exec rm -rf {} +

echo ""
echo "✓ NAS 清理完成！"
echo ""
echo "目前結構:"
ls -lah "$TRAIN_DIR/" | grep "^d" | tail -n +2
