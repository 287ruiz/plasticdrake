# Servidor local sin dependencias, solo accesible desde esta computadora.
# Uso: powershell -ExecutionPolicy Bypass -File scripts/serve.ps1 [carpeta] [puerto]
param([string]$Dir = '.', [int]$Port = 8080)
$root = (Resolve-Path $Dir).Path.TrimEnd('\', '/')
$mime = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript'; '.mjs'='text/javascript'; '.css'='text/css'; '.json'='application/json'; '.wasm'='application/wasm'
  '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.png'='image/png'; '.webp'='image/webp'; '.gif'='image/gif'; '.svg'='image/svg+xml'; '.mp4'='video/mp4'; '.webm'='video/webm' }
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Output "http://localhost:$Port  (Ctrl+C para terminar)"
try {
  while ($l.IsListening) {
    $c = $l.GetContext(); $r = $c.Response
    try {
      $rel = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart('/')
      $path = [IO.Path]::GetFullPath((Join-Path $root $rel))
      if (Test-Path -LiteralPath $path -PathType Container) { $path = Join-Path $path 'index.html' }
      # nada fuera de la carpeta servida
      $inside = $path.StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)
      if ($inside -and (Test-Path -LiteralPath $path -PathType Leaf)) {
        $b = [IO.File]::ReadAllBytes($path); $t = $mime[[IO.Path]::GetExtension($path).ToLower()]
        $r.ContentType = $(if ($t) { $t } else { 'application/octet-stream' })
        $r.Headers.Add('Cache-Control', 'no-store'); $r.ContentLength64 = $b.Length
        $r.OutputStream.Write($b, 0, $b.Length)
      } else { $r.StatusCode = 404 }
    } catch { try { $r.StatusCode = 500 } catch {} } finally { try { $r.Close() } catch {} }
  }
} finally { $l.Stop() }
