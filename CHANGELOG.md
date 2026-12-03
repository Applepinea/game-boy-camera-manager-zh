# Changelog

## Unreleased — 修复 CI 构建产物路径

- 修复 `desktop/build.ps1` 的输出目录：原先把 `dist/` 放在仓库的**父目录**，导致 GitHub Actions 中产物落在 `$GITHUB_WORKSPACE` 之外，冒烟测试步骤找不到 `dist/GameBoyCameraManager.exe` 而失败。现改为放在仓库根目录内的 `dist/`，与 workflow 的构建、冒烟测试及上传产物路径保持一致。
- 本地已重新构建并演练 workflow 的冒烟测试步骤，全部资源返回 200 且 MIME 正确。

## Unreleased — 独立桌面版、GitHub Actions 与许可证规范化

- **独立桌面版**：新增 `desktop/` 源码，用 .NET Framework 自带 `csc.exe` + WebView2 构建 `GameBoyCameraManager.exe`。站点资源以嵌入资源打包进 exe，由进程内 HTTP 服务提供给 WebView2；无需浏览器、`start.bat` 或联网。启动后为独立窗口，外部链接交由系统浏览器打开，照片导出沿用 WebView2 下载流程。
- **GitHub Actions**：新增 `.github/workflows/build-desktop.yml`，在 Windows runner 上下载 WebView2 SDK、构建 exe、运行 `--selftest` 检查内嵌资源与 MIME 类型，并上传构建产物。
- **许可证识别**：`LICENSE` 改为标准 MIT 全文；原先混入的 Octicons 声明移至 `THIRD_PARTY_NOTICES.md`，以便 GitHub 正确识别为 MIT。
- **文档**：`README.md` 增加独立桌面版说明与许可证识别说明；`.gitignore` 排除 `dist/` 与 `desktop/sdk/`。
- **已知限制**：尚未在真实 Game Boy Camera 硬件上测试；CI 仅验证内嵌 HTTP 服务与资源，不验证 WebView2 图形窗口的实际渲染。

本文件记录简体中文汉化 Fork 的变更。上游功能与版权归 Marc Robledo 所有。

## Unreleased — 修复本地服务器路径与中文翻译

### 修复

- **`server.ps1` 站点根目录错误**：原脚本使用
  `$site = Join-Path $root "game-boy-camera-manager-main"`，指向一个在本仓库中并不存在的
  子目录，导致启动后始终提示找不到 `index.html`。现改为 `$site = $root`，
  即仓库根目录本身就是网站根目录。
- **`server.ps1` 中文提示乱码**：脚本以 UTF-8 保存，Windows PowerShell 5.1 在无 BOM 时会按
  系统 ANSI 代码页读取并破坏中文。现为脚本加上 UTF-8 BOM，并在开头设置控制台输出编码。
- **`server.ps1` 其他路径相关调整**：错误提示明确指向 `index.html` 缺失；静态响应增加
  `Cache-Control: no-store`，避免修改文件后浏览器仍使用旧缓存。目录穿越防护逻辑保持不变，
  仍会拒绝站点根目录之外的路径。
- **`start.bat`**：补充 `chcp 65001` 让中文提示正常显示；启动前检查 `index.html` 与
  `server.ps1` 是否存在，缺失时给出明确中文提示；所有提示文字改为简体中文。
- **`_()` 翻译函数是空实现**：原实现为 `return str; //to-do`，任何经由 `_()` 输出的
  动态界面文字都保持英文。现改为查询 `TRANSLATIONS` 词典，命中返回简体中文，
  未命中或传入非字符串时原样返回，保证不会因缺词条而报错。
- **`index.html` 保留的内联样式改为样式表**：中文界面所需的中文字体栈并入
  `app/style.css` 的 `--font` 变量，去掉页面内零散的 `<style>` 块。

### 汉化

- 新增 `TRANSLATIONS` 词典（英文原文 → 简体中文），覆盖工具栏、操作按钮、导出菜单、
  设置与编辑对话框的标签与选项、相册标题（A 相册 / B 相册 / 相框 / 特殊相框 / 游戏头像 /
  标题画面 / 已删除 / 其他功能）、`Extras` 面板、图片信息标签，以及图片导入和文件读取
  相关的提示与错误信息。
- 新增 `_translateDocument()`，在 `window.load` 时按词典翻译所有带 `data-translate` 的节点，
  并同时处理 `placeholder` 占位文字。
- 动态文字改为经由 `_()` 输出：`Frame #N`、`Wild frame #N`、`Title screen #N`、
  `Game Face`、`Restore`/`Delete`、相册标题、`Profile ID`、`Unlock all content`，
  以及 `Invalid file`、`Invalid image size, must be 160x144`、
  `Invalid image size, must be 160x224`、`Too many tiles...`、
  `Crop imported image to 128x112?` 等提示。
- 页面标题随地区设置切换时也使用中文（`Game Boy Camera 管理器` / `Pocket Camera 管理器`）。
- 保留英文的内容：Game Boy / DMG / SGB / GBC / SRAM / ROM 等硬件与格式名，
  `Ball 1`、`DJ 1`、`Space Fever` 等游戏内小游戏名，以及 `assets/logo_en.png`、
  `assets/logo_jp.png` 图片内的文字。文件名、变量名、函数名、DOM 选择器、事件名与数据结构未改动。

### 文档

- `README.md`：补充 `server.ps1` 的站点根目录约定，更新目录结构（补充 `app/tiledpalettequant/`
  与 `assets/` 的实际文件），说明汉化方式与已知限制。
- `README-简体中文.txt`：同步启动说明与目录结构要求。
- `index.html`：`og:image` / `twitter:image` 改指向仓库内的 `assets/thumbnail.jpg`，
  使离线本地预览也能取到缩略图；新增 `<html lang="zh-CN">` 与 `<noscript>` 提示。

### 未改动

- 照片解析、SRAM/ROM 数据结构、校验和计算、相框与头像的编码解码、PNG 导出、
  Border 19 相关补丁、Album B 等全部核心逻辑均未修改。
- `LICENSE`（MIT，Copyright (c) 2025 Marc Robledo）、`app/tiledpalettequant/LICENSE`
  与 `app/script.js` 文件头的版权声明原样保留。

### 验证情况

本版本做过的验证仅限于本地环境（详见 README），未在真实 Game Boy Camera 硬件上测试：

- `node --check app/script.js` 通过（语法检查）。
- 启动 `server.ps1` 后用 HTTP 请求确认 `/`、`/index.html`、`/app/script.js`、
  `/app/style.css`、`/app/tiledpalettequant/worker.js`、`/assets/logo_en.png` 均返回 200
  且 MIME 类型正确，不存在的路径返回 404，站点根目录之外的路径返回 403。
- 用 DOM 测试环境加载页面，确认静态文字与动态文字均为简体中文、`_()` 对已知词条返回中文、
  对未知词条返回原文。
- 用构造的空数据 ROM / SRAM 跑通：ROM 导入、各相册渲染、SRAM 照片选择、编辑对话框写入
  （User ID / 名称 / 日期 / 备注 / 相框）、删除与恢复、解锁隐藏内容、ROM 与 SRAM 另存
  （含 Game Boy 全局校验和重算）、相框与照片的 PNG/二进制导出、相框图片导入。
- 未验证：真实硬件存档、所有地区/型号的 ROM、浏览器内的图片量化 Worker 实际效果、
  Border 19 在实机/模拟器中的表现。