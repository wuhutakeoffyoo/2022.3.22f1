# 安装官方版 Unity 2022.3.22f1(含中国 CDN 审查)

全流程:**版本审查 → 官方 f1 获取 → 安装 → Hub 与许可证**。

## 一、为什么必须审查下载源

Unity 的官方下载域名 `download.unity3d.com` 对中国大陆 IP 返回 **302 重定向**:

```
https://download.unity3d.com/download_unity/887be4894c44/...
  → 302 → https://download.unitychina.cn/download_unity/887be4894c44/...
```

`download.unitychina.cn`(后端为阿里云 OSS)**在同一路径下放置的是 `2022.3.22f1c1` 中国定制构建**,文件名不变但内容被替换。实测证据:

| 审查项 | 官方 f1 | 中国 CDN 实际返回 |
|---|---|---|
| 文件大小 | **2,812,392,448** B(官方 release API 标称) | 2,829,747,392 B(差 17MB) |
| Authenticode 签名者 | **Unity Technologies SF**(旧金山) | 优三缔科技(上海)有限公司 |
| 安装后 `Unity.exe` ProductName | `2022.3.22f1_887be4894c44` | `Unity 2022.3.22f1c1` |
| VRChat SDK / VCC | 接受 | **拒绝**(要求精确 f1) |

**金标准**:官方 release API 对主安装包提供 `integrity` 字段(md5 的 base64 编码)。下载后逐字节比对:

```powershell
# 查官方元数据(URL / 大小 / integrity / 语言模块)
Invoke-RestMethod "https://services.api.unity.com/unity/editor/release/v1/releases?version=2022.3.22f1&limit=1"
# 2022.3.22f1 官方 integrity → MD5 hex = 4b5bcea63f3de8377e69d127d3ce4c1d
Get-FileHash .\UnitySetup64-2022.3.22f1.exe -Algorithm MD5
```

安装完成后二次复核:`(Get-Item <Editor>\Unity.exe).VersionInfo.ProductName` 必须是 `2022.3.22f1_887be4894c44`。

## 二、获取官方 f1(三条路线)

目标 URL(官方 API 返回的原版地址):

```
https://download.unity3d.com/download_unity/887be4894c44/Windows64EditorInstaller/UnitySetup64-2022.3.22f1.exe
```

### 路线 A:让请求从海外出口发出(推荐)

只要连接到 `download.unity3d.com` 的源 IP 不在中国,CDN 就不会 302,直接返回官方文件。可用任一既有代理(系统代理 / TUN 全局模式 / 浏览器代理),**前提是代理规则没有把 unity3d.com 判为直连**——如果你的分流规则表(如 mihomo 的 rules)里有 GEOIP,CN 兜底,会命中 Akamai 中国边缘 IP 而失效。需要在规则中显式加 `DOMAIN-SUFFIX,unity3d.com → 代理组`,位置放在 GEOIP/CN 规则之前。

验证是否绕过成功:

```bash
curl -sI https://download.unity3d.com/download_unity/887be4894c44/Windows64EditorInstaller/UnitySetup64-2022.3.22f1.exe
# 成功:HTTP 200 + Content-Length: 2812392448(不再是 302)
```

### 路线 B:公共代下服务前缀(无代理时)

海外服务器代取文件,命令行在任何 URL 前加前缀即可:

```
https://pd.zwc365.com/cfdownload/<完整官方 URL>
```

⚠️ 注意:部分代下服务会**跟随 302 重定向**,拿到的仍是 c1。**无论走哪条路线,下载完成后必须做 MD5 校验**(见上节金标准)。实测该服务对 unity3d.com 的转发曾返回 c1,所以 MD5 是唯一可信裁决。

### 路线 C:NoUnityCN 检索站

<https://github.com/DanKE123abc/NoUnityCN>(官方公开接口的检索服务,不含修改文件)提供国际版直链与 Hub 安装方式,海外网络下直用;国内网络同样受 302 影响,校验要求不变。

### 多线程加速(2.8GB 大文件)

