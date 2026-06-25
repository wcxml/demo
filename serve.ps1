# Local demo server — accepts any hostname on port 8080 (after hosts setup)
. "$PSScriptRoot\demo-config.ps1"
$Root = $PSScriptRoot

$listener = $null
$boundPrefix = $null

foreach ($prefix in @("http://+:$Port/", "http://localhost:$Port/")) {
    $tryListener = New-Object System.Net.HttpListener
    $tryListener.Prefixes.Add($prefix)
    try {
        $tryListener.Start()
        $listener = $tryListener
        $boundPrefix = $prefix
        break
    } catch {
        Write-Host "Cannot bind $prefix"
    }
}

if (-not $listener) {
    Write-Host ""
    Write-Host "Server failed to start on port $Port."
    Write-Host "1. Close other server windows using port $Port"
    Write-Host "2. Run setup-hosts.bat as Administrator (adds URL permission)"
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Listening: $boundPrefix"
Write-Host "Demo URL:  $DemoUrl"
Write-Host "Press Ctrl+C to stop."

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response

    $path = $request.Url.AbsolutePath
    $localPath = $path

    if ($path -eq "/" -or $path -eq "/index.html") {
        $response.StatusCode = 302
        $response.Headers.Add("Location", "/home")
        $response.Close()
        continue
    }

    if ($path -eq "/home" -or $path -eq "/home/") {
        $localPath = "/index.html"
    }

    $filePath = Join-Path $Root ($localPath.TrimStart("/") -replace "/", [IO.Path]::DirectorySeparatorChar)

    if (-not (Test-Path $filePath -PathType Leaf)) {
        $response.StatusCode = 404
        $bytes = [Text.Encoding]::UTF8.GetBytes("404 Not Found")
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
        $response.Close()
        continue
    }

    $ext = [IO.Path]::GetExtension($filePath).ToLower()
    $mime = @{
        ".html" = "text/html; charset=utf-8"
        ".css"  = "text/css; charset=utf-8"
        ".js"   = "application/javascript; charset=utf-8"
        ".svg"  = "image/svg+xml"
        ".png"  = "image/png"
        ".jpg"  = "image/jpeg"
        ".jpeg" = "image/jpeg"
        ".gif"  = "image/gif"
        ".ico"  = "image/x-icon"
        ".json" = "application/json"
    }
    $contentType = $mime[$ext]
    if (-not $contentType) { $contentType = "application/octet-stream" }

    $bytes = [IO.File]::ReadAllBytes($filePath)
    $response.StatusCode = 200
    $response.ContentType = $contentType
    $response.ContentLength64 = $bytes.Length
    $response.OutputStream.Write($bytes, 0, $bytes.Length)
    $response.Close()
}
