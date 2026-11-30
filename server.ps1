$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$site = Join-Path $root "game-boy-camera-manager-main"
$port = 8765
$address = "127.0.0.1"

if (-not (Test-Path (Join-Path $site "index.html") -PathType Leaf)) {
    Write-Host "[ERROR] Cannot find index.html in:" -ForegroundColor Red
    Write-Host "        $site"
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
    Write-Host "[ERROR] Could not start local server on port $port." -ForegroundColor Red
    Write-Host "The port may already be in use. Close any previous server window."
    Write-Host $_.Exception.Message
    if ($listener) { $listener.Stop() }
    exit 1
}

$url = "http://${address}:$port/"
Write-Host ""
Write-Host "Game Boy Camera Manager - Simplified Chinese" -ForegroundColor Cyan
Write-Host "Local address: $url"
Write-Host "Keep this window open while using the app."
Write-Host "Press Ctrl+C to stop the server."
Write-Host ""

try {
    Start-Process $url
} catch {
    Write-Host "Could not open the browser automatically. Open this address manually:"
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
