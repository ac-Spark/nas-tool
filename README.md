# NAS Tool

通用的 NAS 管理工具,支援掛載、備份、同步等操作。

**✨ 跨平台支援:** Windows (Git Bash) / Linux / macOS

> 📘 **Windows 用戶:** 請參考 [Windows 使用指南](WINDOWS.md) 取得詳細說明

## 功能特色

- 🔗 **掛載/卸載** NAS 網路硬碟
- 📤 **備份** 本地資料到 NAS
- 📥 **同步** 從 NAS 下載資料
- 📦 **解壓縮** 在 NAS 上直接解壓縮檔案
- 🧹 **清理** NAS 上的重複或垃圾檔案
- 📊 **狀態查詢** 查看掛載狀態和空間使用

## 快速開始

### 1. 配置環境

複製範本並編輯設定:

```bash
cp .env.example .env
nano .env
```

填入你的 NAS 連線資訊:

```bash
# NAS 連線設定
NAS_IP="10.9.0.252"              # NAS IP 位址
NAS_SHARE="Ai360Share"           # 分享資料夾名稱
NAS_MOUNT_POINT="/mnt/nas"       # 本地掛載點
NAS_USER="你的帳號"              # NAS 使用者名稱
NAS_PASSWORD="你的密碼"          # NAS 密碼

# 路徑設定
NAS_CORPUS_PATH="ml-material/naer_corpus"  # NAS 上的資料路徑
LOCAL_DIR="corpus_downloads/extracted"     # 本地資料路徑
```

### 2. 使用指令

```bash
# 掛載 NAS
./nas.sh mount

# 查看狀態
./nas.sh status

# 備份到 NAS
./nas.sh backup

# 從 NAS 同步
./nas.sh sync

# 在 NAS 上解壓縮
./nas.sh extract

# 清理 NAS 重複檔案
./nas.sh clean

# 卸載 NAS
./nas.sh umount
```

### 3. 指定 .env 位置

如果 .env 不在同一目錄,可以用 `--env` 指定:

```bash
./nas.sh --env ~/.config/myproject/.env mount
./nas.sh --env /path/to/.env backup
```

## 指令說明

### mount (m)
掛載 NAS 到本地掛載點

```bash
./nas.sh mount
./nas.sh m      # 短指令
```

### umount (u)
卸載 NAS

```bash
./nas.sh umount
./nas.sh u      # 短指令
```

### backup (b)
備份本地資料到 NAS

```bash
./nas.sh backup
./nas.sh b      # 短指令
```

支援兩種模式:
1. **僅備份新檔案** (預設) - 不覆蓋 NAS 上已存在的檔案
2. **同步所有檔案** - 覆蓋舊檔案,會要求二次確認

### sync (s)
從 NAS 同步資料到本地

```bash
./nas.sh sync
./nas.sh s      # 短指令
```

### extract (e)
在 NAS 上直接解壓縮檔案並清理

```bash
./nas.sh extract
./nas.sh e      # 短指令
```

功能:
- 解壓縮 zip 和 7z 檔案
- 自動清理 macOS 垃圾檔案 (`._*`, `.DS_Store`, `__MACOSX`)
- 整理目錄結構 (移除 hash 目錄)

### clean (c)
清理 NAS 上的重複檔案

```bash
./nas.sh clean
./nas.sh c      # 短指令
```

### status (st)
查看 NAS 掛載狀態和空間使用

```bash
./nas.sh status
./nas.sh st     # 短指令
```

## 在專案中使用

### 方法 1: Git Submodule

```bash
# 在你的專案中
cd /path/to/your/project
git submodule add <repository-url> tools/nas-tool

# 使用
./tools/nas-tool/nas.sh mount
```

### 方法 2: 直接複製

```bash
# 複製到專案
cp -r ~/tools/nas-tool /path/to/your/project/scripts/

# 使用
./scripts/nas-tool/nas.sh mount
```

### 方法 3: 符號連結

```bash
# 建立符號連結
ln -s ~/tools/nas-tool /path/to/your/project/tools/nas-tool

# 使用
./tools/nas-tool/nas.sh mount
```

