#!/usr/bin/env bash
# 首次安装 Git。保留系统软件源和 Git 身份配置。
main() {
  set -euo pipefail
  die() { echo "[Git] $*" >&2; exit 1; }
  os=$(uname -s)
  if [ "$os" = Darwin ] && ! xcode-select -p >/dev/null 2>&1 &&
     { ! command -v git >/dev/null || [ "$(command -v git)" = /usr/bin/git ]; }; then
    xcode-select --install || die "请按手动步骤安装 Apple 命令行工具"
    echo "请在弹窗中点击「安装」。安装结束后新开终端，运行 git --version 验证。"
    return 0
  fi
  if command -v git >/dev/null; then
    git --version || die "已有 Git 但无法运行，请检查原来的安装"
    echo "Git 已安装，无需重复安装。"
    return 0
  fi
  [ "$os" = Linux ] || die "请按手动步骤安装 Git"
  [ "$(id -u)" -eq 0 ] || die "请按教程使用 sudo bash"
  . /etc/os-release
  case "${ID:-} ${ID_LIKE:-}" in
    *debian*|*ubuntu*)
      apt-get update
      DEBIAN_FRONTEND=noninteractive apt-get install -y git ;;
    *rhel*|*fedora*|*centos*|*rocky*|*almalinux*)
      if command -v dnf >/dev/null; then dnf install -y git; else yum install -y git; fi ;;
    *suse*) zypper --non-interactive install git ;;
    *arch*) pacman -S --noconfirm --needed git ;;
    *alpine*) apk add git ;;
    *) die "暂不支持此发行版，请使用系统自带的软件管理器安装 Git" ;;
  esac
  git --version || die "Git 验证失败，请检查上方错误"
  echo "Git 安装成功！"
}
main "$@"
