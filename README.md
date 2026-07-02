# Unity 2022.3.22f1 手动汉化步骤

## 适用场景

本文适用于以下情况：

- Unity Editor 版本为 `2022.3.22f1`。
- 编辑器是通过离线安装包安装，或手动添加到 Unity Hub。
- Unity Hub 的“管理”菜单中没有“添加模块”。
- 需要手动安装简体中文编辑器语言文件。

## 一、确认实际编辑器目录

先在 Unity Hub 的“安装”页面找到 `2022.3.22f1`，确认其可执行文件路径。

当前电脑中的路径为：

`D:\Unity 2022.3.22f1\Editor\Unity.exe`

因此编辑器数据目录为：

`D:\Unity 2022.3.22f1\Editor\Data`

多个 Unity 版本的目录彼此独立，语言文件必须放到实际启动的那个版本中。

## 二、下载简体中文语言文件

Unity `2022.3` 系列简体中文语言文件地址：

<https://new-translate.unity3d.jp/v1/live/54/2022.3/zh-hans>

下载后将文件命名为：

`zh-hans.po`

该接口按 `2022.3` 主版本提供语言内容，并不是只针对某一个补丁版本。

## 三、安装语言文件

进入编辑器数据目录：

`D:\Unity 2022.3.22f1\Editor\Data`

在其中确认或创建 `Localization` 文件夹，最终文件位置应为：

`D:\Unity 2022.3.22f1\Editor\Data\Localization\zh-hans.po`

安装前应完全关闭 Unity Editor，避免编辑器正在读取语言资源。

## 四、在 Unity Editor 中启用中文

复制语言文件只代表“已安装”，不会自动将界面从英文切换为中文。

1. 使用 `2022.3.22f1` 打开任意项目。
2. 进入 `Edit → Preferences → Languages`。
3. 如果存在 `Editor Language (Experimental)` 选项，先将其启用。
4. 在语言下拉列表中选择 `Chinese (Simplified)`。
5. 完全关闭 Unity Editor，然后重新启动。

Unity Hub 的显示语言与 Unity Editor 的显示语言相互独立，修改 Hub 语言不会自动修改编辑器语言。

## 五、验证安装

重新启动后检查以下项目：

- 菜单栏和 Inspector 是否显示中文。
- 当前启动版本是否确实为 `2022.3.22f1`。
- `Localization` 目录中的文件名是否为 `zh-hans.po`，而不是带有 `.txt` 等隐藏扩展名。
- 如果语言列表没有简体中文，确认文件没有放到其他 Unity 版本的目录中。

## 六、异常与回退

手动语言文件可能存在翻译字符串与特定补丁版本不完全匹配的情况。如果切换中文后出现 Inspector 内容缺失、格式化异常或 FBX 导入面板持续报错，应先切回 English 并重启编辑器。

需要彻底回退时：

1. 关闭 Unity Editor。
2. 将 `zh-hans.po` 移出 `Localization` 目录，或改名保存为备份。
3. 重新启动 Unity Editor。

回退操作不会修改项目资产，但操作前仍建议备份语言文件。

## 当前电脑的安装状态

- 编辑器版本：`2022.3.22f1`
- 语言文件位置：`D:\Unity 2022.3.22f1\Editor\Data\Localization\zh-hans.po`
- 语言文件大小：`2,388,191` 字节
- 当前仍需在 Unity Editor 的 Preferences 中主动选择简体中文
