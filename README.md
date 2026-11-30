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

1. 下载本仓库 ZIP 并完整解压。
2. 双击 `start.bat`。
3. 浏览器打开 `http://127.0.0.1:8765/`。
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

### 汉化范围与已知限制

本版本翻译了部分 HTML 界面文字、常见动态标签和提示，并添加中文字体优先级。
游戏内部专有名称、图片中的文字、部分动态内容或尚未覆盖的提示仍可能显示英文。
欢迎提交 Issue 或 Pull Request 补充翻译。

本版本尚未完成真实 Game Boy Camera 硬件、所有型号存档及 ROM 写入的全面测试。
请先备份原始 `.sav` / `.srm` / `.gb` 文件，再进行写入或修改操作。

### 目录结构

```text
.
├── app/
│   ├── script.js
│   ├── style.css
│   └── tiledpalettequant/
├── assets/
├── index.html
├── start.bat
├── server.ps1
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── .gitignore
```

### 版权与许可证

本仓库保留上游项目的 MIT 许可证和版权声明。请在再分发时保留 `LICENSE`。
`app/tiledpalettequant/` 目录还包含其自身的许可证文件，请一并保留。
本地化新增内容不改变上游代码原有的版权归属。

上游项目：<https://github.com/marcrobledo/game-boy-camera-manager>

---

## English

This is an **unofficial Simplified Chinese localization** of
[Game Boy Camera Manager](https://github.com/marcrobledo/game-boy-camera-manager)
by Marc Robledo. It also includes a Windows launcher for serving the app locally.

### Run on Windows

1. Download and extract the repository ZIP.
2. Double-click `start.bat`.
3. Open <http://127.0.0.1:8765/> in your browser if it does not open automatically.
4. Keep the terminal window open while using the app.
5. Press `Ctrl+C` in that window to stop the local server.

Requirements: Windows 10/11, Windows PowerShell, and a modern browser (Chrome or Edge recommended).
Node.js and Python are not required.

### Localization status

The HTML interface, selected runtime labels, and common prompts have been translated.
Some game-specific terms, text embedded in images, and uncovered dynamic messages may remain in English.
The app has not been fully regression-tested with physical Game Boy Camera hardware or every save/ROM variant.
Back up your original files before editing.

### License and attribution

The upstream MIT license and copyright notices are retained. The `app/tiledpalettequant/`
directory includes a separate license; keep both license files when redistributing.
This community localization is not affiliated with or endorsed by the upstream author.

Upstream: <https://github.com/marcrobledo/game-boy-camera-manager>
