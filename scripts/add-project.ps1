# 交互式往 data/projects.js 追加一条项目
# 用法：pwsh -File scripts/add-project.ps1
# 或：  pwsh -File scripts/add-project.ps1 -Name "X" -Tagline "Y" -Stack "A","B" -Private

[CmdletBinding()]
param(
  [string]$Name,
  [string]$Tagline,
  [string]$Summary,
  [string[]]$Stack,
  [string[]]$Tags,
  [int]$Year,
  [string]$Cover,
  [string]$Repo,
  [string]$Note,
  [switch]$Private,
  [string]$DataFile
)

$ErrorActionPreference = 'Stop'
if (-not $DataFile) { $DataFile = Join-Path (Split-Path $PSScriptRoot -Parent) 'data\projects.js' }
if (-not (Test-Path $DataFile)) { throw "找不到数据文件：$DataFile" }

function Ask([string]$label, [string]$default) {
  $hint = if ($default) { " [$default]" } else { '' }
  $v = Read-Host "$label$hint"
  if ([string]::IsNullOrWhiteSpace($v)) { return $default }
  return $v.Trim()
}

function SplitList([string]$s) {
  if (-not $s) { return @() }
  return @($s -split '[,，、]' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

# ---------- 采集 ----------
if (-not $Name)     { $Name = Ask '项目名' '' }
if (-not $Name)     { throw '项目名不能为空' }
if (-not $Tagline)  { $Tagline = Ask '一句话简介（卡片上显示）' '' }
if (-not $Summary)  { $Summary = Ask '详细描述（可回车跳过）' '' }
if (-not $Stack)    { $Stack = SplitList (Ask '技术栈，逗号分隔' '') }
if (-not $Tags)     { $Tags = SplitList (Ask '标签，逗号分隔' '其他') }
if (-not $Year)     { $Year = [int](Ask '年份' ([string](Get-Date).Year)) }
if (-not $Cover)    { $Cover = Ask '封面路径' 'assets/covers/placeholder.svg' }
if (-not $Repo)     { $Repo = Ask '仓库地址（可回车跳过）' '' }
if (-not $Note)     { $Note = Ask '备注（显示在详情按钮旁，可跳过）' '' }
if (-not $PSBoundParameters.ContainsKey('Private')) {
  $ans = Ask '私有仓库？Y/n' 'Y'
  $Private = -not ($ans -match '^(n|no|否|公开)$')
}

# -File 方式调用时，数组参数会被当成一个字符串传进来，这里兼容 "A,B"
if ($Stack -and $Stack.Count -eq 1 -and $Stack[0] -match '[,，、]') { $Stack = SplitList $Stack[0] }
if ($Tags -and $Tags.Count -eq 1 -and $Tags[0] -match '[,，、]') { $Tags = SplitList $Tags[0] }

# ---------- 生成条目 ----------
$stamp = Get-Date -Format 'yyyyMMddHHmmss'
$slug  = ($Name.ToLower() -replace '[^\p{L}\p{N}]+', '-' ).Trim('-')
if (-not $slug -or $slug -notmatch '[a-z0-9]') { $slug = 'project' }
$id = "$slug-$stamp"

$q = { param($s) '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"' }
$arr = { param($list) if (-not $list -or $list.Count -eq 0) { '[]' } else { '[ ' + (($list | ForEach-Object { & $q $_ }) -join ', ') + ' ]' } }

$hl = @('一句话说清这个项目解决了什么问题', '说明一个关键设计决策，以及为什么这样做', '给出结果或数字，比如耗时从 X 降到 Y')

$lines = @()
$lines += '    {'
$lines += ('      id: '        + (& $q $id) + ',')
$lines += ('      name: '      + (& $q $Name) + ',')
$lines += ('      tagline: '   + (& $q $Tagline) + ',')
$lines += ('      summary: '   + (& $q $Summary) + ',')
$lines += ('      tags: '      + (& $arr $Tags) + ',')
$lines += ('      stack: '     + (& $arr $Stack) + ',')
$lines += ('      private: '   + ($(if ($Private) { 'true' } else { 'false' })) + ',')
$lines += ('      year: '      + $Year + ',')
$lines += ('      status: "开发中",')
$lines += ('      cover: '     + (& $q $Cover) + ',')
if ($Repo) { $lines += ('      repo: ' + (& $q $Repo) + ',') }
$lines += '      metrics: [],'
$lines += ('      highlights: ' + (& $arr $hl) + ',')
if ($Note) { $lines += ('      note: ' + (& $q $Note) + ',') }
$lines += '    },'

$block = ($lines -join "`r`n")

# ---------- 插入 ----------
$text = [System.IO.File]::ReadAllText($DataFile)
$m = [regex]::Match($text, 'projects\s*:\s*\[')
if (-not $m.Success) { throw '数据文件里找不到 projects: [，请检查文件结构' }
$idx = $m.Index + $m.Length
$newText = $text.Insert($idx, "`r`n" + $block)
[System.IO.File]::WriteAllText($DataFile, $newText, (New-Object System.Text.UTF8Encoding($false)))

# ---------- 自检 ----------
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$ok = $false
if (Get-Command node -ErrorAction SilentlyContinue) {
  & node --check $DataFile 2>&1 | Out-Null
  $ok = ($LASTEXITCODE -eq 0)
}
$ErrorActionPreference = $prevEap

Write-Host ''
Write-Host "已写入：$DataFile" -ForegroundColor Green
Write-Host "项目 id：$id"
if ($ok) { Write-Host '语法检查通过 ✓' -ForegroundColor Green }
else     { Write-Host '语法检查失败，请手动检查刚插入的条目' -ForegroundColor Yellow }
Write-Host ''
Write-Host '下一步：'
Write-Host '  1) 打开 index.html 确认卡片显示'
Write-Host '  2) 在 README.md 的项目表里补一行'
Write-Host '  3) git add . ; git commit -m "update: 新增项目" ; git push'
