# Windows 使用指南

本工具完全支援 Windows,透過 Git Bash 環境即可使用所有功能!

## 🚀 快速開始 (Windows)

### 1. 前置需求

- **Git Bash** - [下載安裝](https://git-scm.com/download/win)
- 或使用 **MSYS2** / **Cygwin**

### 2. 設定環境

```bash
# 複製設定範本
cp .env.example .env

# 編輯設定 (使用任何文字編輯器)
notepad .env
```

**重要設定:**
```bash
NAS_IP="10.9.0.252"              # 你的 NAS IP
NAS_SHARE="Ai360Share"           # 分享資料夾名稱
NAS_MOUNT_POINT="Z:"             # Windows 磁碟機代號
NAS_USER="你的帳號"
NAS_PASSWORD="你的密碼"
```

### 3. 使用指令

在 Git Bash 中執行:

```bash
# 掛載 NAS 到 Z: 磁碟機
./nas.sh mount

# 查看狀態
./nas.sh status

# 備份到 NAS
./nas.sh backup

# 從 NAS 同步
./nas.sh sync

# 卸載 NAS
./nas.sh umount
```

## 🔧 工作原理

### 自動路徑轉換

工具會自動處理 Windows 和 Bash 之間的路徑轉換:

| Windows 路徑 | Bash 路徑 | 說明 |
|-------------|----------|------|
| `Z:\` | `/z/` | 掛載點 |
| `C:\Users\user\data` | `/c/Users/user/data` | 本地路徑 |
| `Z:\folder\file.txt` | `/z/folder/file.txt` | NAS 檔案 |

### 使用 `net use` 指令

在 Windows 上,工具使用 `net use` 指令來掛載/卸載網路磁碟機:

```bash
# 掛載
net use Z: \\NAS_IP\ShareName /user:username password

# 卸載
net use Z: /delete /y
```

**優點:**
- ✅ 不需要管理員權限
- ✅ 與 Windows 檔案總管完全整合
- ✅ 可以直接在檔案總管中看到 Z: 磁碟機

## 📝 範例操作

### 完整備份流程

```bash
# 1. 掛載 NAS
$ ./nas.sh mount
🔗 掛載 NAS 到: Z:
🔄 正在掛載 NAS (使用 net use)...
✅ NAS 掛載成功
📁 掛載點: Z: (Bash 路徑: /z/)

# 2. 查看掛載狀態
$ ./nas.sh status
📊 NAS 掛載狀態 (掛載點: Z:):
✅ 已掛載
Status       Local     Remote                    Network
-------------------------------------------------------------------------------
OK           Z:        \\10.9.0.252\Ai360Share   Microsoft Windows Network

📁 可用空間:
Filesystem      Size  Used Avail Use% Mounted on
Z:              2.0T  1.5T  500G  75% /z

# 3. 備份資料到 NAS
$ ./nas.sh backup
📤 備份資料到 NAS
[選擇備份模式並確認...]
✅ 備份完成!

# 4. 卸載 NAS
$ ./nas.sh umount
🔓 卸載 NAS: Z:
✅ NAS 卸載成功
```

## ⚠️ 常見問題

### Q1: 找不到 `net` 指令?

**A:** Git Bash 可以呼叫 Windows 系統指令。如果出現問題,請確認:
```bash
# 測試 net 指令
which net
# 應該顯示: /c/Windows/System32/net
```

### Q2: 掛載時出現「多個連線」錯誤?

**A:** Windows 不允許同一個 NAS 使用不同帳號建立多個連線。解決方式:

```bash
# 清除所有現有連線
net use * /delete /y

# 重新掛載
./nas.sh mount
```

### Q3: 磁碟機代號已被占用?

**A:** 修改 `.env` 中的 `NAS_MOUNT_POINT`:

```bash
# 改用其他磁碟機代號
NAS_MOUNT_POINT="Y:"  # 或 X:, W: 等
```

### Q4: 路徑中有空格怎麼辦?

**A:** 工具會自動處理,但如果手動操作請加引號:

```bash
# 正確
cd "/z/My Folder"

# 錯誤
cd /z/My Folder
```

### Q5: rsync 太慢或沒有?

**A:** Git Bash 通常包含 rsync。如果沒有:
1. 使用 [MSYS2](https://www.msys2.org/) 安裝: `pacman -S rsync`
2. 或從 [cwRsync](https://www.itefix.net/cwrsync) 下載

## 🎯 進階技巧

### 整合到 Windows 排程工作

建立 `.bat` 檔案來呼叫 Bash 腳本:

**backup_daily.bat:**
```batch
@echo off
"C:\Program Files\Git\bin\bash.exe" -c "cd /c/path/to/nas-tool && ./nas.sh backup"
```

然後在「工作排程器」中設定定時執行。

### 使用別名簡化指令

在 `~/.bashrc` 中加入:

```bash
alias nas-mount='cd /c/path/to/nas-tool && ./nas.sh mount'
alias nas-sync='cd /c/path/to/nas-tool && ./nas.sh sync'
alias nas-backup='cd /c/path/to/nas-tool && ./nas.sh backup'
```

之後只需要執行 `nas-mount` 等簡化指令。

## 📌 Windows 特定限制

1. **檔案權限** - Windows 不完全支援 UNIX 檔案權限,rsync 的 `-a` 參數會忽略某些權限設定
2. **符號連結** - 需要管理員權限才能建立,工具會自動跳過
3. **大小寫** - Windows 檔案系統不區分大小寫,NAS 可能會

## 🔗 相關資源

- [Git for Windows](https://git-scm.com/download/win)
- [MSYS2](https://www.msys2.org/)
- [Windows 的 rsync 教學](https://github.com/rsync-project/rsync)

---

如果遇到其他問題,請參考主要的 [README.md](README.md) 或提交 Issue。
