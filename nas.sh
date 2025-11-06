#!/bin/bash
# NAS 管理快捷腳本，可於不同專案重複使用。

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/scripts/lib/common.sh
source "$SCRIPT_DIR/scripts/lib/common.sh"

print_usage() {
    cat <<'EOF'
NAS 管理工具

使用方式：
  ./nas.sh [全域選項] <指令>

指令：
  mount    (m)   掛載 NAS
  umount   (u)   卸載 NAS
  sync     (s)   同步資料（從 NAS 下載）
  backup   (b)   備份資料（上傳到 NAS）
  extract  (e)   在 NAS 上解壓縮並清理
  clean    (c)   清理 NAS 重複檔案
  status   (st)  查看掛載與空間狀態

全域選項：
  --env PATH     指定 .env 位置（預設會自動搜尋）
  -h, --help     顯示說明

範例：
  ./nas.sh --env ~/.config/nas-tool/.env mount
  ./nas.sh sync
  ./nas.sh status
EOF
}

# 解析全域選項
while [[ $# -gt 0 ]]; do
    case "$1" in
        --env)
            if [[ -z "${2:-}" ]]; then
                echo "❌ --env 需要指定路徑" >&2
                exit 1
            fi
            export NAS_ENV_FILE="$2"
            shift 2
            ;;
        --env=*)
            export NAS_ENV_FILE="${1#*=}"
            shift 1
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        -*)
            echo "❌ 未知選項：$1" >&2
            print_usage >&2
            exit 1
            ;;
        *)
            break
            ;;
    esac
done

if [[ $# -lt 1 ]]; then
    print_usage
    exit 1
fi

cmd="$1"
shift || true

case "$cmd" in
    mount|m)
        echo "🔗 掛載 NAS..."
        "$SCRIPT_DIR/scripts/mount.sh" "$@"
        ;;
    umount|u)
        echo "🔓 卸載 NAS..."
        "$SCRIPT_DIR/scripts/umount.sh" "$@"
        ;;
    sync|s)
        echo "💾 同步資料（從 NAS 下載）..."
        "$SCRIPT_DIR/scripts/sync.sh" "$@"
        ;;
    backup|b)
        echo "📤 備份資料（上傳到 NAS）..."
        "$SCRIPT_DIR/scripts/backup.sh" "$@"
        ;;
    extract|e)
        echo "📦 在 NAS 上解壓縮並清理..."
        "$SCRIPT_DIR/scripts/extract.sh" "$@"
        ;;
    clean|c)
        echo "🧹 清理 NAS 上的重複檔案..."
        "$SCRIPT_DIR/scripts/clean.sh" "$@"
        ;;
    status|st)
        # 載入環境變數
        env_file="$(nas::resolve_env_file 2>/dev/null || true)"
        if [ -n "$env_file" ]; then
            export NAS_ENV_FILE="$env_file"
            nas::load_env
        fi

        # 判斷系統並設定掛載點
        if nas::is_windows; then
            MOUNT_POINT="${NAS_MOUNT_POINT:-Z:}"
            MOUNT_POINT_BASH="$(nas::win_to_bash_path "$MOUNT_POINT")"
        else
            MOUNT_POINT="${NAS_MOUNT_POINT:-/mnt/nas}"
            MOUNT_POINT_BASH="$MOUNT_POINT"
        fi

        echo "📊 NAS 掛載狀態 (掛載點: $MOUNT_POINT):"

        # 檢查掛載狀態
        if nas::is_windows; then
            if net use | grep -q "$MOUNT_POINT"; then
                echo "✅ 已掛載"
                net use | grep "$MOUNT_POINT"
                echo ""
                echo "📁 可用空間:"
                df -h "$MOUNT_POINT_BASH" 2>/dev/null || echo "  (無法取得空間資訊)"
            else
                echo "❌ 未掛載"
            fi
        else
            if mount | grep -q " $MOUNT_POINT "; then
                echo "✅ 已掛載"
                mount | grep " $MOUNT_POINT "
                echo ""
                echo "📁 可用空間:"
                df -h "$MOUNT_POINT"
            else
                echo "❌ 未掛載"
            fi
        fi
        ;;
    *)
        echo "❌ 未知指令：$cmd" >&2
        print_usage >&2
        exit 1
        ;;
esac
