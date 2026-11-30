Game Boy Camera Manager 简体中文本地化版

启动：
1. 完整解压压缩包，保持 index.html、app、assets、server.ps1 的相对位置不变。
2. 双击 start.bat（脚本会自动切换到所在目录）。
3. 浏览器会自动打开 http://127.0.0.1:8765/；没有自动打开时请手动访问。
4. 使用期间不要关闭命令窗口，结束时在该窗口按 Ctrl+C。

要求：Windows 10/11、Windows PowerShell、现代浏览器。
不需要 Node.js 或 Python，也不需要联网下载项目文件。

目录结构：
- index.html、app/、assets/ 与 server.ps1 位于同一层目录。
- server.ps1 以自身所在目录作为网站根目录（$site = $root）。

说明：
- 本项目是 Marc Robledo 原项目的非官方简体中文本地化版本。
- 界面文字已尽可能汉化，动态文字通过 app/script.js 中的 _() 词典翻译。
- 硬件与格式名称（Game Boy、DMG、SGB、GBC、SRAM、ROM）、游戏内小游戏名称，
  以及 assets/logo_en.png、logo_jp.png 图片中的文字保留英文。
- 存档内的名称与评论使用 Game Boy Camera 自带字符集，无法输入中文。
- 修改存档或 ROM 前请先备份原文件。
- 请保留根目录 LICENSE 及 app/tiledpalettequant/LICENSE。

详情请阅读 README.md。
上游项目：https://github.com/marcrobledo/game-boy-camera-manager