# ONI workshop update for item 1963992940 (Super High Wattage Wire)
# Usage: powershell -ExecutionPolicy Bypass -File upload.ps1 -SteamUser <login>
# Steps: build Release -> stage publish/content -> write workshop.vdf
#        -> download steamcmd if missing -> login + update item.

param(
    [Parameter(Mandatory = $true)]
    [string]$SteamUser,
    # New-item mode by default; pass -UpdateOld to update item 1963992940
    [switch]$UpdateOld = $false
)

$ErrorActionPreference = 'Stop'
$PublishDir = $PSScriptRoot
$RepoRoot = Split-Path $PublishDir -Parent
$ContentDir = Join-Path $PublishDir 'content'
$SteamCmdDir = Join-Path $PublishDir 'steamcmd'
$SteamCmdExe = Join-Path $SteamCmdDir 'steamcmd.exe'
$VdfPath = Join-Path $PublishDir 'workshop.vdf'

Write-Host '=== dotnet build (Release) ==='
dotnet build (Join-Path $RepoRoot 'ONI_TONG\ONI_TONG.csproj') -c Release
if ($LASTEXITCODE -ne 0) { throw 'build failed' }

Write-Host '=== staging content ==='
New-Item -ItemType Directory -Force -Path $ContentDir | Out-Null
$OutDir = Join-Path $RepoRoot 'ONI_TONG\bin\Release'
Copy-Item (Join-Path $OutDir 'ONI_TONG.dll'), (Join-Path $OutDir 'ONI_TONG.pdb'), (Join-Path $OutDir 'mod.yaml'), (Join-Path $OutDir 'mod_info.yaml'), (Join-Path $OutDir 'preview.png') -Destination $ContentDir -Force
$AnimDst = Join-Path $ContentDir 'anim'
if (Test-Path $AnimDst) { Remove-Item -Recurse -Force $AnimDst }
Copy-Item (Join-Path $OutDir 'anim') -Destination $AnimDst -Recurse -Force
Get-ChildItem $ContentDir -Recurse | Format-Table Name, Length

$VdfLines = @(
'"workshopitem"'
'{'
'	"appid"		"457140"'
'	"publishedfileid"		"1963992940"'
'	"contentfolder"		"__CONTENT__"'
'	"previewfile"		"__PREVIEW__"'
'	"visibility"		"0"'
'	"title"		"Super High Wattage Wire"'
'	"description"		"Adds a 100kW Super High Wattage Wire and boosts vanilla wire limits. New 100kW wire plus higher vanilla limits."'
'	"changenote"		"v2.0.0: revived for U60 (netstandard2.1 + Harmony 2.4.2), multilingual EN/ZH/JA/KO/RU, insulated-wire support, min build 764961."'
'}'
)
if (-not $UpdateOld) {
    # 閸欐垶鏌婇悧鈺佹惂閿涙艾骞撻幒?publishedfileid閿涘team 娴兼艾鍨庨柊宥嗘煀 ID
    $VdfLines = $VdfLines | Where-Object { $_ -notmatch 'publishedfileid' }
}
$VdfText = ($VdfLines -join "`r`n").Replace('__CONTENT__', $ContentDir.Replace('\', '\\')).Replace('__PREVIEW__', ((Join-Path $ContentDir 'preview.png').Replace('\', '\\')))
[System.IO.File]::WriteAllText($VdfPath, $VdfText, (New-Object System.Text.UTF8Encoding $false))
Write-Host "VDF written: $VdfPath"

if (-not (Test-Path $SteamCmdExe)) {
    Write-Host '=== downloading steamcmd (Valve official) ==='
    New-Item -ItemType Directory -Force -Path $SteamCmdDir | Out-Null
    $Zip = Join-Path $env:TEMP 'steamcmd.zip'
    Invoke-WebRequest -Uri 'https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip' -OutFile $Zip
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($Zip, $SteamCmdDir)
    Remove-Item $Zip -Force
}

Write-Host '=== uploading to workshop (will ask password + guard code) ==='
& $SteamCmdExe +login $SteamUser +workshop_build_item $VdfPath +quit
