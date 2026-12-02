# 构建 Game Boy Camera 管理器独立桌面版
# 依赖 .NET Framework 4.8 自带 csc.exe + desktop\sdk 内已解压的 WebView2 SDK
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$site = Split-Path -Parent $here
$sdk  = Join-Path $here 'sdk\pkg'
$out  = Join-Path (Split-Path -Parent $site) 'dist'

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
if (-not (Test-Path $csc)) { throw '找不到 csc.exe，请安装 .NET Framework 4.x' }
if (-not (Test-Path $sdk)) { throw "缺少 WebView2 SDK：$sdk" }
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Path $out | Out-Null }

$extensions = @('.html','.css','.js','.png','.jpg','.jpeg','.gif','.svg','.ico','.webp','.txt','.woff','.woff2','.ttf')
$files = Get-ChildItem -Path $site -Recurse -File | Where-Object {
    $_.FullName -notmatch '\\desktop\\' -and
    $_.FullName -notmatch '\\\.git\\' -and
    $extensions -contains $_.Extension.ToLowerInvariant()
}

$arguments = New-Object System.Collections.Generic.List[string]
$arguments.Add('/nologo')
$arguments.Add('/target:winexe')
$arguments.Add('/platform:anycpu')
$arguments.Add('/optimize+')
$arguments.Add('/utf8output')
$arguments.Add('/out:' + (Join-Path $out 'GameBoyCameraManager.exe'))
$arguments.Add('/reference:' + (Join-Path $sdk 'lib\net462\Microsoft.Web.WebView2.Core.dll'))
$arguments.Add('/reference:' + (Join-Path $sdk 'lib\net462\Microsoft.Web.WebView2.WinForms.dll'))
$arguments.Add('/reference:System.dll')
$arguments.Add('/reference:System.Core.dll')
$arguments.Add('/reference:System.Drawing.dll')
$arguments.Add('/reference:System.Windows.Forms.dll')

$icon = Join-Path $here 'app.ico'
if (Test-Path $icon) { $arguments.Add('/win32icon:' + $icon) }
else { Write-Host '       未找到 app.ico，使用默认图标' }

foreach ($file in $files) {
    $relative = $file.FullName.Substring($site.Length).TrimStart('\').Replace('\','/')
    $arguments.Add('/resource:' + $file.FullName + ',site/' + $relative)
}
Write-Host ("[1/3] 收集站点资源：共 " + $files.Count + " 个文件")

$arguments.Add((Join-Path $here 'Program.cs'))
$arguments.Add((Join-Path $here 'EmbeddedServer.cs'))

Write-Host '[2/3] 调用 csc 编译...'
$output = & $csc $arguments.ToArray() 2>&1
$code = $LASTEXITCODE
if ($output) { $output | ForEach-Object { Write-Host $_ } }
if ($code -ne 0) { throw "编译失败，退出码 $code" }

Write-Host '[3/3] 复制 WebView2 运行时依赖...'
Copy-Item (Join-Path $sdk 'lib\net462\Microsoft.Web.WebView2.Core.dll') $out -Force
Copy-Item (Join-Path $sdk 'lib\net462\Microsoft.Web.WebView2.WinForms.dll') $out -Force
Copy-Item (Join-Path $sdk 'runtimes\win-x64\native\WebView2Loader.dll') $out -Force

$exe = Join-Path $out 'GameBoyCameraManager.exe'
Write-Host ''
Write-Host ('构建完成：' + $exe + '  (' + [math]::Round((Get-Item $exe).Length / 1KB) + ' KB)')
