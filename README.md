# Clean Disk C - Windows 磁盘清理工具集

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)](https://docs.microsoft.com/powershell/)
[![Platform](https://img.shields.io/badge/Platform-Windows-lightgrey.svg)](https://www.microsoft.com/windows)

> 一套帮助 Windows 用户释放 C 盘空间的实用工具集

## 🎯 解决的问题

Windows 用户经常遇到 C 盘空间不足的问题，尤其是：
- 开发工具的缓存占用大量空间（如 UV、npm、pip 等）
- 默认安装位置都在 C 盘
- 不知道哪些目录可以安全迁移

本项目提供一系列脚本工具，帮助你将这些大型缓存目录迁移到其他磁盘。

## 🛠️ 工具列表

### 1. UV Cache Migrator (uv-cache-migrator.ps1)

将 [Astral UV](https://github.com/astral-sh/uv)（Python 包管理器）的缓存从 C 盘迁移到其他磁盘。

**UV 缓存可能占用 10-100+ GB 空间！**

#### 使用方法

```powershell
# 基本用法 - 迁移到 E:\uv
.\uv-cache-migrator.ps1

# 指定目标路径
.\uv-cache-migrator.ps1 -TargetPath "D:\cache\uv"

# 静默执行（不询问确认）
.\uv-cache-migrator.ps1 -TargetPath "E:\uv" -Force

# 只设置环境变量，跳过移动现有缓存（适合重新下载）
.\uv-cache-migrator.ps1 -SkipMove
```

#### 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `-TargetPath` | String | `E:\uv` | 目标路径 |
| `-SkipMove` | Switch | False | 跳过移动现有缓存 |
| `-Force` | Switch | False | 强制执行，不询问确认 |

#### 工作原理

1. 检查当前 UV 缓存大小（默认位置：`%LOCALAPPDATA%\uv`）
2. 在目标位置创建目录结构
3. 设置用户级环境变量：
   - `UV_CACHE_DIR` - 缓存目录
   - `UV_TOOL_DIR` - 工具目录
   - `UV_TOOL_BIN_DIR` - 二进制目录
4. 使用 robocopy 快速移动缓存数据
5. 删除原目录

## 📋 系统要求

- Windows 10/11
- PowerShell 5.1 或更高版本
- 管理员权限（部分操作可能需要）

## 🚀 快速开始

### 方法 1: 直接下载运行

```powershell
# 下载脚本
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/shinjiyu/clean_disk_c/main/uv-cache-migrator.ps1" -OutFile "uv-cache-migrator.ps1"

# 运行脚本
.\uv-cache-migrator.ps1
```

### 方法 2: 克隆仓库

```powershell
git clone https://github.com/shinjiyu/clean_disk_c.git
cd clean_disk_c
.\uv-cache-migrator.ps1
```

## ⚠️ 注意事项

1. **备份重要数据**：虽然脚本使用安全的移动方式，建议先备份重要数据
2. **关闭相关程序**：迁移前请关闭正在使用缓存的程序（如 Python、UV 等）
3. **重启终端**：迁移完成后需要重启终端或重新登录，使环境变量生效
4. **磁盘空间**：确保目标磁盘有足够的空间

## 🗂️ 常见大型缓存目录

以下是 Windows 系统中常见的占用空间较大的目录，未来可能会添加更多迁移工具：

| 目录 | 用途 | 典型大小 |
|------|------|----------|
| `%LOCALAPPDATA%\uv` | Astral UV Python 包缓存 | 10-100+ GB |
| `%APPDATA%\npm-cache` | NPM 包缓存 | 1-10 GB |
| `%LOCALAPPDATA%\pip\Cache` | Pip 包缓存 | 1-20 GB |
| `%USERPROFILE%\.nuget` | NuGet 包缓存 | 1-10 GB |
| `%USERPROFILE%\.gradle` | Gradle 缓存 | 1-20 GB |
| `%USERPROFILE%\.m2` | Maven 缓存 | 1-10 GB |
| `%LOCALAPPDATA%\Docker` | Docker 数据 | 10-100+ GB |

## 🤝 贡献

欢迎提交 Pull Request 添加更多清理工具！

1. Fork 本仓库
2. 创建你的功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交你的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开一个 Pull Request

## 📄 License

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🙏 致谢

- [Astral UV](https://github.com/astral-sh/uv) - 超快的 Python 包管理器
- 所有遇到 C 盘空间不足问题的开发者们 😄
