# Contributing

Thanks for helping improve the Simplified Chinese localization.

## 翻译 / Translation contributions

界面文本统一放在 `app/script.js` 的 `TRANSLATIONS` 词典中（英文原文 → 简体中文）。
新增动态文字时请写成 `_('English text')`，静态文本请在 `index.html` 中直接写中文并保留
`data-translate` 标记。

- Keep translations concise and consistent with the original UI.
- Do not translate file extensions, byte values, memory addresses, code identifiers, or format names unless there is a clear user-facing reason.
- Preserve placeholders, HTML tags, JavaScript expressions, and format tokens exactly.
- When reporting an untranslated string, include the original English text and where it appears.

## Bug reports

Please include:
- Windows version and browser version (for launcher/browser issues).
- The exact steps to reproduce the problem.
- Console errors or a screenshot, if available.
- Whether the issue also occurs in the upstream English project.

## Data safety

Always test with copies of save files and ROMs. Do not submit copyrighted ROMs or personal save data in issues.
