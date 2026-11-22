# Unity 编辑器简体中文汉化

两种方式:**一键脚本**(推荐)或**手动步骤**。汉化只影响编辑器界面,不影响项目资产,可随时回退。

## 方式一:一键脚本 `scripts/localize_unity.ps1`

自动完成:编辑器探测(排除 c1 定制版)→ 官方 release API 查语言模块 → 下载 → 大小/MD5/格式三重校验 → 部署 → 写注册表语言偏好。

```powershell
powershell -ExecutionPolicy Bypass -File scripts/localize_unity.ps1                     # 默认 zh-hans,自动探测编辑器
powershell -ExecutionPolicy Bypass -File scripts/localize_unity.ps1 -EditorPath "C:\Program Files\Unity 2022.3.22f1\Editor"
powershell -ExecutionPolicy Bypass -File scripts/localize_unity.ps1 -Language zh-hant   # 繁体 / ja / ko
powershell -ExecutionPolicy Bypass -File scripts/localize_unity.ps1 -SkipRegistry      # 只部署 po,不动注册表
```

脚本要点:

- **c1 防护**:探测阶段即排除 ProductName 带 `c1` 后缀的编辑器(见 [01-install.md](01-install.md))
- **MD5 校验**:官方 API 的语言模块带 `integrity` 时逐字节比对;无 integrity 时按官方标称大小校验,并验证文件是 gettext po 格式(以 `msgid` 开头,防止下载到错误页)
- **注册表语言键**:写 `HKCU\Software\Unity Technologies\Unity Editor 5.x` 的 `kApplicationLanguage`(REG_SZ,值 `zh-hans`——BCP-47 小写,与 po 文件名一致,不是 `zh-CN`)。该键即 Preferences > Languages 背后的 EditorPrefs,重启编辑器生效

## 方式二:手动步骤

### 1. 确认实际编辑器目录

语言文件必须放进**实际启动的那个版本**。确认方式:

- Unity Hub → Installs 页面查看路径,或
- 直接看 `Unity.exe` 所在目录(`<编辑器目录>\Editor\Unity.exe`)

各版本目录相互独立。常见位置:`<盘>:\Program Files\Unity 2022.3.22f1\`(官方安装器)、`<盘>:\Program Files\Unity\Hub\Editor\2022.3.22f1\`(Hub)、或自定义路径。

### 2. 下载语言文件

Unity `2022.3` 系列的简体中文语言文件(按 major.minor 提供,不限补丁版本):

<https://new-translate.unity3d.jp/v1/live/54/2022.3/zh-hans>

下载后命名为 `zh-hans.po`。⚠️ 该 URL 直接返回 **po 文本本体**(以 `msgid ""` 开头),不是 zip——用浏览器下载时注意别被另存为 `.txt`。

校验(可选但推荐):`2022.3` 系列简体中文语言文件大小为 **2,388,191 字节**;也可从官方 release API 查当前补丁版本的 `language-zh-hans` 模块核对。

### 3. 安装语言文件

- **先完全关闭 Unity Editor**
- 在 `<编辑器目录>\Editor\Data\` 下创建 `Localization` 文件夹(如不存在)
- 放入语言文件,最终位置:`<编辑器目录>\Editor\Data\Localization\zh-hans.po`

### 4. 启用中文(二选一)

**A. 注册表预设(装完即中文,无需手动选):**

```powershell
Set-ItemProperty -Path "HKCU:\Software\Unity Technologies\Unity Editor 5.x" -Name "kApplicationLanguage" -Value "zh-hans"
```

**B. 编辑器内切换:**

1. 打开任意项目
2. `Edit → Preferences → Languages`
3. 若存在 `Editor Language (Experimental)`,先启用
4. 语言下拉选 `Chinese (Simplified)`
5. 完全关闭并重启编辑器

Unity Hub 的显示语言与编辑器相互独立,改 Hub 语言不会改编辑器语言。

### 5. 验证

- 菜单栏和 Inspector 显示中文
- `Localization` 目录中的文件名是 `zh-hans.po`(没有 `.txt` 隐藏扩展名)
- 语言列表里没有简体中文时:确认文件在**实际启动版本**的目录中;注册表值是否为 `zh-hans`

### 6. 异常与回退

手动语言文件可能与特定补丁版本的字符串不完全匹配。若切换中文后出现 Inspector 内容缺失、格式化异常或 FBX 导入面板持续报错:

1. 关闭 Unity Editor
2. 将 `zh-hans.po` 移出 `Localization` 目录(或改名备份)
3. 重启编辑器即回英文

回退不影响项目资产。若怀疑 po 与版本不匹配,优先用一键脚本重跑(它按你的精确补丁版本从官方 API 取模块)。

## 语言模块速查

| 语言 | 模块 ID | URL 后缀 | po 文件名 |
|---|---|---|---|
| 简体中文 | `language-zh-hans` | `/2022.3/zh-hans` | `zh-hans.po` |
| 繁体中文 | `language-zh-hant` | `/2022.3/zh-hant` | `zh-hant.po` |
| 日语 | `language-ja` | `/2022.3/ja` | `ja.po` |
| 韩语 | `language-ko` | `/2022.3/ko` | `ko.po` |

完整 URL 模板:`https://new-translate.unity3d.jp/v1/live/54/<major.minor>/<lang>`(如 `2022.3`);精确补丁版本经官方 release API 查询 `language-*` 模块。
