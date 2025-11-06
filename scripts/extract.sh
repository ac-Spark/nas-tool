#!/bin/bash
# 在 NAS 上解壓縮語料庫並清理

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

if [ ! -d "$NAS_BASE" ]; then
    echo "❌ NAS 目錄不存在: $NAS_BASE"
    exit 1
fi

echo "======================================================"
echo "在 NAS 上解壓縮台語語料庫"
echo "======================================================"

# 解壓縮函數
extract_and_clean() {
    local zip_file="$1"
    local target_dir="$(dirname "$zip_file")"

    echo ""
    echo "解壓縮: $(basename "$zip_file")"
    cd "$target_dir"

    # 解壓縮
    unzip -q -o "$(basename "$zip_file")"

    echo "✓ 完成: $(basename "$zip_file")"
}

# 1. 解壓縮 1mic_version
echo ""
echo "[1/2] 解壓縮單麥克風版本..."
cd "$NAS_BASE/1mic_version"

for zip in *.zip; do
    if [ -f "$zip" ]; then
        extract_and_clean "$NAS_BASE/1mic_version/$zip"
    fi
done

# 2. 解壓縮 full_corpus
echo ""
echo "[2/2] 解壓縮完整語料庫..."
cd "$NAS_BASE/full_corpus"

for zip in *.zip; do
    if [ -f "$zip" ]; then
        extract_and_clean "$NAS_BASE/full_corpus/$zip"
    fi
done

# 3. 清理垃圾檔案
echo ""
echo "======================================================"
echo "清理 macOS 垃圾檔案..."
echo "======================================================"

find "$NAS_BASE" -name "._*" -type f -delete 2>/dev/null
find "$NAS_BASE" -name ".DS_Store" -type f -delete 2>/dev/null
find "$NAS_BASE" -name "__MACOSX" -type d -exec rm -rf {} + 2>/dev/null

echo "✓ 垃圾檔案已清理"

# 4. 整理目錄結構（移除 hash 目錄）
echo ""
echo "======================================================"
echo "整理目錄結構（移除 hash 目錄）..."
echo "======================================================"

cd "$NAS_BASE"

# 處理所有 hash 目錄
while IFS= read -r hash_dir; do
    parent_dir=$(dirname "$hash_dir")
    echo "整理: $parent_dir"

    # 移動內容到上層
    mv "$hash_dir"/* "$parent_dir/" 2>/dev/null || true

    # 刪除空的 hash 目錄
    rmdir "$hash_dir" 2>/dev/null || true

done < <(find "$NAS_BASE" -type d -name "*-master")

echo "✓ 目錄結構已整理"

# 5. 統計結果
echo ""
echo "======================================================"
echo "解壓縮完成！"
echo "======================================================"
echo "檔案統計:"
echo "  總檔案數: $(find "$NAS_BASE" -type f | wc -l)"
echo "  JSON 檔案: $(find "$NAS_BASE" -name "*.json" -type f | wc -l)"
echo "  WAV 音檔: $(find "$NAS_BASE" -name "*.wav" -type f | wc -l)"
echo "  總大小: $(du -sh "$NAS_BASE" | cut -f1)"
echo ""
echo "位置: $NAS_BASE"
