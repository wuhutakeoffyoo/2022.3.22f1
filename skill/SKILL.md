---
name: unity-2022-3-22f1-cn
description: 安装 VRChat 稳定版所需的官方 Unity 2022.3.22f1(f1 国际版)并完成简体中文汉化，附带 Windows 下的 ALCOM 安装与 Unity 编辑器识别。只要用户提到装 Unity、VRChat 编辑器、Unity 汉化、中文界面、c1/f1 版本问题、下载被 302/偷换、或 VRChat 报版本不匹配——即使用户没说"2022.3.22f1"——都应加载本 skill。涵盖:中国 CDN 偷换审查、官方 f1 获取、安装(含静默失败替代方案)、汉化(po 部署 + 注册表)、VRChat 工具链。
---

# Unity 2022.3.22f1 官方版安装与汉化

面向 AI Agent 的执行手册，仅适用于 VRChat 稳定版。请使用 **Unity `2022.3.22f1` 国际版 f1**；`f1c1` 中国定制版会被稳定版 VRChat SDK/VCC 拒绝。

Unity `6000.0.67f1` 对应的 VRChat SDK 已开放公测，不在本指南的安装范围内。试用前请先备份工程，并参阅[官方迁移说明](https://vrc-beta-docs.netlify.app/sdk/upgrade/unity-6000/)。 如果用户明确要试公测，请按官方公测流程操作，不要套用本手册的安装步骤。

## 核心陷阱:中国 CDN 偷梁换柱(先审查,后使用)

`download.unity3d.com` 对中国 IP 返回 302 到 `download.unitychina.cn`,**同一路径下的"同文件名"内容被替换为 `2022.3.22f1c1`**。判定标准:

| 审查项 | 官方 f1 | 被偷换的 c1 |
|---|---|---|
| 文件大小 | 2,812,392,448 B | 2,829,747,392 B |
| Authenticode 签名者 | Unity Technologies SF | 优三缔科技(上海)有限公司 |
| `Unity.exe` ProductName | `2022.3.22f1_887be4894c44` | `Unity 2022.3.22f1c1` |
| MD5(integrity hex) | `4b5bcea63f3de8377e69d127d3ce4c1d` | (不一致即拒收) |

**任何来源下载的安装包,装前装后都必须过 MD5/签名审查。**元数据来源:官方 release API

```
https://services.api.unity.com/unity/editor/release/v1/releases?version=2022.3.22f1&limit=1
```

(`downloads[0].integrity` = md5 base64;`modules` 数组含语言包 `language-zh-hans` 等)

## 流程一:获取官方 f1

目标 URL:`https://download.unity3d.com/download_unity/887be4894c44/Windows64EditorInstaller/UnitySetup64-2022.3.22f1.exe`

按顺序尝试,以下载产物**通过 MD5 校验**为唯一成功标准:

1. **海外出口直下**:让流量经代理/TUN 以非中国源 IP 访问(验证:`curl -sI` 返回 `HTTP 200 + Content-Length: 2812392448` 而非 302)。若代理按 GEOIP 分流失效,需在分流规则中把 `DOMAIN-SUFFIX,unity3d.com` 显式指向代理组(GEOIP,CN 会命中 Akamai 中国边缘 IP 判回直连)
2. **代下服务前缀**:`https://pd.zwc365.com/cfdownload/<官方URL>`——⚠️ 实测部分服务会跟随 302 拿到 c1,**必须 MD5 裁决**
3. **NoUnityCN 站**(https://github.com/DanKE123abc/NoUnityCN):国际版直链检索
4. 大文件用 `scripts/parallel_download.py <URL> <总字节> <输出> 16` 并行分段(单连接常被限速 1MB/s,16 段实测 10-40MB/s);分段不完整会导致哈希失败,重跑续传

## 流程二:安装

```powershell
# 方式 1:官方安装器静默安装(默认路径 C:\Program Files\Unity 2022.3.22f1)
Start-Process -FilePath .\UnitySetup64-2022.3.22f1.exe -ArgumentList '/S' -Verb RunAs -Wait
```

⚠️ **实测坑:NSIS `/S` 静默模式在部分机器整体失效**(创建 0 字节目录即退出,与提权、目标路径无关)。每次静默安装后必须验证 `Unity.exe` 的 ProductVersion 为 `2022.3.22f1_887be4894c44`。

失效时改用 **7z 解压**(文件与安装器装出的逐字节一致):

```bash
7z x UnitySetup64-2022.3.22f1.exe -o"C:\Unity\2022.3.22f1"
```

差异:无卸载注册表项与快捷方式(运行无影响);在 Unity Hub → Installs → **Locate** 中选择解压目录内的 `Editor\Unity.exe`（例如 `C:\Unity\2022.3.22f1\Editor\Unity.exe`），不是目录。

## 流程三:汉化

推荐直接运行本仓库脚本(自动探测编辑器并排除 c1 → 官方 API 查语言模块 → 下载 → MD5 校验 → 部署 → 写注册表):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/localize_unity.ps1
```

如果编辑器解压到了自定义目录且脚本未自动找到它，传入 `-EditorPath 'C:\Unity\2022.3.22f1\Editor'`。此参数填的是 `Unity.exe` 所在目录，与 Hub 的 Locate 不同。

手动等价步骤:

1. 语言包:`https://new-translate.unity3d.jp/v1/live/54/2022.3/zh-hans`(**直接返回 po 文本**,非 zip;2,388,191 字节);部署到 `<编辑器>\Editor\Data\Localization\zh-hans.po`
2. 语言偏好:注册表 `HKCU\Software\Unity Technologies\Unity Editor 5.x` 键 `kApplicationLanguage`(REG_SZ,值 `zh-hans`——BCP-47 小写,不是 `zh-CN`)
3. 重启编辑器即中文;备选 UI 路径:`Edit → Preferences → Languages → Chinese (Simplified)`

## 流程四:安装 ALCOM（Windows，可选）

ALCOM 是 VRChat 项目与 VPM 包管理器，不是 Unity 编辑器，也不用卸载已有的 VCC。完整装机时可在 Unity 汉化后安装；如果用户只要 ALCOM，只执行本节，不重装 Unity。

1. 在 PowerShell 查是否已有 ALCOM。如果已安装且能打开，跳过安装；WinGet 查不到时也先看开始菜单或用户现有的独立版，不要重复安装。

   ```powershell
   winget list --id anatawa12.ALCOM --exact
   winget install --id anatawa12.ALCOM --exact --source winget
   ```

   没有 WinGet、源找不到包或下载失败时，从 [ALCOM 官方下载页](https://vrc-get.anatawa12.com/en/alcom/) 获取 Windows 安装包，选稳定版。不要为了安装 ALCOM 切换到 Unity 6 或预发布版本。
2. 从开始菜单打开 ALCOM，完成首次设置。确认 ALCOM 能打开，并能识别 **Unity `2022.3.22f1` 国际版**。若没识别，先在 Unity Hub 的 Installs 中用 Locate 选择正确的 `Editor\Unity.exe`，再重启 ALCOM 检查；仍找不到就报告具体卡点，不用 `f1c1` 顶替。若没有已安装的 Unity，只报告 ALCOM 安装结果和未验证的编辑器识别。
3. 安装验收到这里结束。不为测试去创建或迁移现有项目、更新 SDK、改 VPM 源或安装 MCP；仅在用户另有要求时继续。

## 流程五:其他 VRChat 工具链（按需）

详见 [VRChat 工具链文档](https://github.com/wuhutakeoffyoo/2022.3.22f1/blob/main/docs/03-vrchat-toolchain.md)。VRC SDK 3.10.6 的 VRCD 镜像与 CoplayDev/unity-mcp 接入都不是 ALCOM 安装的必需步骤。

## 许可证

编辑器无 license 时弹窗只有 Exit——**登录入口在 Unity Hub**(登录 Unity 账号后 Personal 自动激活)。Hub 为 MSIX 包时装在 `C:\Program Files\WindowsApps\UnityTechnologies.UnityHub_*`,启动:

```powershell
Start-Process 'shell:AppsFolder\UnityTechnologies.UnityHub_<PFN>!UnityHub'   # AppId 从 Get-AppxPackageManifest 查
```

## 排障速查

| 现象 | 处置 |
|---|---|
| MD5 不符 | 拿到 c1 或分段不完整;换路线重下/续传,不要安装 |
| `/S` 后目录 0 字节 | NSIS 静默失效,用 7z 解压方案 |
| 找不到 `Unity Hub.exe` | MSIX 版在 WindowsApps,用 shell:AppsFolder 启动 |
| 编辑器弹 License error | 去 Hub 登录,编辑器内无法登录 |
| 汉化后仍英文 | 注册表值需为 `zh-hans`;文件在 `Data\Localization\`;重启编辑器;仍不行走 Preferences UI |
| VRChat SDK 报版本不匹配 | 编辑器是 c1;按流程一重装官方 f1 |
