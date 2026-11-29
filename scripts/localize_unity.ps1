# Unity 编辑器中文本地化脚本
# 流程: 编辑器探测(排除 c1 定制版) → 官方 release API → 语言包下载 → 校验 → 部署 po → 写语言偏好
# 用法:
#   powershell -ExecutionPolicy Bypass -File localize_unity.ps1 [-EditorPath <编辑器目录>] [-Language zh-hans|zh-hant|ja|ko] [-SkipRegistry]
# 退出码: 0 成功; 非 0 失败(stderr 有明确原因)

param(
    [string]$EditorPath = "",
    [ValidateSet("zh-hans", "zh-hant", "ja", "ko")]
    [string]$Language = "zh-hans",
    [switch]$SkipRegistry
)

$ErrorActionPreference = "Stop"

function Find-UnityEditor {
    # 探测顺序: 显式参数 → Hub 路径 → Program Files 传统路径 → 自定义根
    $candidates = @()
    if ($EditorPath) { $candidates += $EditorPath }
    foreach ($root in @(
        "C:\Program Files\Unity\Hub\Editor",
        "D:\Program Files\Unity\Hub\Editor",
        "C:\Program Files",
        "D:\Program Files"
    )) {
        if (Test-Path $root) {
            Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $exe = Join-Path $_.FullName "Editor\Unity.exe"
                if (Test-Path $exe) { $candidates += (Split-Path $exe -Parent) }
            }
        }
    }
    # 排除 c1 中国定制版(ProductName/版本串带 c 后缀)与空壳目录
    # 始终保留数组,避免仅有一个结果时 $valid[0] 变成路径首字符
    $valid = @($candidates | ForEach-Object {
        $vi = (Get-Item (Join-Path $_ "Unity.exe") -ErrorAction SilentlyContinue).VersionInfo
        if ($vi -and $vi.ProductVersion -match '^(20\d\d\.\d\.\d+[abfp]\d+)$' -and $vi.ProductName -notmatch 'c\d+$') { $_ }
    } | Select-Object -Unique)
    if (-not $valid) {
        throw "未找到官方 f1 版 Unity 编辑器(已排除 c1 定制版与空目录)。用 -EditorPath 显式指定,或先按 docs/01-install.md 安装官方版。"
    }
    if ($valid.Count -gt 1) {
        Write-Host "发现多个官方编辑器:" -ForegroundColor Yellow
        $valid | ForEach-Object { Write-Host "  $_  [$((Get-Item (Join-Path $_ 'Unity.exe')).VersionInfo.ProductVersion)]" }
        Write-Host "使用第一个(可用 -EditorPath 指定其他)。"
    }
    return $valid[0]
}

$editor = Find-UnityEditor
$productVersion = (Get-Item (Join-Path $editor "Unity.exe")).VersionInfo.ProductVersion

# ============ 阶段 0: 官方版审查 ============
$vi = (Get-Item (Join-Path $editor "Unity.exe")).VersionInfo
if ($vi.ProductName -match 'c\d+$' -or $productVersion -match 'c\d+$') {
    throw "检测到中国定制版($($vi.ProductName))。VRChat/官方工具链要求 f1 国际版,请先按 docs/01-install.md 重装官方版。"
}
Write-Host "[0/5] 版本审查通过: $productVersion(无 c1 后缀)"

# ============ 阶段 1: 查官方 release API ============
Write-Host "[1/5] 查询 Unity 官方 release API: $productVersion"
$rel = Invoke-RestMethod "https://services.api.unity.com/unity/editor/release/v1/releases?version=$productVersion&limit=1" -TimeoutSec 30
if (-not $rel.results) { throw "官方 API 查无此版本 $productVersion" }
$langModule = $rel.results[0].downloads[0].modules | Where-Object { $_.id -eq "language-$Language" }
if (-not $langModule) { throw "官方 API 中版本 $productVersion 无语言模块 language-$Language" }
$poUrl = $langModule.url
$expectedSize = $langModule.downloadSize.value

# integrity 为 md5 的 base64 编码,转 hex 比对
$expectedMd5 = $null
if ($langModule.integrity -and $langModule.integrity -match '^md5-(.+)$') {
    $expectedMd5 = [BitConverter]::ToString([Convert]::FromBase64String($Matches[1])).Replace("-", "").ToLower()
}

# ============ 阶段 2: 下载语言包 ============
$poFile = Join-Path $env:TEMP "unity-$Language-$productVersion.po"
Write-Host "[2/5] 下载语言包: $poUrl"
# new-translate.unity3d.jp 国内直连偶发 SSL 握手失败,自动重试(有代理/TUN 的环境通常重试即成功)
$downloaded = $false
foreach ($attempt in 1..3) {
    try {
        Invoke-WebRequest $poUrl -OutFile $poFile -TimeoutSec 120
        $downloaded = $true; break
    } catch {
        Write-Host "  第 $attempt 次下载失败: $($_.Exception.Message)" -ForegroundColor Yellow
        Start-Sleep 2
    }
}
if (-not $downloaded) { throw "语言包下载失败。检查网络(该 CDN 国内可能需代理走海外出口)。" }

# ============ 阶段 3: 校验 ============
Write-Host "[3/5] 校验语言包"
$size = (Get-Item $poFile).Length
if ($expectedSize -and $size -ne $expectedSize) { throw "文件大小不符: 实际 $size / 官方 $expectedSize" }
$actualMd5 = (Get-FileHash $poFile -Algorithm MD5).Hash.ToLower()
if ($expectedMd5) {
    if ($actualMd5 -ne $expectedMd5) { throw "MD5 不符: 实际 $actualMd5 / 官方 $expectedMd5 —— 文件被篡改或损坏,中止!" }
    Write-Host "  MD5 校验通过: $actualMd5"
} else {
    Write-Host "  官方未提供该模块 integrity,已按大小校验通过($size 字节)"
}
if ((Get-Content $poFile -TotalCount 1 -Encoding UTF8) -notmatch 'msgid') {
    throw "文件不是 gettext po 格式(可能下载到错误页)"
}

# ============ 阶段 4: 部署 ============
$locDir = Join-Path $editor "Data\Localization"
New-Item $locDir -ItemType Directory -Force | Out-Null
$target = Join-Path $locDir "$Language.po"
Copy-Item $poFile $target -Force
Write-Host "[4/5] 已部署: $target($size 字节)"

# ============ 阶段 5: 写编辑器语言偏好(仅 Windows) ============
if (-not $SkipRegistry) {
    Write-Host "[5/5] 写入编辑器语言偏好(kApplicationLanguage = $Language)"
    $reg = "HKCU:\Software\Unity Technologies\Unity Editor 5.x"
    if (-not (Test-Path $reg)) { New-Item $reg -Force | Out-Null }
    Set-ItemProperty -Path $reg -Name "kApplicationLanguage" -Value $Language
    $check = (Get-ItemProperty $reg).kApplicationLanguage
    if ($check -ne $Language) { throw "注册表写入验证失败" }
}

Write-Host ""
Write-Host "===== 完成 =====" -ForegroundColor Green
Write-Host "语言包: $target"
Write-Host "编辑器: $editor($productVersion)"
Write-Host "下次启动 Unity 即为中文;若仍是英文: Edit → Preferences → Languages → 简体中文(Experimental),勾选后重启编辑器。"
