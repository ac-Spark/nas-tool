# 更新紀錄

## v2.0.0 - Windows 跨平台支援 (2025-11-06)

### 🎉 重大更新

現在完全支援 Windows (Git Bash / MSYS2 / Cygwin)!

### ✨ 新功能

- **跨平台自動偵測** - 自動識別 Windows / Linux / macOS 並使用對應指令
- **Windows 掛載整合** - 使用 `net use` 掛載到磁碟機代號 (預設 Z:)
- **自動路徑轉換** - Windows 路徑 (`Z:\`) 和 Bash 路徑 (`/z/`) 自動轉換
- **無需管理員權限** - Windows 用戶不需要 sudo 或管理員權限

### 🔧 技術改進

**common.sh:**
- 新增 `nas::is_windows()` - 偵測 Windows 環境
- 新增 `nas::win_to_bash_path()` - Windows → Bash 路徑轉換
- 新增 `nas::bash_to_win_path()` - Bash → Windows 路徑轉換

**mount.sh:**
- Windows: 使用 `net use` 掛載網路磁碟機
- Linux: 保持使用 `mount -t cifs`
- 自動處理路徑格式

**umount.sh:**
- Windows: 使用 `net use /delete` 卸載
- Linux: 保持使用 `umount`

**backup.sh, sync.sh, extract.sh, clean.sh:**
- 全部支援 Windows 路徑
- 自動切換掛載點格式

**nas.sh (status 指令):**
- Windows: 使用 `net use` 查詢掛載狀態
- Linux: 使用 `mount` 查詢

### 📚 文件更新

- 更新 README.md 加入跨平台說明
- 新增 WINDOWS.md - 完整的 Windows 使用指南
- 更新 .env.example 加入 Windows 設定說明

### 🐛 修正

- 修正路徑處理在 Windows 上的問題
- 改善錯誤訊息提示

### 📌 相容性

- ✅ Windows (Git Bash / MSYS2 / Cygwin)
- ✅ Linux (Ubuntu / Debian / Fedora 等)
- ✅ macOS

---

## v1.0.0 - 初始版本

### 功能

- NAS 掛載/卸載 (Linux/macOS)
- 備份本地資料到 NAS
- 從 NAS 同步資料
- 在 NAS 上解壓縮檔案
- 清理 NAS 重複檔案
- 查看掛載狀態
