# Git 原生一键安装（Windows，使用 Git for Windows 官方安装包静默安装）
# 远程执行（以管理员身份打开 PowerShell）: irm https://raw.githubusercontent.com/AM-QAQ/git-install/main/scripts/install.ps1 | iex
# 可选环境变量:
#   $env:GIT_VERSION        指定 Git for Windows 版本标签，如 v2.56.1.windows.2（默认自动获取最新版）
#   $env:GIT_DOWNLOAD_URL   指定安装包下载地址（默认依次尝试华为云镜像、npmmirror 镜像、GitHub 官方）
#   $env:GIT_USER_NAME / $env:GIT_USER_EMAIL  安装后自动写入全局 user.name / user.email（默认不修改）
#   $env:USE_MIRROR = '0'   只使用 GitHub 官方地址下载
& {
  $ErrorActionPreference = 'Stop'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $ProgressPreference = 'SilentlyContinue'

  function Info($m) { Write-Host "[Git] $m" -ForegroundColor Green }
  function Die($m)  { Write-Host "[Git] 错误: $m" -ForegroundColor Red; throw $m }

  $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Die '请以管理员身份打开 PowerShell 后再运行本脚本'
  }

  $arch = $env:PROCESSOR_ARCHITECTURE
  if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
  $fileArch = if ($arch -eq 'ARM64') { 'arm64' } else { '64-bit' }

  # 版本标签形如 v2.56.1.windows.2，文件名形如 Git-2.56.1.2-64-bit.exe
  $tag = $env:GIT_VERSION
  if (-not $tag) {
    try {
      $rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/git-for-windows/git/releases/latest' -UseBasicParsing
      $tag = $rel.tag_name
    } catch { $tag = 'v2.56.1.windows.2' }
  }
  $ver = ($tag -replace '^v', '') -replace '\.windows\.', '.'
  $file = "Git-$ver-$fileArch.exe"

  if ($env:GIT_DOWNLOAD_URL) {
    $urls = @($env:GIT_DOWNLOAD_URL)
  } elseif ($env:USE_MIRROR -eq '0') {
    $urls = @("https://github.com/git-for-windows/git/releases/download/$tag/$file")
  } else {
    $urls = @(
      "https://mirrors.huaweicloud.com/git-for-windows/$tag/$file",
      "https://registry.npmmirror.com/-/binary/git-for-windows/$tag/$file",
      "https://github.com/git-for-windows/git/releases/download/$tag/$file"
    )
  }

  $installer = Join-Path $env:TEMP $file
  $downloaded = (Test-Path $installer) -and ((Get-Item $installer).Length -gt 10MB)
  if (-not $downloaded) {
    foreach ($u in $urls) {
      try {
        Info "下载 $u"
        Invoke-WebRequest -Uri $u -OutFile $installer -UseBasicParsing
        if ((Get-Item $installer).Length -gt 10MB) { $downloaded = $true; break }
      } catch { Write-Host '[Git] 下载失败，尝试下一个地址' -ForegroundColor Yellow }
    }
  }
  if (-not $downloaded) { Die 'Git 安装包下载失败，可设置 $env:GIT_DOWNLOAD_URL 指定其他下载地址' }

  Info '静默安装 Git for Windows（默认选项：PATH 使用推荐的 "Git from the command line and also from 3rd-party software"）'
  $p = Start-Process -FilePath $installer -ArgumentList '/VERYSILENT', '/NORESTART', '/NOCANCEL', '/SP-', '/SUPPRESSMSGBOXES' -Wait -PassThru
  if ($p.ExitCode -ne 0) { Die "Git 安装程序退出码: $($p.ExitCode)" }
  Remove-Item $installer -Force -ErrorAction SilentlyContinue

  # 刷新当前会话 PATH
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  $git = Join-Path $env:ProgramFiles 'Git\cmd\git.exe'
  if (-not (Test-Path $git)) { $git = 'git' }
  & $git --version
  if ($LASTEXITCODE -ne 0) { Die 'git 安装后无法运行' }

  if ($env:GIT_USER_NAME)  { & $git config --global user.name $env:GIT_USER_NAME;  Info "已设置 user.name = $env:GIT_USER_NAME" }
  if ($env:GIT_USER_EMAIL) { & $git config --global user.email $env:GIT_USER_EMAIL; Info "已设置 user.email = $env:GIT_USER_EMAIL" }
  $name  = (& $git config --global user.name)  2>$null
  $email = (& $git config --global user.email) 2>$null

  Write-Host ''
  Write-Host '==================== Git 安装完成 ===================='
  Write-Host "  版本      : $(& $git --version)"
  if ($name)  { Write-Host "  user.name : $name" }  else { Write-Host '  user.name : （未设置）' }
  if ($email) { Write-Host "  user.email: $email" } else { Write-Host '  user.email: （未设置）' }
  Write-Host ''
  Write-Host '  首次使用请新开一个终端（Git Bash / PowerShell / 命令提示符），配置提交身份:'
  Write-Host '    git config --global user.name "你的名字"'
  Write-Host '    git config --global user.email "你的邮箱"'
  Write-Host '======================================================'
}
