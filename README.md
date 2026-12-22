# Git 安装教程

**只选一种方式。** 选你的系统，复制命令一键安装。想自己操作就展开对应的手动步骤。

[Windows](#windows) · [macOS](#macos) · [Linux](#linux) · [安装遇到问题](#安装遇到问题)

适合个人电脑首次安装。已装过请先按手动步骤末尾的方法验证。配图仅供参考。

## Windows

按 `Win + S`，搜索 `PowerShell`，点击 **以管理员身份运行 → 是**。复制下面的命令，粘贴并按回车。

```powershell
irm https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.ps1 | iex
```

看到 **`git version` 和版本号** 就成功了。

<details>
<summary>展开 Windows 手动安装步骤</summary>

不确定电脑类型？按 `Win + S` 搜索并打开 **系统信息**，查看 **系统类型**。

1. 下载 [Git 安装程序（大多数 Intel / AMD 电脑）](../../releases/latest/download/git-windows-x86_64-setup.exe)。只有 ARM 电脑才选 [ARM64 版](../../releases/latest/download/git-windows-arm64-setup.exe)。
2. 双击下载的文件，保持默认选项，点击 **Next**。在 **Adjusting your PATH environment** 页，确认选中图中的中间一项。
3. 点击 **Install → Finish** 完成安装。

![Git 安装程序的 PATH 选项](assets/win-step1-setup.png)

关掉原来的终端，按 `Win + R`，输入 `cmd` 并回车，再运行 `git --version`。看到 **`git version` 和版本号** 就成功了。

![Git 版本号示例](assets/win-step2-verify.png)

</details>

## macOS

按 `Command + 空格`，输入「终端」并回车。粘贴命令并回车。如需密码，输入电脑登录密码并回车，输入时不显示字符。

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.sh | bash
```

如果出现弹窗，请点 **安装**。完成后新开终端，运行 `git --version`。看到 **`git version` 和版本号** 就成功了。

<details>
<summary>展开 macOS 手动安装步骤</summary>

在终端运行 `xcode-select --install`。在弹窗中点击 **安装**，等待安装结束。如果提示工具已安装，直接验证即可。

关闭并重新打开终端，运行 `git --version`。看到 **`git version` 和版本号** 就成功了。

</details>

## Linux

适用于 Ubuntu / Debian。打开终端（Ubuntu 可按 `Ctrl + Alt + T`）。粘贴命令并回车。如需密码，输入电脑登录密码并回车，输入时不显示字符。

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.sh | sudo bash
```

看到 **`git version` 和版本号** 就成功了。

<details>
<summary>展开 Linux 手动安装步骤</summary>

在终端逐行运行。

```bash
sudo apt update
sudo apt install -y git
git --version
```

看到 **`git version` 和版本号** 就成功了。

</details>

## 安装遇到问题

<details>
<summary>点击查看解决方法</summary>

**找不到 git**　关闭所有终端并重新打开，用 `git --version` 验证。Windows 请检查手动安装图中的 PATH 选项。Mac 请等待命令行工具安装完成。

**脚本下载失败**　可展开对应系统的手动步骤。Ubuntu / Debian 提示没有 `curl` 时，先运行 `sudo apt update && sudo apt install -y curl`。

</details>

[安装包下载](../../releases/latest) · 每月两次自动检查官方更新，有新版本时同步安装包。
