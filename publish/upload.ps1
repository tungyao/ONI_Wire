# ONI 工坊更新包（物品 1963992940：Super High Wattage Wire）
#
# 用法（Windows PowerShell）：
#   .\upload.ps1 -SteamUser 你的Steam登录名
#
# 流程：Release 编译 -> 组装 publish/content -> 写 workshop.vdf
#       ->（缺 steamcmd 则自动下载）-> 登录并更新工坊物品。
# Steam 会提示输入密码和令牌验证码，登录的是拥有该物品的账号。

param(
    [Parameter(Mandatory = $true)]
    [string]$SteamUser
)

$ErrorActionPreference = 'Stop'
$PublishDir = $PSScriptRoot
$RepoRoot = Split-Path $PublishDir -Parent
$ContentDir = Join-Path $PublishDir 'content'
$SteamCmdDir = Join-Path $PublishDir 'steamcmd'
$SteamCmdExe = Join-Path $SteamCmdDir 'steamcmd.exe'
$VdfPath = Join-Path $PublishDir 'workshop.vdf'

# 1. 编译
Write-Host '=== dotnet build (Release) ==='
dotnet build (Join-Path $RepoRoot 'ONI_TONG\ONI_TONG.csproj') -c Release
if ($LASTEXITCODE -ne 0) { throw 'build failed' }

# 2. 组装上传目录（只放工坊需要的东西）
Write-Host '=== staging content ==='
New-Item -ItemType Directory -Force -Path $ContentDir | Out-Null
$OutDir = Join-Path $RepoRoot 'ONI_TONG\bin\Release'
Copy-Item (Join-Path $OutDir 'ONI_TONG.dll'), (Join-Path $OutDir 'ONI_TONG.pdb'), (Join-Path $OutDir 'mod.yaml'), (Join-Path $OutDir 'mod_info.yaml'), (Join-Path $OutDir 'preview.png') -Destination $ContentDir -Force
$AnimDst = Join-Path $ContentDir 'anim'
if (Test-Path $AnimDst) { Remove-Item -Recurse -Force $AnimDst }
Copy-Item (Join-Path $OutDir 'anim') -Destination $AnimDst -Recurse -Force
Get-ChildItem $ContentDir -Recurse | Format-Table Name, Length

# 3. 写 VDF（publishedfileid 存在 = 更新旧物品，不会新建）
$Vdf = @'
"workshopitem"
{
	"appid"		"457140"
	"publishedfileid"		"1963992940"
	"contentfolder"		"__CONTENT__"
	"previewfile"		"__PREVIEW__"
	"visibility"		"0"
	"title"		"Super High Wattage Wire"
	"description"		"Adds a 100kW Super High Wattage Wire (unlocked in Advanced Power Regulation) and boosts vanilla wire limits. 新增100kW超级高压电线（高级电力调节解锁），并提升原版电线上限。"
	"changenote"		"v2.0.0: revived for U60 (netstandard2.1 + Harmony 2.4.2), multilingual EN/ZH/JA/KO/RU, insulated-wire support, min build 764961."
}
'@
$Vdf = $Vdf.Replace('__CONTENT__', $ContentDir).Replace('__PREVIEW__', (Join-Path $ContentDir 'preview.png'))
[System.IO.File]::WriteAllText($VdfPath, $Vdf, (New-Object System.Text.UTF8Encoding $false))
Write-Host "VDF written: $VdfPath"

# 4. steamcmd（没有就从 Valve 官方下载）
if (-not (Test-Path $SteamCmdExe)) {
    Write-Host '=== downloading steamcmd (Valve official) ==='
    New-Item -ItemType Directory -Force -Path $SteamCmdDir | Out-Null
    $Zip = Join-Path $env:TEMP 'steamcmd.zip'
    Invoke-WebRequest -Uri 'https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip' -OutFile $Zip
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($Zip, $SteamCmdDir)
    Remove-Item $Zip -Force
}

# 5. 上传（会提示密码 + Steam 令牌；建议先退出 Steam 客户端避免登录冲突）
Write-Host '=== uploading to workshop (will ask password + guard code) ==='
& $SteamCmdExe +login $SteamUser +workshop_build_item $VdfPath +quit
