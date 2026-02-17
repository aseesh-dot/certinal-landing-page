$port = 8000
$path = "c:\Users\aseesh.katari\Desktop\Certinal Landing Page"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

Write-Host "Live Server running at http://localhost:$port/" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow

try {
    while ($true) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $requestPath = $request.Url.LocalPath
        if ($requestPath -eq "/") {
            $requestPath = "/index.html"
        }

        $filePath = Join-Path $path $requestPath.TrimStart("/")

        if (Test-Path $filePath -PathType Leaf) {
            $content = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentLength64 = $content.Length
            
            # Set content type
            if ($filePath -match "\.html?$") {
                $response.ContentType = "text/html; charset=utf-8"
            } elseif ($filePath -match "\.css$") {
                $response.ContentType = "text/css; charset=utf-8"
            } elseif ($filePath -match "\.js$") {
                $response.ContentType = "application/javascript; charset=utf-8"
            } elseif ($filePath -match "\.(png|jpg|jpeg|gif|webp|ico)$") {
                $response.ContentType = "image/$($Matches[1])"
                if ($Matches[1] -eq "jpg") { $response.ContentType = "image/jpeg" }
                if ($Matches[1] -eq "ico") { $response.ContentType = "image/x-icon" }
            } elseif ($filePath -match "\.svg$") {
                $response.ContentType = "image/svg+xml"
            } elseif ($filePath -match "\.(woff2?|ttf|eot)$") {
                $response.ContentType = "font/$($Matches[1])"
            }

            $response.OutputStream.Write($content, 0, $content.Length)
        } else {
            $response.StatusCode = 404
            $response.ContentType = "text/html"
            $notFound = [System.Text.Encoding]::UTF8.GetBytes("<h1>404 Not Found</h1>")
            $response.OutputStream.Write($notFound, 0, $notFound.Length)
        }

        $response.OutputStream.Close()
    }
} finally {
    $listener.Stop()
}
