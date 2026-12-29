# 苍竹输入法配置

面向 [苍竹输入法（BambooIME）](https://github.com/renwei0416-maker/BambooIME) 的个人 Rime 配置，包含 **万象 Pro 小鹤双拼、鸢鸣万象李氏三拼、共享词库与语言模型，以及 NekoCatppuccin 主题**。

[下载 Nightly](https://github.com/prettycation/rime-config/releases/tag/bamboo-nightly) · [查看自动更新](https://github.com/prettycation/rime-config/actions/workflows/sync-assets-to-webdav.yml) · [万象官方文档](https://amzxyz.github.io/rime-wanxiang/)

> **主题来源**：本仓库主题修改自 [Carlson24/rime-config](https://github.com/Carlson24/rime-config) 的 NekoCatppuccin，原作者 Carlson24（鹤衔春雪），在其基础上调整布局、样式与资源配置。

本仓库按个人习惯维护，首次使用或更新前，请备份现有配置、用户词典与自定义短语。

## 内容概览

| 部分        | 内容                                                               |
| ----------- | ------------------------------------------------------------------ |
| `wanxiang/` | 万象 Pro ：小鹤双拼、小鹤提权与飞键；另启用万象英文方案            |
| `yoemin/`   | 鸢鸣万象                                                           |
| `shared/`   | 扩展词典入口、Pro 词库、尖音词库、额外词库、万象语言模型与共享配置 |
| `themes/`   | NekoCatppuccin / NekoCatppuccinPad 主题、Lua 模块及字体  |
| `.github/`  | 上游资源更新、WebDAV 同步与 Nightly 发布工作流                     |

本仓库万象 Pro 采用小鹤双拼，构建时主要词库取自 [yuanz-12/momo](https://github.com/yuanz-12/momo) 的**魔改墨奇码**，不能直接按原版墨奇码理解全部拆分。

## 下载与使用

### 1. 下载组装包，而不是源码 ZIP

推荐从 [Nightly Release](https://github.com/prettycation/rime-config/releases/tag/bamboo-nightly) 下载：

| 文件                                                                                                                           | 用途                          |
| ------------------------------------------------------------------------------------------------------------------------------ | ----------------------------- |
| [BambooIME-nightly.zip](https://github.com/prettycation/rime-config/releases/download/bamboo-nightly/BambooIME-nightly.zip)               | Actions 组装的配置与资源包    |
| [BambooIME-nightly.zip.sha256](https://github.com/prettycation/rime-config/releases/download/bamboo-nightly/BambooIME-nightly.zip.sha256) | 对应压缩包的 SHA-256 校验文件 |

将两个文件放在同一目录，可在支持 `sha256sum` 的环境中校验：

```sh
sha256sum -c BambooIME-nightly.zip.sha256
```

仓库主要保存个人定制文件和主题绘图源码。Actions 会生成主题图片，并补齐方案本体、Lua 脚本、词库、模型和字体。GitHub 的 **Code → Download ZIP** 和 Release 中自动生成的 **Source code** 只包含源码，安装时请使用 `BambooIME-nightly.zip`。

Nightly 是滚动更新的预发布版本：同一个 `bamboo-nightly` 标签会被重建，不是历史版本存档。旧灵韵 [Nightly](https://github.com/prettycation/rime-config/releases/tag/nightly) 与原 WebDAV 目录保留；首次正式发布时创建 `lyraime-final` 源码标签。建议保留最近一次正常使用的压缩包，方便回退。

### 2. 放入苍竹用户数据目录

先安装 [BambooIME v4.2.4](https://github.com/renwei0416-maker/BambooIME/releases/tag/v4.2.4) 或已验证兼容的后续版本（Android 10+、arm64），并完成数据备份。苍竹与灵韵的应用包名不同，可以并存测试。

将组装包中的内容解压到**苍竹设置中指定的用户数据目录**。苍竹 v4.2.4 默认目录为共享存储下的 `Documents/BambooIME/`；自定义目录或调试版可能不同，以应用设置为准。

解压后应保持以下同级关系，不要额外套一层 `rime-config-main/` 或 `BambooIME-nightly/`：

```text
<苍竹用户数据目录>/
├── shared/
├── wanxiang/
├── yoemin/
└── themes/
```

苍竹将 `wanxiang/`、`yoemin/` 分别作为方案包目录，`shared/` 作为共享数据目录，`themes/` 作为用户主题目录。**不要把两个方案包的文件直接混合到同一个目录**，否则同名配置与脚本可能相互覆盖。

### 3. 选择方案并重新部署

在苍竹的方案管理中确认方案包已被识别，选择需要的方案并执行重新部署：

| 方案包     | 本仓库默认启用的方案 ID            |
| ---------- | ---------------------------------- |
| `wanxiang` | `wanxiang_pro`、`wanxiang_english` |
| `yoemin`   | `wanxiang_yoemin`                  |

正常组装的方案包中应包含 `default.yaml` 和对应的 `*.schema.yaml`。若应用无法识别方案包，先检查是否误用了源码 ZIP、漏解压资源，或目录多嵌套了一层。

在用户目录中选择 `NekoCatppuccin` 或 `NekoCatppuccinPad`，再选灰白或灰黑。同名用户主题优先于内置主题。若始终使用灰黑，关闭跟随系统明暗模式并选择 `default_dark`。组装包已包含字体和键帽背景图。若曾在苍竹主题样式页编辑同名主题，先备份并在应用内恢复主题默认样式，防止旧 JSON 覆盖层影响结果。

### 4. 用苍竹的方案工具更新已有配置

在 `Documents/BambooIME/.bamboo-sources.json` 的 `sources` 数组里为 `prettycation/rime-config` 添加两个 Git 源。两项均使用 `host=github.com`、`branch=main`，万象的 `id` 和 `root` 均为 `wanxiang`，鸢鸣均为 `yoemin`。请保留已有的自定义源。苍竹 v4.2.4 的首页状态无法可靠追踪这两个自定义源，请在「首页 → 方案工具 → 方案库」手动检查。

- 更新个人配置时，选对应的个人源和「增量拉取」，目标保留对应的方案子目录。检查差异后只勾需要的文件，保留本地短语，完成后重新部署。苍竹会跳过 `default.custom.yaml`。源码分支只存放个人配置，不能用它单独安装完整方案。
- 更新完整方案和词库时，先备份，将目标改为 `Documents/BambooIME` 根目录，选择「Release 包」中的 `bamboo-nightly` → `BambooIME-nightly.zip`。苍竹 v4.2.4 每次先下载整个压缩包，再用 SHA-256 比较本地文件。选「A 保持仓库路径」，只勾 `shared/`、`wanxiang/` 或 `yoemin/` 下需要新增或替换的文件，取消勾选本地主题、个人短语和自定义补丁。选择「备份后覆盖」并重新部署。**不要清空目标目录**。下次使用 Git 增量拉取前将目标切回方案子目录。
- 方案工具会过滤 PNG 文件。更新带九宫格图的主题时，请单独核对并合并 `themes/`，避免覆盖本地主题修改。

迁移时建议使用独立的苍竹用户目录，保留原灵韵目录及用户词典。先验证默认 26 键的部署、输入和字形，再迁移用户词典与自定义短语。需要自动切换合键时，按下文说明配置万象向导，完成后核对两份补丁和启用的方案。

PR 验证通过后，可从对应 Actions 的 `BambooIME-preview` artifact 下载完整测试 ZIP（外层 artifact ZIP 需先解压）；无需等正式发布，也不会影响 WebDAV。

> 本仓库主要面向苍竹。其他 Rime 前端可参考方案配置，但需要自行适配目录、引擎与 Lua 依赖；这里的 Lua 主题不能直接当作小狼毫、鼠须管或普通 Trime YAML 主题使用。

## 目录与配置入口

下列为关键文件示意；标注「构建补齐」的资源由工作流下载，源码目录与 Nightly 解压目录不完全相同。

```text
.
├── .github/
│   ├── workflows/sync-assets-to-webdav.yml
│   └── sync/sha/versions.json
├── shared/
│   ├── shared_config.yaml              # 可复用配置片段
│   ├── wan.extended.dict.yaml          # 共享扩展词典入口
│   ├── wan.abbrev.dict.yaml            # 简码词典入口
│   ├── dicts/                          # Pro 词库；构建时补齐
│   ├── dicts_zian/                     # 尖音系列词库；构建时补齐
│   ├── dicts_extra/                    # 额外词库
│   └── wanxiang-lts-zh-hans.gram        # 语言模型；构建补齐
├── wanxiang/
│   ├── default.custom.yaml             # 启用方案、候选数量等
│   ├── wanxiang_pro.custom.yaml        # 万象 Pro 个人定制
│   ├── wanxiang_algebra.custom.yaml    # 小鹤提权和直接辅助飞键
│   ├── wanxiang_abbrev.custom.yaml     # 简码方案拼写与词典配置
│   ├── wanxiang_english.custom.yaml    # 万象英文定制
│   └── …                              # 上游方案与配套资源；构建补齐
├── yoemin/
│   ├── default.custom.yaml
│   ├── wanxiang_yoemin.custom.yaml
│   ├── custom_phrase.txt
│   └── …                              # 鸢鸣万象上游资源；构建补齐
└── themes/
    ├── NekoCatppuccin.lua
    ├── NekoCatppuccinPad.lua
    ├── lib/nekocat/
    ├── backgrounds/nekocat/           # 灰白和灰黑九宫格图
    ├── fonts/
    └── doc/theme-dsl.lua
```

`.github/` 用于仓库维护，不包含在 Nightly 运行资源包中。

## 输入方案说明

### 万象 Pro：小鹤双拼 + 魔改墨奇辅码

请同时更新 [`wanxiang_pro.custom.yaml`](wanxiang/wanxiang_pro.custom.yaml) 和 [`wanxiang_algebra.custom.yaml`](wanxiang/wanxiang_algebra.custom.yaml)。前者保留苍竹管理的转写顺序，后者把个人规则追加到相应的转写节点。默认 26 键配置如下。

```yaml
patch:
  speller/algebra:
    __patch:
      - wanxiang_algebra:/pro/小鹤双拼
      - wanxiang_algebra:/pro/直接辅助
      - wanxiang_algebra:/26jian
```

“直接辅助”允许在拼音编码后直接追加辅助码；它与需要 `/` 引导的“间接辅助”不同。具体拆分以所用词库和 [momo 的改码说明](https://github.com/yuanz-12/momo) 为准，规则原理参考[万象辅助码文档](https://amzxyz.github.io/rime-wanxiang/doc/aux_code/)。

小鹤提权追加到 `pro/小鹤双拼/__append/+`，先于直接辅助执行。飞键追加到 `pro/直接辅助/__append/+`，增加 `cv → ck`、`jp → jf` 等替代编码，也会影响这个方案包内共用 Pro 直接辅助的其他双拼。原有自然码提权规则保留在 Pro 补丁中，当前拼写链没有引用它。升级时请移除旧版转写列表中单独引用的提权和飞键，避免重复应用。

主要定制如下：

| 项目         | 当前设置                                               |
| ------------ | ------------------------------------------------------ |
| 输出偏好     | 简体、中文标点、半角字符                               |
| 候选呈现     | 每页 6 项，使用苏州码子候选标签                        |
| 辅助提示     | 开启辅助码拆分与注释、超级提示                         |
| 候选过滤     | 默认小字集，使用 `aj` 基础集合并补充个人白名单、黑名单 |
| 默认关闭     | 表情候选、翻译候选、上下文调频开关                     |
| 预编辑显示   | 原编码                                                 |
| 英文自动空格 | 关闭                                                   |
| 提示类型     | 不加载化学式与车牌类提示规则                           |

主翻译器与两处造词翻译器统一指向 `wan.extended`：修改词典入口时，需要一起检查 `translator/dictionary`、`user_dict_set/dictionary` 与 `add_user_dict/dictionary`，避免查询和造词使用不同词典。

简码翻译器的 `dictionary` 与 `prism` 均指向 `wan.abbrev`。该词典从 `shared/dicts/custom_phrase.dict.yaml` 导入固定简码；`wanxiang_abbrev.custom.yaml` 使用上游的 `26jian` 拼写规则。

这些设置以本仓库补丁及其匹配的上游方案为准；`switches/@数字` 依赖上游列表顺序，更新后应核对实际开关，不能只看旧注释。

### 万象英文

[`wanxiang/wanxiang_english.custom.yaml`](wanxiang/wanxiang_english.custom.yaml) 引用万象英文通用规则与小鹤双拼规则，并调整分词符、翻页和次选／三选按键。

它是 `wanxiang` 方案包中单独启用的 `wanxiang_english` 方案，不应与中文方案中的英文候选开关或英文自动空格设置混为一谈。

### 鸢鸣万象：李氏三拼

[`yoemin/`](yoemin/) 对接 [yuanz-12/wanxiang_yoemin](https://github.com/yuanz-12/wanxiang_yoemin)，使用带声调的**李氏三拼**音码，并保留上游方案自身的拼写与功能结构。

本仓库主要为它统一语言模型、自定义短语、候选注释、字符过滤和部分按键设置。构建时不采用上游同名的 `wan.extended.dict.yaml`，而是使用本仓库的共享词典入口。

两套方案各自保留配套脚本。日期、计算器、反查等扩展功能的触发方式应分别参考对应上游，万象 Pro 只有部分快捷命令可以直接套用到鸢鸣万象。

### 本仓库明确设置的按键

下表只列本仓库直接配置的部分，不是完整快捷键表：

| 按键／设置                | 作用与范围                                                             |
| ------------------------- | ---------------------------------------------------------------------- |
| `;`                       | 有候选菜单时选择第 2 项；Pro、英文、鸢鸣均有配置                       |
| `'`                       | 有候选菜单时选择第 3 项；Pro、英文、鸢鸣均有配置                       |
| `-` / `=`                 | Pro、英文中映射为向前／向后翻页，分别受 `paging` / `has_menu` 条件限制 |
| `Shift_L` / `Shift_R`     | 两个方案包的默认配置设为 `commit_code`                                 |
| `speller/delimiter: "':"` | 调整分词符配置；不要把单引号三选与手动分词操作混淆                     |
| `,`                       | Pro 提示上屏默认用逗号，由苍竹「万象拼音」管理                         |

软键盘是否提供对应按键或手势，还取决于当前主题布局。

## 共享词库与配置

### 扩展词典

[`shared/wan.extended.dict.yaml`](shared/wan.extended.dict.yaml) 是词典总入口，通过 `import_tables` 组织三组内容：

| 目录           | 用途                                                           |
| -------------- | -------------------------------------------------------------- |
| `dicts/`       | 基础、联想、错音、多音、诗词、地名、专业领域、人物、萌娘等词表 |
| `dicts_zian/`  | 对应的尖音扩展词表                                             |
| `dicts_extra/` | 额外词表，当前入口包含 `zhuanwen.pro`                          |

常规 Pro 词表与尖音词表由工作流从 momo 获取，并在组装时分目录存放。仓库中已被 Git 跟踪的同名文件会在下载后恢复，因此最终内容以构建结果为准。

增删词库时，请同步维护 `import_tables` 与实际文件。辅助码、带调编码和方案拼写规则必须匹配，不要直接换成编码格式不同的基础版词库。

### 语言模型与共享片段

[`shared/shared_config.yaml`](shared/shared_config.yaml) 当前供两套中文方案显式引用的部分是：

| 片段            | 用途                                                 |
| --------------- | ---------------------------------------------------- |
| `grammar`       | 使用 `wanxiang-lts-zh-hans` 模型，并设置组句搭配参数 |
| `custom_phrase` | 使用 `stabledb` 的自定义编码短语，关闭补全和造句     |
| `super_comment` | 设置候选注释、拆分信息与候选来源标记                 |

模型文件由 [RIME-LMDG](https://github.com/amzxyz/RIME-LMDG) 的 `LTS` Release 获取，名称为 `wanxiang-lts-zh-hans.gram`。语言模型的组句能力与额外的上下文调频、预测开关是不同层面的功能，不应将关闭某个开关理解为完全不使用模型。

**`shared_config.yaml` 不是自动全局覆盖文件。** 文件中还定义了其他配置节点，但只有被方案引用或导入的内容才会参与最终配置。例如：

```yaml
patch:
  grammar:
    __include: shared_config.yaml:/grammar
```

仅在共享文件中修改一组快捷键，不代表所有方案都会采用它。具体合并机制见[万象 Patch 方法论](https://amzxyz.github.io/rime-wanxiang/doc/patch方法论/)。

### 自定义短语

短语文件名应与最终的 `custom_phrase/user_dict` 一致，不含 `.txt` 后缀。

当前共享片段使用 `user_phrase`，Pro 补丁沿用这一设置。简码使用独立的 `wan.abbrev` 固定词典；修改简码条目应编辑 `shared/dicts/custom_phrase.dict.yaml`，不要将其当作 `custom_phrase/user_dict` 文本文件。

确定最终值后，在当前方案的用户目录中创建对应的 UTF-8 文本文件。示例内容如下，列之间使用实际的 Tab：

```text
我的常用短语 myphrase 100
另一条短语 myphrase 90
```

词条、自定义编码和权重分别占一列。修改后重新部署；个人短语与用户词典应另行备份，避免更新时被同名文件覆盖。

## NekoCatppuccin 主题

主题基于 [Carlson24/rime-config](https://github.com/Carlson24/rime-config) 修改，使用苍竹 v4.2.4 兼容的灵韵 Lua 主题 DSL。共享实现位于 [`themes/lib/nekocat/`](themes/lib/nekocat/)。

| 入口                                                    | 配置差异                                       |
| ------------------------------------------------------- | ---------------------------------------------- |
| [`NekoCatppuccin.lua`](themes/NekoCatppuccin.lua)       | 常规布局尺寸，竖屏键盘高度配置为 270           |
| [`NekoCatppuccinPad.lua`](themes/NekoCatppuccinPad.lua) | 较高的竖屏键盘与候选区，竖屏键盘高度配置为 295 |

主题包含候选区、工具栏、预设按键、文字键盘与符号面板。工具栏提供语音、剪贴板、编辑、撤销／重做、悬浮与单手模式等入口。长按底行的中英／键盘切换键可打开苍竹的「功能面板」。在设置键盘中长按「开关」或「设置」可访问符号、手写、OCR、AI 等苍竹面板。实际能力及权限由苍竹应用提供。

「设置与导航」第三排提供布局、手写、识字、表情和助手。点击「布局」直接打开原生功能面板，收起后回到设置页，点左上角返回原键盘。要切换英文并记住来源布局，从中文键盘长按中英键选择 English，输入完点击「中」返回。

功能面板支持 26 键、26 键无数字行（Q 到 P 下滑输入 1 到 0）、14 键、18 键、四排七键、小鹤和英文。主题还保留自然码、鸢鸣万象和李氏三拼布局。**切换键盘外观不会自动启用对应的拼写规则。**

万象 Pro 小鹤用户如需点按 14／18 键的双字母键，先备份方案，在「进阶 → 万象拼音」确认小鹤双拼和直接辅助码，启用「自动布局切换」。从功能面板切换键位后，等待重新部署完成再输入。苍竹会将转写列表的末项切换为 `/14jian`、`/18jian` 或 `/26jian`。合键下个人简码的候选可能变化，回到 26 键后恢复原规则。更新时保留上面的两份补丁，并检查 `default.custom.yaml` 仍列有 `wanxiang_pro` 和 `wanxiang_english`。

灰白（`default`）和灰黑（`default_dark`）的候选栏在收起和展开时均隐藏分隔线。全部文字键盘布局共用底栏，可切换输入法、左右移动光标、滑动定位和打开剪贴板。李氏三拼保留静态布局和 `lssp_b1_dynamic` 动态布局，包含 15 个第二码和 225 个第三码模板。

键帽和候选栏使用 Android 九宫格图。图片自带底边，主题关闭额外的键框与投影。Git 只保存[绘图源码](.github/scripts/generate_bamboo_keycaps.mjs)。PR 预览和正式发布都会在主题测试前生成 12 张 `.9.png`，随主题分发到预览包、Nightly 和 WebDAV。

从源码使用主题时，请在仓库根目录用 Node.js 22.2 或更高版本运行以下命令。生成的图片位于 `themes/backgrounds/nekocat/light/` 和 `themes/backgrounds/nekocat/dark/`，Git 会自动忽略它们。修改配色、圆角或底边后，重新运行生成命令即可。

```sh
node .github/scripts/generate_bamboo_keycaps.mjs
node .github/scripts/generate_bamboo_keycaps.mjs --check
```

灰黑功能面板的选中色采用 Catppuccin Mocha 红（`#F38BA8`）。候选词、注释和剪贴板的强调色保留 `#FF6666`。

苍竹 v4.2.4 的手写画布和原生面板共用全局键面颜色。这里保留纯色，避免画布和功能面板偏色。手写工具键的底边和功能面板「收起」按钮的颜色由客户端控制，主题无法单独修改。

定制入口：

| 文件／目录                               | 适合修改的内容             |
| ---------------------------------------- | -------------------------- |
| `themes/lib/nekocat/generalstyle.lua`    | 通用样式、字号、字体组合等 |
| `themes/lib/nekocat/color_schemes.lua`   | 默认配色与配色注册         |
| `themes/lib/nekocat/textkeyboard.lua`    | 文字键盘布局               |
| `themes/lib/nekocat/preset_keys.lua`     | 预设按键行为               |
| `themes/lib/nekocat/toolbar.lua`         | 工具栏入口                 |
| `themes/lib/nekocat/liquid_keyboard.lua` | 符号与扩展面板             |
| `themes/fonts/`                          | 字体、图标字形   |

主题 DSL 以 [苍竹 v4.2.4 文档](https://github.com/renwei0416-maker/BambooIME/blob/v4.2.4/doc/theme-dsl.lua) 为准；仓库内原 DSL 注释仅供历史参考。出现按键图标方框、字体缺失或背景异常时，先检查组装包、字体路径和应用版本。

## 自动更新与发布

工作流：[`Sync Assets to WebDAV`](.github/workflows/sync-assets-to-webdav.yml)。

### Actions 实际引用的上游项目

| 上游项目                                                                | 获取来源                                       | 在本仓库中的用途                                                              |
| ----------------------------------------------------------------------- | ---------------------------------------------- | ----------------------------------------------------------------------------- |
| [yuanz-12/momo](https://github.com/yuanz-12/momo)                       | `main` 分支的 `dicts-pro/`                     | 补齐 `shared/dicts/`，并将 `*.zian.pro.dict.yaml` 分离到 `shared/dicts_zian/` |
| [amzxyz/RIME-LMDG](https://github.com/amzxyz/RIME-LMDG)                 | `LTS` Release                                  | 下载 `wanxiang-lts-zh-hans.gram` 到 `shared/`                                 |
| [amzxyz/rime-wanxiang](https://github.com/amzxyz/rime-wanxiang)         | 最新 Release 的 `rime-wanxiang-moqi-fuzhu.zip` | 补齐 `wanxiang/`；排除上游 `dicts/` 与 `custom/`                              |
| [yuanz-12/wanxiang_yoemin](https://github.com/yuanz-12/wanxiang_yoemin) | `main` 分支                                    | 补齐 `yoemin/`；排除上游 `wan.extended.dict.yaml`                             |

CarlsonFont 从苍竹 v4.2.4 对应固定提交的内置字体中获取，保留原作者署名及字体元数据；其他字体来源不变。

下载完成后，工作流恢复本仓库已被 Git 跟踪的文件，再进行同步和打包：**上游补齐资源，本仓库保留个人定制**。

资源版本记录保存在 [`.github/sync/sha/versions.json`](.github/sync/sha/versions.json)。它可能保留历史键名；当前实际下载来源应以上表及工作流中的有效任务为准，而不是仅看版本记录或旧版 Release Notes。

### 触发与产物

定时任务计划在每天 **02:00 UTC（北京时间 10:00）** 运行；也支持手动运行，以及向 `main` 推送时运行。PR 通过独立的只读验证流程组装测试包。

工作流使用版本记录与下载缓存检查上游变化，按条件同步到 WebDAV 的 `BambooIME/`。版本变化时提交版本记录，下载的整套资源不因此全部提交回 Git。

Nightly 仅在 `main` 分支发布：定时运行、推送到 `main`，或手动勾选 `force_nightly` 时触发发布逻辑。产物为配置 ZIP 和 SHA-256 校验文件，仅替换 `bamboo-nightly` Release 与标签，旧灵韵 `nightly` 不受影响。

### Fork 后配置

在自己仓库的 Actions Secrets 中设置：

| Secret            | 内容            |
| ----------------- | --------------- |
| `WEBDAV_URL`      | WebDAV 服务地址 |
| `WEBDAV_USERNAME` | WebDAV 用户名   |
| `WEBDAV_PASSWORD` | WebDAV 密码     |

同时启用 Actions，并确认仓库策略允许工作流所需的 `contents: write` 权限。GitHub 访问使用工作流的 `GITHUB_TOKEN`，不要将 WebDAV 密码写入配置文件或提交到仓库。

**同步安全提示：**

- 工作流使用 `rclone sync`，目标为 `webdav:BambooIME`。它会镜像构建目录，可能删除远端目标中不在源目录、且未被排除的文件。该目录应专用于配置分发，不要与手机备份、个人用户词典或其他资料混用。
- 仅 main 分支允许写入 WebDAV 和发布正式 Nightly；PR 验证无 WebDAV 凭据、不提交版本或发布 Release。旧 `LyraIME/` 目录不会被同步。
- 三项 WebDAV 凭据均未配置时跳过 WebDAV；仅配置部分凭据会报错。该目录仅用于静态资源分发，并非苍竹的用户词典 WebDAV 同步目录。

## 定制与排错

推荐修改对应的 `*.custom.yaml`，尽量不直接修改工作流下载的方案本体。参考[万象自定义配置文档](https://amzxyz.github.io/rime-wanxiang/doc/schema_custom/)与 [Patch 方法论](https://amzxyz.github.io/rime-wanxiang/doc/patch方法论/)。

一个文件保留一个顶层 `patch:`，新增内容合并到已有节点下。苍竹会重写 `BambooIME managed` 标记内的内容，个人提权与飞键请在 `wanxiang_algebra.custom.yaml` 中调整。`default.custom.yaml` 与方案的 `.custom.yaml` 分别应用到对应的原文件。

| 现象                       | 优先检查                                                                         |
| -------------------------- | -------------------------------------------------------------------------------- |
| 找不到方案包               | 是否使用组装包；包内是否有 `default.yaml` 与 `*.schema.yaml`；是否多套了一层目录 |
| 部署提示缺少词典或模型     | `shared/` 是否完整；`import_tables` 是否与文件对应；模型文件名是否匹配           |
| 辅助码与预期不一致         | 当前词库是魔改墨奇，不是原版墨奇；检查词库与拼写规则是否匹配                     |
| 共享配置修改后无变化       | 方案是否实际 `__include` 了该节点；是否修改了当前启用的方案包                    |
| 自定义短语无候选           | 最终 `custom_phrase/user_dict`、文件名、Tab 分隔与文件编码是否一致               |
| 更新后开关状态不对         | 对照上游 `switches` 顺序核对 `@数字`，并查看部署后的最终配置                     |
| 主题空白、缺图或图标变方框 | Lua 模块、字体是否完整；苍竹版本是否兼容主题 DSL                   |

部署后的最终配置通常位于当前方案包的 `build/` 中。排查时结合日志检查 `build/*.schema.yaml`，不要只依据源码中的某一行或注释判断配置已经生效。

## 致谢与资源归属

感谢所有上游项目与贡献者：

| 项目                                                                                    | 致谢内容                              |
| --------------------------------------------------------------------------------------- | ------------------------------------- |
| [Rime](https://github.com/rime)                                                         | 输入法引擎与配置生态                  |
| [renwei0416-maker/BambooIME](https://github.com/renwei0416-maker/BambooIME) | 当前 Android 输入法及主题适配参考 |
| [Carlson24/LyraIME](https://github.com/Carlson24/LyraIME)                               | 灵韵 Android 输入法与 Lua 主题系统    |
| [Carlson24/rime-config](https://github.com/Carlson24/rime-config)                       | 本仓库 NekoCatppuccin 主题的修改来源  |
| [amzxyz/rime-wanxiang](https://github.com/amzxyz/rime-wanxiang)                         | 万象方案、配套脚本与配置文档          |
| [amzxyz/RIME-LMDG](https://github.com/amzxyz/RIME-LMDG)                                 | 万象语言模型与词库相关工作            |
| [yuanz-12/momo](https://github.com/yuanz-12/momo)                                       | 魔改墨奇码及本仓库构建采用的 Pro 词表 |
| [yuanz-12/wanxiang_yoemin](https://github.com/yuanz-12/wanxiang_yoemin)                 | 鸢鸣万象方案                          |
| [arsenali/rime-triple-pinyin-lssp](https://github.com/arsenali/rime-triple-pinyin-lssp) | 鸢鸣万象所基于的李氏三拼音码          |
| [gaboolic/moqima-tables](https://github.com/gaboolic/moqima-tables)                     | momo 所参考的原版墨奇拆分码表         |

此外，原灰白／灰黑配色的移植来源、字体与图标等资源，其来源说明以对应文件注释和上游项目为准。

主题入口文件声明 `GPL-3.0-or-later`。上游方案、词库、模型、字体和图片等资源各自保留其作者信息与许可；本仓库的汇集和定制不改变这些资源的归属，也不意味着所有文件统一采用同一种许可证。使用或再分发时，请保留相应署名和许可声明。