单连接常被限速在 ~1MB/s。Akamai 支持 Range 请求,可开 16 段并行(`scripts/parallel_download.py`),实测可达 10~40MB/s。**分段下载完成后必须合并并校验 MD5**——任何一段不完整都会导致哈希失败,用脚本的断点续传补齐再合并。

## 三、安装

### 方式 1:官方安装器(默认路径)

```powershell
# 静默安装(部分环境 /S 会静默失败,装完务必验证目录非空)
Start-Process -FilePath .\UnitySetup64-2022.3.22f1.exe -ArgumentList '/S' -Verb RunAs -Wait
# 默认安装到: C:\Program Files\Unity 2022.3.22f1\Editor\Unity.exe(传统命名,不是 Hub 风格路径)
```

⚠️ **实测坑**:`/S` 静默模式在某些机器上整体失效(创建空目录后退出,无论是否带 `-Verb RunAs`、无论装到 Program Files 还是 `/D=` 自定义路径)。每次静默安装后必须验证:

```powershell
(Get-Item 'C:\Program Files\Unity 2022.3.22f1\Editor\Unity.exe').VersionInfo.ProductVersion
# 期望: 2022.3.22f1_887be4894c44
```

### 方式 2:7-Zip 直接解压(静默失败时的可靠替代)

Unity 的 NSIS 安装包可用 7-Zip 直接解出完整编辑器,文件与安装器装出的**逐字节一致**(解压后 `Unity.exe` 哈希、版本信息相同):

```bash
7z x UnitySetup64-2022.3.22f1.exe -o"C:\Unity\2022.3.22f1"
# 产物: Editor\Unity.exe 等(约 4GB),无需管理员权限
```

差异:7z 方式不写卸载注册表项、不创建开始菜单快捷方式——对运行无影响,编辑器可直接启动。缺点:Unity Hub 的 Installs 列表不会自动出现该编辑器,需手动 **Locate**，选择解压目录内的 `Editor\Unity.exe`。

### 安装后验证

```powershell
(Get-Item '<编辑器>\Editor\Unity.exe').VersionInfo.ProductName   # 无 c1 后缀
& '<编辑器>\Editor\Unity.exe' -version                            # 输出 2022.3.22f1
```

## 四、Unity Hub 与许可证

- **Hub 本体**:winget 装的是 MSIX 包(`winget install Unity.UnityHub`),装在 `C:\Program Files\WindowsApps\UnityTechnologies.UnityHub_*`,传统目录里找不到 `Unity Hub.exe` 是正常的。启动用开始菜单,或:
  ```powershell
  Start-Process 'shell:AppsFolder\UnityTechnologies.UnityHub_2vrhnee42bhxm!UnityHub'
  ```
  (AppId 从 `Get-AppxPackageManifest (Get-AppxPackage *UnityHub*)` 查询,MSIX 包的 Id 是 `UnityHub` 而非 `App`)
- **注册编辑器**:Hub → Installs → **Locate**，在文件对话框中选择 `Editor\Unity.exe`（例如 `C:\Unity\2022.3.22f1\Editor\Unity.exe`）
- **许可证(必须人工登录)**:无 license 时编辑器弹窗只有 Exit,登录入口在 Hub。登录 Unity 账号后 Personal 许可证自动激活
- **识别陷阱**:Hub 可能扫描到失败安装留下的空目录;另外机器上如装有 `Unity 2022.3.22f1c1`(中国定制版),Locate 时注意选择国际版 f1 的 `Unity.exe`

## 五、常见问题

| 现象 | 原因与处置 |
|---|---|
| 下载器报 302 / 文件大小 2,829,747,392 | 拿到了 c1。换路线 A(海外出口)重下,或对代下产物严格 MD5 校验 |
| `/S` 装完目录为空 | NSIS 静默失效,改用方式 2(7z 解压) |
| Hub 打不开、找不到安装位置 | MSIX 版在 WindowsApps,见上节启动方式;或改用 Hub 安装器的 GUI 安装 |
| `new-translate.unity3d.jp` SSL 握手失败 | 语言包 CDN 国内直连偶发,重试或走代理(汉化见 [02-localize.md](02-localize.md)) |
