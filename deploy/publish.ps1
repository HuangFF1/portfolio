#Requires -Version 5.1
<#
.SYNOPSIS
  把作品集发布到静态托管平台。

.DESCRIPTION
  Gitee Pages 已于 2024 年下线，本脚本提供替代路径。
  默认先构建 dist/site（可部署目录）与 dist/portfolio.html（单文件版）。

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target list
  powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target cloudflare
  powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target github
  powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target server -ServerHost 1.2.3.4 -ServerUser root -RemotePath /var/www/portfolio

.NOTES
  只有 -Target server 需要你已经能 ssh 登录那台机器；
  其余平台的首次登录会在浏览器里弹授权，授权一次后凭据留在本机。
#>
[CmdletBinding()]
param(
  [ValidateSet('list', 'github', 'cloudflare', 'netlify', 'vercel', 'server')]
  [string]$Target = 'list',

  [string]$ServerHost,
  [string]$ServerUser = 'root',
  [string]$RemotePath = '/var/www/portfolio',

  [string]$GithubUser,
  [switch]$SkipBuild,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$site = Join-Path $root 'dist\site'
$single = Join-Path $root 'dist\portfolio.html'

function Show-Menu {
  @'
作品集发布选项（Gitee Pages 已于 2024 年下线，以下是现行可用路径）

  -Target github      GitHub Pages      免费 · 自动部署 · 有 username.github.io 域名 · 国内访问偏慢
  -Target cloudflare  Cloudflare Pages  免费 · 直传目录 · project.pages.dev · 国内一般可访问
  -Target netlify     Netlify           免费 100GB/月 · 直传目录 · xxx.netlify.app
  -Target vercel      Vercel            免费 Hobby · 直传目录 · xxx.vercel.app
  -Target server      自有服务器        需要一台能 ssh 的机器 + nginx（附件: deploy/nginx-portfolio.conf）

本地产物（不依赖任何平台，可直接发给别人）：
  dist/portfolio.html   全内联单文件，双击即开
  dist/site/            可部署目录（index.html + assets + data）

先构建一次：
  node tools/build-standalone.mjs
'@ | Write-Host
}

function Invoke-Build {
  if ($SkipBuild -and (Test-Path $site)) { return }
  Write-Host '→ 构建 dist ...' -ForegroundColor Cyan
  Push-Location $root
  try { & node 'tools\build-standalone.mjs' } finally { Pop-Location }
  if (-not (Test-Path $site)) { throw '构建失败：dist/site 不存在' }
}

function Get-GitHubUser {
  $saved = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $out = & ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=10 -T git@github.com 2>&1 | Out-String
  } finally { $ErrorActionPreference = $saved }
  if ($out -match 'Hi ([^!]+)!') { return $Matches[1] }
  return $null
}

switch ($Target) {
  'list' { Show-Menu; break }

  'github' {
    Invoke-Build
    if (-not $GithubUser) { $GithubUser = Get-GitHubUser }
    if (-not $GithubUser) {
      Write-Host ''
      Write-Host 'GitHub 上还没认这把 SSH 公钥。三步：' -ForegroundColor Yellow
      Write-Host '  1) 注册/登录 https://github.com'
      Write-Host '  2) Settings → SSH and GPG keys → New SSH key，粘贴下面这行：'
      Write-Host ('     ' + (Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub")) -ForegroundColor Green
      Write-Host '  3) 新建仓库 portfolio（不要勾 README / .gitignore），然后重跑本命令'
      break
    }
    $remoteUrl = "git@github.com:$GithubUser/portfolio.git"
    Write-Host "→ GitHub 用户: $GithubUser" -ForegroundColor Cyan
    Push-Location $root
    try {
      $exists = (& git remote) -contains 'github'
      if ($exists) { & git remote set-url github $remoteUrl } else { & git remote add github $remoteUrl }
      Write-Host "  推送 main → $remoteUrl"
      if ($DryRun) { Write-Host "  [dry-run] git push -u github main" }
      else { & git push -u github main }
    } finally { Pop-Location }
    Write-Host ''
    Write-Host '最后一步（网页）：仓库 Settings → Pages → Source: Deploy from a branch → main / (root) → Save' -ForegroundColor Green
    Write-Host "地址：https://$GithubUser.github.io/portfolio/"
    break
  }

  'cloudflare' {
    Invoke-Build
    $args = @('--yes', 'wrangler@latest', 'pages', 'deploy', $site, '--project-name', 'portfolio', '--commit-dirty=true')
    Write-Host '→ Cloudflare Pages（首次会打开浏览器授权）' -ForegroundColor Cyan
    if ($DryRun) { Write-Host ('  [dry-run] npx ' + ($args -join ' ')) }
    else {
      Push-Location $root
      try { & npx @args } finally { Pop-Location }
    }
    Write-Host '地址形如 https://portfolio.pages.dev（项目名被占时 wrangler 会给别的后缀）'
    break
  }

  'netlify' {
    Invoke-Build
    $args = @('--yes', 'netlify-cli@latest', 'deploy', '--dir', $site, '--prod')
    Write-Host '→ Netlify（首次会打开浏览器授权）' -ForegroundColor Cyan
    if ($DryRun) { Write-Host ('  [dry-run] npx ' + ($args -join ' ')) }
    else {
      Push-Location $root
      try { & npx @args } finally { Pop-Location }
    }
    Write-Host '地址形如 https://xxxx.netlify.app'
    break
  }

  'vercel' {
    Invoke-Build
    $args = @('--yes', 'vercel@latest', 'deploy', $site, '--prod', '--yes')
    Write-Host '→ Vercel（首次会打开浏览器授权）' -ForegroundColor Cyan
    if ($DryRun) { Write-Host ('  [dry-run] npx ' + ($args -join ' ')) }
    else {
      Push-Location $root
      try { & npx @args } finally { Pop-Location }
    }
    Write-Host '地址形如 https://portfolio-xxxx.vercel.app'
    break
  }

  'server' {
    if (-not $ServerHost) { throw '需要 -ServerHost，例如 -ServerHost 1.2.3.4 -ServerUser root -RemotePath /var/www/portfolio' }
    Invoke-Build
    $dest = "$ServerUser@${ServerHost}:$RemotePath"
    Write-Host "→ 上传 dist/site → $dest" -ForegroundColor Cyan
    if ($DryRun) {
      Write-Host "  [dry-run] ssh ${ServerUser}@${ServerHost} `"mkdir -p $RemotePath`""
      Write-Host "  [dry-run] scp -r $site\* $dest"
    } else {
      $saved = $ErrorActionPreference
      $ErrorActionPreference = 'Continue'
      & ssh "$ServerUser@$ServerHost" "mkdir -p $RemotePath"
      $code = $LASTEXITCODE
      $ErrorActionPreference = $saved
      if ($code -ne 0) { throw 'ssh 连接失败，先确认能免密登录' }
      & scp -r "$site\*" $dest
    }
    Write-Host ''
    Write-Host 'nginx 配置参考 deploy/nginx-portfolio.conf，放到 /etc/nginx/conf.d/ 后 `nginx -t && systemctl reload nginx`'
    break
  }
}
