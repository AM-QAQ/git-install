# git-install

<p align="center"><a href="#一一键安装脚本"><b>一键安装脚本</b></a> &nbsp;|&nbsp; <a href="#二手动安装"><b>手动安装</b></a> &nbsp;|&nbsp; <a href="#windows-安装"><b>Windows</b></a> &nbsp;|&nbsp; <a href="#macos-安装"><b>macOS</b></a> &nbsp;|&nbsp; <a href="#linux-安装"><b>Linux</b></a></p>

## 一、一键安装脚本

### Windows

以**管理员身份**打开 PowerShell：

```powershell
irm https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.ps1 | iex
```

### macOS

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.sh | bash
```

### Linux

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.sh | sudo bash
```

> 无需下载仓库，自动安装 Git；安装完成后按提示配置 `user.name` 和 `user.email`。

---

## 二、手动安装

### 下载安装包

| 系统 | 安装包 | 下载 |
| --- | --- | --- |
| Windows | x86_64 安装程序 | [git-windows-x86_64-setup.exe](../../releases/latest/download/git-windows-x86_64-setup.exe) |
| Windows | ARM64 安装程序 | [git-windows-arm64-setup.exe](../../releases/latest/download/git-windows-arm64-setup.exe) |
| Linux | 官方源码包 | [前往 Releases](../../releases/latest) |

> 安装包由 GitHub Actions 每两周（每月 1 日、15 日 10:00）自动检查 Git 官方更新并同步到 [Releases](../../releases/latest)，无更新自动跳过。macOS 官方已不再提供独立安装包，请按下方步骤使用命令行工具或 Homebrew 安装。

---

## Windows 安装

### 第 1 步：运行安装程序

双击 `git-windows-x86_64-setup.exe`（ARM 电脑用 `git-windows-arm64-setup.exe`），之后一路点击 **Next**。以下几个页面保持默认即可：

- **Choosing the default editor**：默认编辑器，保持 **Vim** 或改选自己熟悉的编辑器（如 Visual Studio Code）。
- **Adjusting the name of the initial branch**：初始分支名，保持默认。
- **Adjusting your PATH environment**：保持推荐项 **Git from the command line and also from 3rd-party software**，这样在命令提示符、PowerShell 和其他软件中都能直接使用 `git`。
- **Configuring the line ending conversions**：保持 **Checkout Windows-style, commit Unix-style line endings**。

最后点击 **Install**，完成后点击 **Finish**。

![Windows：Git 安装向导的 PATH 选项](assets/win-step1-setup.png)

### 第 2 步：验证安装

新开一个 PowerShell 或命令提示符（已打开的窗口不会读取新的 PATH），运行：

```powershell
git --version
```

显示 `git version 2.x.x.windows.x` 即安装成功。

![Windows：验证 Git 安装](assets/win-step2-verify.png)

### 第 3 步：配置用户名和邮箱

每次提交都会记录这里设置的名字和邮箱：

```bash
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
git config --global --list
```

![Windows：配置 Git 用户名和邮箱](assets/win-step3-config.png)

---

## macOS 安装

### 第 1 步：安装 Git

在「终端」中运行下面任意一种方式：

方式一，安装 Apple 的 Xcode 命令行工具（自带 Git），在弹出的窗口中点击 **安装**：

```bash
xcode-select --install
```

方式二，使用 Homebrew 安装最新版 Git：

```bash
brew install git
```

![macOS：安装 Git](assets/mac-step1-install.png)

### 第 2 步：验证并配置用户名和邮箱

```bash
git --version
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
```

![macOS：验证并配置 Git](assets/mac-step2-config.png)

---

## Linux 安装

### 第 1 步：安装 Git

以 Ubuntu / Debian 为例：

```bash
sudo apt update
sudo apt install -y git
```

CentOS / RHEL / Fedora 使用 `sudo dnf install -y git`。

### 第 2 步：验证并配置用户名和邮箱

```bash
git --version
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
```

![Linux：安装、验证并配置 Git](assets/linux-step1-install.png)
