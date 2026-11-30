$ErrorActionPreference = "Stop"

# 输出编码：让中文提示在 Windows 控制台中正常显示
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {
    # 部分受限环境中无法设置控制台编码，忽略即可
}

# 仓库根目录就是网站根目录（index.html / app / assets 直接位于此目录）
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$site = $root
$port = 8765
$address = "127.0.0.1"

if (-not (Test-Path (Join-Path $site "index.html") -PathType Leaf)) {
    Write-Host "[错误] 在以下目录中找不到 index.html：" -ForegroundColor Red
    Write-Host "        $site"
    Write-Host "        请确认 server.ps1 与 index.html 位于同一目录。"
    exit 1
}

$mime = @{
    ".html" = "text/html; charset=utf-8"
    ".htm"  = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".gif"  = "image/gif"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
    ".txt"  = "text/plain; charset=utf-8"
    ".webp" = "image/webp"
    ".woff" = "font/woff"
    ".woff2"= "font/woff2"
    ".ttf"  = "font/ttf"
    ".wasm" = "application/wasm"
    ".mp3"  = "audio/mpeg"
    ".wav"  = "audio/wav"
}

$listener = $null
try {
    # TcpListener avoids HttpListener URL-ACL / "Access is denied" problems.
    $listener = [System.Net.Sockets.TcpListener]::new(
        [System.Net.IPAddress]::Parse($address), $port
    )
    $listener.Start()
} catch {
    Write-Host ""
    Write-Host "[错误] 无法在端口 $port 上启动本地服务器。" -ForegroundColor Red
    Write-Host "该端口可能已被占用，请关闭之前的服务器窗口后重试。"
    Write-Host $_.Exception.Message
    if ($listener) { $listener.Stop() }
    exit 1
}

$url = "http://${address}:$port/"
Write-Host ""
Write-Host "Game Boy Camera 管理器 - 简体中文版" -ForegroundColor Cyan
Write-Host "本地地址：$url"
Write-Host "使用期间请保持本窗口开启。"
Write-Host "按 Ctrl+C 可停止本地服务器。"
Write-Host ""

try {
    Start-Process $url
} catch {
    Write-Host "无法自动打开浏览器，请手动访问以下地址："
    Write-Host $url
}

$siteFull = [System.IO.Path]::GetFullPath($site)
$utf8 = [System.Text.Encoding]::UTF8
$buffer = New-Object byte[] 8192

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $stream = $client.GetStream()
            $stream.ReadTimeout = 5000
            $stream.WriteTimeout = 5000

            # Read HTTP request headers through the blank line.
            $headerBytes = New-Object System.Collections.Generic.List[byte]
            $state = 0
            while ($state -lt 4) {
                $one = $stream.ReadByte()
                if ($one -lt 0) { break }
                $headerBytes.Add([byte]$one)
                if (($state -eq 0 -or $state -eq 2) -and $one -eq 13) {
                    $state++
                } elseif (($state -eq 1 -or $state -eq 3) -and $one -eq 10) {
                    $state++
                } else {
                    $state = 0
                }
                if ($headerBytes.Count -gt 32768) { break }
            }

            $headerText = $utf8.GetString($headerBytes.ToArray())
            $firstLine = ($headerText -split "`r?`n", 2)[0]
            if ($firstLine -notmatch '^(GET|HEAD)\s+(\S+)\s+HTTP/') {
                $body = $utf8.GetBytes("Bad Request")
                $status = "400 Bad Request"
                $contentType = "text/plain; charset=utf-8"
                $sendBody = $true
            } else {
                $method = $Matches[1]
                $requestPath = $Matches[2]
                $pathOnly = ($requestPath -split '\?', 2)[0]
                $relative = [Uri]::UnescapeDataString($pathOnly.TrimStart('/'))
                if ([string]::IsNullOrWhiteSpace($relative)) { $relative = "index.html" }

                $candidate = [System.IO.Path]::GetFullPath(
                    [System.IO.Path]::Combine($siteFull, $relative)
                )
                $inside = $candidate.StartsWith(
                    $siteFull + [System.IO.Path]::DirectorySeparatorChar,
                    [System.StringComparison]::OrdinalIgnoreCase
                ) -or $candidate.Equals($siteFull, [System.StringComparison]::OrdinalIgnoreCase)

                if (-not $inside) {
                    $body = $utf8.GetBytes("Forbidden")
                    $status = "403 Forbidden"
                    $contentType = "text/plain; charset=utf-8"
                } else {
                    if (Test-Path $candidate -PathType Container) {
                        $candidate = Join-Path $candidate "index.html"
                    }
                    if (-not (Test-Path $candidate -PathType Leaf)) {
                        $body = $utf8.GetBytes("Not Found")
                        $status = "404 Not Found"
                        $contentType = "text/plain; charset=utf-8"
                    } else {
                        $body = [System.IO.File]::ReadAllBytes($candidate)
                        $ext = [System.IO.Path]::GetExtension($candidate).ToLowerInvariant()
                        if ($mime.ContainsKey($ext)) {
                            $contentType = $mime[$ext]
                        } else {
                            $contentType = "application/octet-stream"
                        }
                        $status = "200 OK"
                    }
                }
                $sendBody = ($method -ne "HEAD")
            }

            $header = "HTTP/1.1 $status`r`n" +
                      "Content-Type: $contentType`r`n" +
                      "Content-Length: $($body.Length)`r`n" +
                      "Cache-Control: no-store`r`n" +
                      "Connection: close`r`n" +
                      "X-Content-Type-Options: nosniff`r`n`r`n"
            $headerOut = $utf8.GetBytes($header)
            $stream.Write($headerOut, 0, $headerOut.Length)
            if ($sendBody -and $body.Length -gt 0) {
                $stream.Write($body, 0, $body.Length)
            }
            $stream.Flush()
        } catch {
            # A disconnected browser tab should not stop the local server.
            Write-Verbose $_.Exception.Message
        } finally {
            if ($client) { $client.Close() }
        }
    }
} finally {
    if ($listener) { $listener.Stop() }
}
