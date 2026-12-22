# 首次安装 Git for Windows。GIT_VERSION 可指定官方标签，USE_MIRROR=0 禁用备用下载。
& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  if (Get-Command git.exe -ErrorAction SilentlyContinue) {
    & git.exe --version
    if ($LASTEXITCODE) { throw '已有 Git 但无法运行，请检查原来的安装' }
    Write-Host 'Git 已安装，无需重复安装。'
    return
  }
  if ((Test-Path "$env:ProgramFiles\Git") -or (Test-Path "$env:LOCALAPPDATA\Programs\Git") -or
      (Test-Path 'HKLM:\SOFTWARE\GitForWindows') -or (Test-Path 'HKCU:\SOFTWARE\GitForWindows')) {
    throw '检测到已有 Git，请检查原来的安装和 PATH。'
  }
  $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw '请以管理员身份打开 PowerShell' }
  $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
  $suffix = switch ($arch) {
    'AMD64' { '64-bit' }
    'ARM64' { 'arm64' }
    default { throw '此脚本支持 x64 和 ARM64 系统' }
  }
  $ref = 'latest'
  if ($env:GIT_VERSION) {
    if ($env:GIT_VERSION -notmatch '^v\d+\.\d+\.\d+\.windows\.\d+\z') { throw '请指定 Git for Windows 正式发布标签' }
    $ref = "tags/$env:GIT_VERSION"
  }
  $release = Invoke-RestMethod "https://api.github.com/repos/git-for-windows/git/releases/$ref" -UseBasicParsing
  $assets = @($release.assets | Where-Object { $_.name -like "Git-*-$suffix.exe" })
  if ($assets.Count -ne 1 -or $assets[0].digest -notmatch '^sha256:([a-f0-9]{64})$') { throw '无法确认官方安装包或校验值，请手动安装' }
  $expected = $Matches[1]
  $file = $assets[0].name
  $tag = $release.tag_name
  $urls = @($assets[0].browser_download_url)
  if ($env:USE_MIRROR -ne '0') {
    if ($env:GIT_DOWNLOAD_URL) { $urls += $env:GIT_DOWNLOAD_URL }
    $urls += "https://mirrors.huaweicloud.com/git-for-windows/$tag/$file"
    $urls += "https://registry.npmmirror.com/-/binary/git-for-windows/$tag/$file"
  }
  $installer = Join-Path $env:TEMP ("git-" + [guid]::NewGuid() + '.exe')
  try {
    $ok = $false
    foreach ($url in $urls) {
      Write-Host "正在下载 $url"
      try { Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing -TimeoutSec 300 }
      catch { Write-Warning "下载失败 $url"; continue }
      if ((Get-FileHash $installer -Algorithm SHA256).Hash -ne $expected) { throw '校验失败，已停止安装' }
      if ((Get-AuthenticodeSignature $installer).Status -ne 'Valid') { throw 'Git 安装包签名无效' }
      $ok = $true
      break
    }
    if (-not $ok) { throw '下载失败，请检查网络或手动安装' }
    $proc = Start-Process $installer -ArgumentList '/VERYSILENT','/NORESTART','/NOCANCEL','/SP-','/SUPPRESSMSGBOXES' -Wait -PassThru
    if ($proc.ExitCode) { throw "Git 安装失败，退出码 $($proc.ExitCode)" }
  } finally { Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue }
  $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
  if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { throw '找不到 Git，请检查安装时的 PATH 选项' }
  & git.exe --version
  if ($LASTEXITCODE) { throw 'Git 验证失败' }
  Write-Host 'Git 安装成功！'
}
