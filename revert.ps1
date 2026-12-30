param(
  [string]$RendererDir = (Join-Path $env:LOCALAPPDATA "Programs\Capy\resources\renderer")
)

$ErrorActionPreference = "Stop"
$shell = Join-Path $RendererDir "_shell.html"
$assets = Join-Path $RendererDir "assets"
$backup = Join-Path $RendererDir "_shell.html.bak-capy-wallpaper"

if (Test-Path $backup) {
  Copy-Item $backup $shell -Force
  Remove-Item $backup -Force
  Write-Host "restored _shell.html from backup"
} else {
  $html = Get-Content $shell -Raw -Encoding UTF8
  $html = $html -replace '<link rel="stylesheet" href="/assets/capy-wallpaper\.css"/>', ""
  [System.IO.File]::WriteAllText($shell, $html, [System.Text.UTF8Encoding]::new($false))
  Write-Host "removed stylesheet link from _shell.html"
}

$target = Join-Path $assets "capy-wallpaper.css"
if (Test-Path $target) { Remove-Item $target -Force; Write-Host "removed capy-wallpaper.css" }

Write-Host "Reverted. Restart Capy."
