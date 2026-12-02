# Game Boy Camera Manager — 简体中文汉化版

[English](#english) | [简体中文](#简体中文)

这是 [Marc Robledo](https://github.com/marcrobledo) 的
[Game Boy Camera Manager](https://github.com/marcrobledo/game-boy-camera-manager)
的非官方简体中文本地化版本，并附带 Windows 本地启动脚本。

> **非官方项目声明：** 本仓库由社区维护，与原作者没有官方隶属或背书关系。
> 原项目及其版权仍归原作者和各自贡献者所有。

## 简体中文

### 项目内容

- 基于原项目源码进行简体中文界面本地化。
- 保留原项目的照片、SRAM 存档和 ROM 管理代码。
- 附带 Windows 一键启动脚本：`start.bat`。
- 使用本地地址 `http://127.0.0.1:8765/` 提供网页，不需要部署到公网。

### Windows 使用方法

1. 下载本仓库 ZIP 并完整解压（必须保持 `index.html`、`app/`、`assets/`、`server.ps1` 的相对位置不变）。
2. 双击 `start.bat`（脚本会自行切换到所在目录，无需手动 `cd`）。
3. 脚本会自动用默认浏览器打开 `http://127.0.0.1:8765/`；若未自动打开，请手动访问该地址。
4. 使用期间不要关闭启动脚本打开的命令窗口。
5. 使用完毕后，在命令窗口按 `Ctrl+C` 结束本地服务器。

要求：Windows 10/11、内置 Windows PowerShell，以及现代浏览器（推荐 Chrome 或 Edge）。
不需要安装 Node.js 或 Python。正常使用本地网页不需要连接原作者网站。

### 上游项目功能

原项目 README 所列功能包括：

- 从 Game Boy Camera SRAM 存档提取或写入照片。
- 照片与 PNG 之间转换。
- 设置照片日期。
- 修改游戏头像形状及 User ID。
- 解锁 Album B、真实制作人员名单等隐藏内容。
- 使用 Border 19。
- 编辑 ROM 中的普通相框、特殊相框、小游戏头像及 Album B 图片。

以上为**上游项目功能说明**，并不代表本汉化版本已完成所有功能的逐项回归测试。

### 汉化方式与覆盖范围

- `index.html` 中的静态界面文字已直接改为简体中文；带 `data-translate` 标记的节点会由页面加载时
  调用的 `_translateDocument()` 再次按词典翻译，`placeholder` 占位提示同样覆盖。
- `app/script.js` 中的 `_()` 函数由「原样返回」改为查询 `TRANSLATIONS` 词典：
  命中词条返回简体中文，未命中则原样返回英文，传入非字符串时原样返回，不会抛错。
- 所有动态生成的界面文字（相册标题、图片信息中的 `Frame #`、`Wild frame #`、`Title screen #`、
  删除/恢复按钮、`Extras` 面板、图片导入与保存时的提示和错误信息）都通过 `_()` 输出。
- 以下内容**有意保留英文**：Game Boy / DMG / SGB / GBC / SRAM / ROM 等硬件与格式名称，
  `Ball 1`、`DJ 1`、`Space Fever` 等游戏内小游戏名称，以及 `assets/logo_en.png`、`assets/logo_jp.png`
  两张标题图片中的文字（图片资源未做修改）。文件名、代码标识符、DOM 选择器均未改动。

### 已知限制

- 本版本未在真实 Game Boy Camera 硬件上验证，也未覆盖所有型号的存档与 ROM 变体。
- 存档内的用户名称、评论等文字使用 Game Boy Camera 自带字符集，受硬件字库限制，无法输入中文。
- 请先备份原始 `.sav` / `.srm` / `.gb` 文件，再进行写入或修改操作。

### 目录结构

```text
.
├── app/
│   ├── script.js
│   ├── style.css
│   └── tiledpalettequant/
│       ├── enums.js
│       ├── worker.js
│       └── LICENSE
├── assets/
│   ├── favicon16_red.png
│   ├── logo_en.png
│   ├── logo_icon.png
│   ├── logo_jp.png
│   └── thumbnail.jpg
├── index.html
├── start.bat           双击启动本地服务器
├── server.ps1          静态文件服务器，站点根目录即仓库根目录
├── README.md
├── README-简体中文.txt
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── .gitignore
```

`server.ps1` 中的站点根目录取脚本自身所在目录（`$site = $root`），
因此 `index.html`、`app/`、`assets/` 必须与 `server.ps1` 位于同一层目录。

### 版权与许可证

本仓库保留上游项目的 MIT 许可证和版权声明。请在再分发时保留 `LICENSE`。
`app/tiledpalettequant/` 目录还包含其自身的许可证文件，请一并保留。
本地化新增内容不改变上游代码原有的版权归属。

上游项目：<https://github.com/marcrobledo/game-boy-camera-manager>

---

### 独立桌面版（Windows）

除网页版外，仓库还提供基于 WebView2 的独立桌面版，构建产物位于 `dist/`：

- `GameBoyCameraManager.exe`：独立窗口程序，内置本地 HTTP 服务与全部站点资源，双击即用，不需要浏览器、`start.bat` 或联网。
- 依赖：Windows 10/11、Microsoft Edge WebView2 Runtime（Win11 通常已自带）以及 .NET Framework 4.x（Win10/11 自带）。
- 自行构建：在 `desktop/` 目录执行 `powershell -ExecutionPolicy Bypass -File build.ps1`。脚本会使用系统自带的 `csc.exe` 编译，并从 NuGet 下载的 WebView2 SDK 中复制运行所需的三个 DLL 到 `dist/`。GitHub Actions 的 `Build Desktop App` 工作流会自动完成下载 SDK、构建、冒烟测试和上传产物。
- 本版本尚未完成真实 Game Boy Camera 硬件测试，也未在 CI 中验证 WebView2 图形窗口的实际渲染。

### 许可证识别说明

根目录 `LICENSE` 为标准 MIT 全文，供 GitHub 自动识别。原先嵌在其中的 Octicons 声明已移至 `THIRD_PARTY_NOTICES.md`，`app/tiledpalettequant/LICENSE` 仍保留。

---

## English

This is an **unofficial Simplified Chinese localization** of
[Game Boy Camera Manager](https://github.com/marcrobledo/game-boy-camera-manager)
by Marc Robledo. It also includes a Windows launcher for serving the app locally.

### Run on Windows

1. Download and extract the repository ZIP, keeping `index.html`, `app/`, `assets/` and `server.ps1` together.
2. Double-click `start.bat`; it switches to its own folder automatically.
3. The default browser opens <http://127.0.0.1:8765/>; open it manually if it does not.
4. Keep the terminal window open while using the app.
5. Press `Ctrl+C` in that window to stop the local server.

Requirements: Windows 10/11, Windows PowerShell, and a modern browser (Chrome or Edge recommended).
Node.js and Python are not required.

### Localization status

Static HTML text is written in Simplified Chinese. Nodes marked with `data-translate` are translated
at load time by `_translateDocument()`, including `placeholder` attributes. The `_()` helper in
`app/script.js` now looks up a `TRANSLATIONS` dictionary and falls back to the original string when a
key is missing, so untranslated text never breaks the app. Dynamic labels (album titles, `Frame #`,
`Wild frame #`, `Title screen #`, the delete/restore button, the `Extras` panel, import/save messages)
all go through `_()`.

Hardware and format names (Game Boy, DMG, SGB, GBC, SRAM, ROM), in-game minigame names
(`Ball 1`, `DJ 1`, `Space Fever`, ...) and text baked into `assets/logo_en.png` / `logo_jp.png`
are intentionally left as-is.

The app has not been tested with physical Game Boy Camera hardware or every save/ROM variant.
Back up your original files before editing.

### License and attribution

The upstream MIT license and copyright notices are retained. The `app/tiledpalettequant/`
directory includes a separate license; keep both license files when redistributing.
This community localization is not affiliated with or endorsed by the upstream author.

Upstream: <https://github.com/marcrobledo/game-boy-camera-manager>