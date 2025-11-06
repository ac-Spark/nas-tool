#!/bin/bash

# Shared helpers for NAS management scripts.
# Windows compatible version

NAS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAS_ROOT="${NAS_ROOT:-$(dirname "$NAS_LIB_DIR")}"
NAS_PROJECT_ROOT="${NAS_PROJECT_ROOT:-$(cd "$NAS_ROOT/../.." && pwd)}"

# Detect OS
nas::is_windows() {
    [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || -n "${MSYSTEM:-}" ]]
}

# Convert Windows path to Bash path (C:\path -> /c/path)
nas::win_to_bash_path() {
    local win_path="$1"
    # 如果是 Z:\ 格式,轉成 /z/
    if [[ "$win_path" =~ ^([A-Za-z]): ]]; then
        local drive="${BASH_REMATCH[1]}"
        drive="${drive,,}"  # 轉小寫
        local rest="${win_path#*:}"
        rest="${rest//\\//}"  # 反斜線轉斜線
        echo "/${drive}${rest}"
    else
        echo "$win_path"
    fi
}

# Convert Bash path to Windows path (/z/path -> Z:\path)
nas::bash_to_win_path() {
    local bash_path="$1"
    # 如果是 /z/ 格式,轉成 Z:\
    if [[ "$bash_path" =~ ^/([a-z])/ ]]; then
        local drive="${BASH_REMATCH[1]}"
        drive="${drive^^}"  # 轉大寫
        local rest="${bash_path#/[a-z]/}"
        rest="${rest//\//\\}"  # 斜線轉反斜線
        echo "${drive}:\\${rest}"
    else
        echo "$bash_path"
    fi
}

# Try to locate the .env file containing NAS_* variables.
nas::resolve_env_file() {
    if [ -n "${NAS_ENV_FILE:-}" ] && [ -f "$NAS_ENV_FILE" ]; then
        printf '%s\n' "$NAS_ENV_FILE"
        return 0
    fi

    local candidates=(
        "$NAS_ROOT/.env"
        "$NAS_ROOT/../.env"
        "$NAS_PROJECT_ROOT/.env"
        "$PWD/.env"
        "$HOME/.config/nas-tool/.env"
    )

    if [ -n "${NAS_CONFIG_DIR:-}" ]; then
        candidates=("$NAS_CONFIG_DIR/.env" "${candidates[@]}")
    fi

    local candidate
    for candidate in "${candidates[@]}"; do
        if [ -n "$candidate" ] && [ -f "$candidate" ]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done

    return 1
}

# Load NAS_* variables from the resolved env file.
nas::load_env() {
    local env_file
    env_file="$(nas::resolve_env_file)" || {
        echo "❌ 無法找到 NAS 設定 (.env)" >&2
        echo "   可透過環境變數 NAS_ENV_FILE 指定，或放在：" >&2
        echo "   $NAS_ROOT/.env、$NAS_PROJECT_ROOT/.env、\$HOME/.config/nas-tool/.env" >&2
        exit 1
    }

    if [ "${NAS_ENV_LOADED:-}" != "$env_file" ]; then
        export NAS_ENV_FILE="$env_file"
        set -a
        # shellcheck disable=SC1090
        source "$env_file"
        set +a
        export NAS_ENV_LOADED="$env_file"
    fi
}

# Ensure required variables are present (non-empty).
nas::require_vars() {
    local missing=()
    local var
    for var in "$@"; do
        if [ -z "${!var:-}" ]; then
            missing+=("$var")
        fi
    done

    if [ "${#missing[@]}" -gt 0 ]; then
        echo "❌ 缺少必要設定：" "${missing[@]}" >&2
        echo "   請在 $NAS_ENV_FILE 中補上上述變數。" >&2
        exit 1
    fi
}

# Normalise a possibly relative path with NAS_PROJECT_ROOT as base.
nas::resolve_path() {
    local path="$1"
    if [ -z "$path" ]; then
        return 1
    fi
    if [[ "$path" = /* ]]; then
        printf '%s\n' "$path"
    else
        printf '%s\n' "$NAS_PROJECT_ROOT/$path"
    fi
}
