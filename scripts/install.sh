#!/usr/bin/env bash
# Git 原生一键安装（Linux / macOS）
# Linux : curl -fsSL https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.sh | sudo bash
# macOS : curl -fsSL https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.sh | bash
# 可选环境变量:
#   GIT_USER_NAME / GIT_USER_EMAIL  安装后自动写入全局 user.name / user.email（默认不修改）
#   USE_MIRROR=0                    关闭国内镜像加速（默认开启，macOS 使用清华 TUNA Homebrew 镜像）
main() {
  set -euo pipefail

  USE_MIRROR="${USE_MIRROR:-1}"

  info() { printf '\033[1;32m[Git]\033[0m %s\n' "$*"; }
  die()  { printf '\033[1;31m[Git] 错误:\033[0m %s\n' "$*" >&2; exit 1; }

  install_linux() {
    local sudo_cmd=""
    if [ "$(id -u)" -ne 0 ]; then
      command -v sudo >/dev/null 2>&1 || die "请使用 root 运行，或先安装 sudo"
      sudo_cmd="sudo"
    fi
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-} ${ID_LIKE:-}" in
      *debian*|*ubuntu*)
        if [ "$USE_MIRROR" = "1" ]; then
          info "将 Ubuntu/Debian 软件源切换为清华 TUNA 镜像"
          $sudo_cmd sed -i -E 's@(https?://)([a-zA-Z0-9.-]*\.)?(archive|security|ports)\.ubuntu\.com@\1mirrors.tuna.tsinghua.edu.cn@g; s@(https?://)deb\.debian\.org@\1mirrors.tuna.tsinghua.edu.cn@g; s@(https?://)security\.debian\.org@\1mirrors.tuna.tsinghua.edu.cn@g' /etc/apt/sources.list 2>/dev/null || true
          $sudo_cmd find /etc/apt/sources.list.d -maxdepth 1 -type f \( -name '*.list' -o -name '*.sources' \) -exec sed -i -E 's@(https?://)([a-zA-Z0-9.-]*\.)?(archive|security|ports)\.ubuntu\.com@\1mirrors.tuna.tsinghua.edu.cn@g; s@(https?://)deb\.debian\.org@\1mirrors.tuna.tsinghua.edu.cn@g; s@(https?://)security\.debian\.org@\1mirrors.tuna.tsinghua.edu.cn@g' {} + 2>/dev/null || true
        fi
        info "安装 git"
        $sudo_cmd apt-get update
        $sudo_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y git
        ;;
      *rhel*|*fedora*|*centos*|*rocky*|*almalinux*)
        info "安装 git"
        if command -v dnf >/dev/null 2>&1; then $sudo_cmd dnf install -y git; else $sudo_cmd yum install -y git; fi
        ;;
      *suse*)
        info "安装 git"
        $sudo_cmd zypper --non-interactive install git
        ;;
      *arch*)
        info "安装 git"
        $sudo_cmd pacman -Sy --noconfirm --needed git
        ;;
      *alpine*)
        info "安装 git"
        $sudo_cmd apk add git
        ;;
      *)
        die "暂不支持的 Linux 发行版: ${ID:-unknown}（支持 Ubuntu / Debian / RHEL 系 / SUSE / Arch / Alpine）"
        ;;
    esac
  }

  install_macos() {
    [ "$(id -u)" -ne 0 ] || die "macOS 请不要用 sudo 运行本脚本"
    if [ "$USE_MIRROR" = "1" ]; then
      export HOMEBREW_API_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api"
      export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"
      export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git"
      export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git"
      export HOMEBREW_PIP_INDEX_URL="https://pypi.tuna.tsinghua.edu.cn/simple"
    fi
    export HOMEBREW_NO_AUTO_UPDATE=1
    export NONINTERACTIVE=1

    if [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ] && ! command -v brew >/dev/null 2>&1; then
      info "安装 Homebrew"
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/null
    fi
    if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then eval "$(/usr/local/bin/brew shellenv)"; fi
    command -v brew >/dev/null 2>&1 || die "Homebrew 安装失败"

    info "安装 git（Homebrew）"
    brew install git
    local prefix
    prefix="$(brew --prefix)"
    if ! grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
      printf 'eval "$(%s/bin/brew shellenv)"\n' "$prefix" >> "$HOME/.zprofile"
    fi
    hash -r 2>/dev/null || true
  }

  case "$(uname -s)" in
    Linux)  install_linux ;;
    Darwin) install_macos ;;
    *) die "不支持的系统: $(uname -s)（Windows 请使用 scripts/install.ps1）" ;;
  esac

  command -v git >/dev/null 2>&1 || die "git 安装后未找到，请检查上面的输出"
  git --version

  if [ -n "${GIT_USER_NAME:-}" ]; then git config --global user.name "$GIT_USER_NAME"; info "已设置 user.name = $GIT_USER_NAME"; fi
  if [ -n "${GIT_USER_EMAIL:-}" ]; then git config --global user.email "$GIT_USER_EMAIL"; info "已设置 user.email = $GIT_USER_EMAIL"; fi

  local name email
  name="$(git config --global user.name || true)"
  email="$(git config --global user.email || true)"

  cat <<EOF

==================== Git 安装完成 ====================
  版本      : $(git --version)
  user.name : ${name:-（未设置）}
  user.email: ${email:-（未设置）}

  首次使用请配置提交身份（新开一个终端）:
    git config --global user.name "你的名字"
    git config --global user.email "你的邮箱"
======================================================
EOF
}
main "$@"
