# VRChat 工具链(VRC SDK / ALCOM / MCP for Unity)

前置:已安装官方 f1 编辑器(见 [01-install.md](01-install.md))并激活 Personal 许可证(Hub 登录)。

## 一、VRC SDK 3.10.6(2026-11 最新稳定版)

VRChat SDK 已完全 VPM 化,**旧的 `vrchat.com/download/SDK` 直下端点已废弃(404)**。三种获取方式:

### 方式 A:ALCOM(推荐,日常主力)

ALCOM(vrc-get-gui)是社区标准 VPM 包管理器,VCC 的开源替代:

```powershell
winget install anatawa12.ALCOM
```

- ALCOM → Settings/Repositories 添加仓库,创建工程时自动导入 Worlds/Avatars 基础 SDK
- 注意:ALCOM 无法覆盖 VRChat 官方源地址。中国网络下官方源(`packages.vrchat.com`)直连不通时,用方式 B 的镜像

### 方式 B:VRCD 中文镜像(直连可达)

`vcc.vrczh.org` 是 VPM Repos Synchronizer 镜像站(同步 Official + Curated 及 lilToon/Poiyomi/ModularAvatar 等社区包):

1. 官方 VPM 源实际地址:`https://packages.vrchat.com/official` 与 `/curated`
2. 镜像清单:`https://vpm.vrczh.org/vpm/official` 与 `/vpm/curated`
3. 在镜像站包列表页搜索包名,复制"镜像 URL"添加到 ALCOM/VCC

SDK 包的 zip 直链格式(镜像站文件服务器):

```
https://vpm.vrczh.org/files/download/<包名>@<版本>@official.zip?fileId=...
```

通过清单 JSON(`https://vpm.vrczh.org/vpm/official`)查最新版本与完整 URL,直接 `curl/浏览器` 下载即可。

### 方式 C:embedded packages(纯离线/脚本化)

把 SDK zip 解压到工程 `Packages/<包名>/` 目录(含 package.json 的那层),Unity 打开时作为 embedded package 自动加载。`2022.3.22f1` 工程最少需要:

| 包 | 版本 | 说明 |
|---|---|---|
| `com.vrchat.base` | 3.10.6 | 基础(依赖 burst/collections/mathematics/newtonsoft-json 等官方包,UPM 自动解析) |
| `com.vrchat.avatars` | 3.10.6 | 模型上传 |
| `com.vrchat.worlds` | 3.10.6 | 世界上传 |
| `com.vrchat.core.vpm-resolver` | 0.1.29 | VPM 依赖解析器 |

⚠️ **c1 编辑器装的 SDK 一律无效**:VRChat SDK 校验编辑器版本串,`2022.3.22f1c1` 会报版本不匹配。

## 二、工程创建与首次导入

1. Hub → Projects → New(或 ALCOM 创建)→ 选 `2022.3.22f1` → 3D 模板
2. 首次打开会联网解析 UPM 依赖(Unity 官方包源国内一般可达)
3. SDK 导入完成判定:`Window → Package Manager` 里出现 VRChat SDK 各包,Console 无红色错误

## 三、MCP for Unity(让 AI 操控编辑器)

选型结论(2026-11):官方 `com.unity.ai.assistant` **要求 Unity 6+,2022.3 装不上**,且有订阅付费趋势;社区方案选 **CoplayDev/unity-mcp**(16k stars,MIT,支持 2021.3→6.x,50 工具):

1. Unity 侧:Package Manager → Add from git URL:
   ```
   https://github.com/CoplayDev/unity-mcp.git?path=/MCPForUnity#v10.3.0
   ```
   (也可写进工程 `Packages/manifest.json`,打开时自动拉取)
2. MCP 客户端侧(stdio 方式):
   ```json
   { "command": "uvx", "args": ["--from", "mcpforunityserver", "mcp-for-unity", "--transport", "stdio"] }
   ```
   要求 Python 3.10+ 与 [uv](https://docs.astral.sh/uv/);uvx 首次运行自动拉取 PyPI 包
3. 连接:通常自动;不连时 Unity 菜单 `Window → MCP for Unity` 手动桥接
4. 常用工具:`execute_menu_item`(可执行 `VRChat SDK/Show Control Panel` 等任意菜单)、`read_console`、`manage_scene`、`batch_execute`(批量操作性能 10-100x)

## 四、常见坑速查

| 现象 | 处置 |
|---|---|
| VCC/SDK 报版本不匹配 | 编辑器是 c1 或非 22f1,重装官方 f1 |
| `vrchat.com` 相关域名直连超时 | 国内网络对 VRChat Web API 不稳定;SDK 包下载走 VRCD 镜像;游戏内连接不受影响(走游戏服务器) |
| UPM 拉包慢/失败 | 官方包源 `packages.unity.com` 国内可用性波动,重试或配置代理 |
| ALCOM 添加官方源失败 | 同上;改用 vcc.vrczh.org 镜像清单 URL |
| 上传 Avatar 报错 `Non-conservative...` 等奇形怪状 | 先确认编辑器精确版本号 `2022.3.22f1`(`Unity.exe -version`),再查 SDK 版本与依赖完整性 |
