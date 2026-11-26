# Unity 2022.3.22f1 安装与汉化(VRChat 工具链)

本指南适用于 VRChat 稳定版，使用 **Unity `2022.3.22f1`（国际版 f1）**。本仓库是一套从零开始的完整流程:获取**官方原版**安装包 → 安装 → 简体中文汉化 → VRChat 工具链(VRC SDK / ALCOM / MCP for Unity)。

Unity `6000.0.67f1` 对应的 VRChat SDK 已开放公测，不在本指南的安装范围内。试用前请先备份工程，并参阅[官方迁移说明](https://vrc-beta-docs.netlify.app/sdk/upgrade/unity-6000/)。

> 🇨🇳 中国网络环境特别适配:官方 CDN 会对中国 IP 返回 302 重定向,把 `2022.3.22f1` **偷梁换柱**为 `2022.3.22f1c1` 定制版(签名者是"优三缔科技(上海)",不是 Unity Technologies SF)。VRChat SDK / VCC 会拒绝 c1 版本。本仓库的流程已实测绕过。

## 文档导航

| 文档 | 内容 |
|---|---|
| [docs/01-install.md](docs/01-install.md) | 版本审查方法、官方 f1 获取(302 绕过)、静默安装的坑与 7z 解压方案、Unity Hub 安装 |
| [docs/02-localize.md](docs/02-localize.md) | 手动汉化步骤 + 一键自动化脚本(`scripts/localize_unity.ps1`)、注册表语言键 |
| [docs/03-vrchat-toolchain.md](docs/03-vrchat-toolchain.md) | VRC SDK 3.10.6 获取(中国镜像)、vpm-resolver、ALCOM、MCP for Unity 接入 |
| [skill/SKILL.md](skill/SKILL.md) | AI Agent 可执行版(Claude Code / ZCode 等,复制到 `.agents/skills/` 即用) |

## 快速开始

```powershell
# 1. 安装官方版(见 docs/01-install.md,含 c1 审查)
# 2. 一键汉化(自动探测编辑器、下载语言包、MD5 校验、部署、写语言偏好)
powershell -ExecutionPolicy Bypass -File scripts/localize_unity.ps1
# 3. VRChat 工具链(见 docs/03-vrchat-toolchain.md)
```

## 实测关键结论(2026-11)

- `download.unity3d.com` 对中国 IP 302 到 `download.unitychina.cn`,同一路径返回 **f1c1 定制构建**(大小 2,829,747,392 B),而官方 f1 为 **2,812,392,448 B**——以官方 release API 的 `integrity`(MD5 `4b5bcea63f3de8377e69d127d3ce4c1d`)做金标准校验
- NSIS 安装器 `/S` 静默模式在部分环境**整体失效**(目录 0 字节):用 `7z x` 直接解压安装包即可,文件与安装器装出的完全一致
- 编辑器语言偏好可注册表预设:`HKCU\Software\Unity Technologies\Unity Editor 5.x` 键 `kApplicationLanguage`(REG_SZ,值 `zh-hans`,BCP-47 小写)
- 语言包 CDN(`new-translate.unity3d.jp`)国内直连偶发 SSL 失败,重试或走代理即可

## 许可证

Unity Personal 免费许可证需要登录 Unity 账号(Hub 或编辑器内置登录),登录入口在 **Unity Hub**,不在编辑器弹窗。仓库内容(文档与脚本)按需自取。