## 目錄結構

```
nas-tool/
├── README.md           # 說明文件
├── .env.example        # 環境變數範本
├── .gitignore          # Git 忽略清單
├── nas.sh              # 主程式入口
└── nas/                # 腳本目錄
    ├── lib/
    │   └── common.sh   # 共用函式庫
    ├── mount.sh        # 掛載 NAS
    ├── umount.sh       # 卸載 NAS
    ├── backup.sh       # 備份到 NAS
    ├── sync.sh         # 從 NAS 同步
    ├── extract.sh      # 在 NAS 上解壓縮
    └── clean.sh        # 清理重複檔案
```

## 環境變數說明

### 必要變數

| 變數 | 說明 | 範例 |
|------|------|------|
| `NAS_IP` | NAS IP 位址 | `10.9.0.252` |
| `NAS_SHARE` | 分享資料夾名稱 | `Ai360Share` |
| `NAS_USER` | NAS 使用者名稱 | `admin` |
| `NAS_PASSWORD` | NAS 密碼 | `your_password` |

### 選用變數

| 變數 | 說明 | 預設值 |
|------|------|--------|
| `NAS_MOUNT_POINT` | 本地掛載點 | `/mnt/nas` |
| `NAS_CORPUS_PATH` | NAS 上的資料路徑 | `ml-material/naer_corpus` |
| `LOCAL_DIR` | 本地資料路徑 | `corpus_downloads/extracted` |

## 注意事項

- `.env` 檔案包含敏感資訊,請勿提交到 Git
- **Windows 用戶:**
  - 預設掛載到 `Z:` 磁碟機 (可在 .env 中修改)
  - 使用 `net use` 指令掛載,不需要管理員權限
  - 在 Bash 中會自動轉換路徑 (`Z:` ↔ `/z/`)
- **Linux/macOS 用戶:**
  - 預設掛載到 `/mnt/nas`
  - 需要 `cifs-utils` 套件
  - 首次使用需要 `sudo` 權限建立掛載點

## 系統需求

### 🪟 **Windows**
- **Bash 環境** - Git Bash / MSYS2 / Cygwin
- `rsync` (通常 Git Bash 已包含)
- `unzip` / `7z` (用於解壓縮)
- **不需要** WSL,可在原生 Windows 上運行

### 🐧 **Linux / macOS**
- Bash 4.0+
- `rsync` (用於備份和同步)
- `cifs-utils` (用於掛載 CIFS/SMB)
- `unzip` / `7z` (用於解壓縮)

### 安裝依賴

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install cifs-utils rsync p7zip-full unzip
```

**Windows (Git Bash):**
通常無需額外安裝,Git Bash 已包含大部分工具

## 故障排除

### Windows 掛載失敗

1. 檢查 NAS IP 和連線:
   ```bash
   ping <NAS_IP>
   ```

2. 檢查是否有其他程式占用該磁碟機代號:
   ```bash
   net use
   ```

3. 確認帳號密碼正確

4. 如果出現「多個連線」錯誤:
   ```bash
   net use * /delete /y    # 清除所有網路磁碟機
   ./nas.sh mount          # 重新掛載
   ```

### Linux/macOS 掛載失敗

1. 檢查 NAS IP 和連線:
   ```bash
   ping <NAS_IP>
   ```

2. 檢查分享資料夾名稱是否正確

3. 確認帳號密碼正確

4. 檢查是否已安裝 `cifs-utils`:
   ```bash
   sudo apt install cifs-utils
   ```

### 找不到 .env 檔案

確保 .env 在以下位置之一:
- nas-tool 根目錄
- 使用 `--env` 指定路徑

### 權限問題

如果遇到權限錯誤:

```bash
# 掛載時加上 uid 和 gid
# (已內建在 mount.sh 中)

# 或檢查掛載點權限
ls -la /mnt/nas
```

## License

MIT

## 作者

建立此工具用於管理台語語料庫備份。

## 貢獻

歡迎提交 Issue 和 Pull Request!
