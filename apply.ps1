param(
  [string]$RendererDir = (Join-Path $env:LOCALAPPDATA "Programs\Capy\resources\renderer"),
  [string]$CssPath = (Join-Path $PSScriptRoot "capy-wallpaper.css")
)

$ErrorActionPreference = "Stop"
$shell = Join-Path $RendererDir "_shell.html"
$assets = Join-Path $RendererDir "assets"
$target = Join-Path $assets "capy-wallpaper.css"
$backup = Join-Path $RendererDir "_shell.html.bak-capy-wallpaper"

if (-not (Test-Path $shell)) { throw "Capy renderer shell not found: $shell" }
if (-not (Test-Path $CssPath)) {
  throw "Missing $CssPath. Run: node build-css.mjs <your-wallpaper-image>"
}

if (-not (Test-Path $backup)) {
  Copy-Item $shell $backup
  Write-Host "backup written: $backup"
}

Copy-Item $CssPath $target -Force

$html = Get-Content $shell -Raw -Encoding UTF8
$link = '<link rel="stylesheet" href="/assets/capy-wallpaper.css"/>'
if ($html -notmatch 'capy-wallpaper\.css') {
  $html = $html.Replace("</head>", "$link</head>")
  [System.IO.File]::WriteAllText($shell, $html, [System.Text.UTF8Encoding]::new($false))
  Write-Host "injected stylesheet link into _shell.html"
} else {
  Write-Host "stylesheet link already present"
}

Write-Host "Done. Restart Capy to apply. Revert with revert.ps1."
