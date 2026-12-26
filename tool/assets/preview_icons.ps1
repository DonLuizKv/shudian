# Renders both icon proposals with a round launcher mask, large and at
# 48 px, into tool/.cache/preview/icons.png (uses Microsoft Edge headless).
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."
$dir = Join-Path $root 'tool\.cache\preview'
New-Item -ItemType Directory -Force $dir | Out-Null

$shu = Get-Content (Join-Path $root 'assets\branding\icon_shu_full.svg') -Raw -Encoding UTF8
$shelf = Get-Content (Join-Path $root 'assets\branding\icon_shelf_full.svg') -Raw -Encoding UTF8
$big = '<div style="width:432px;height:432px;border-radius:50%;overflow:hidden">'
$small = '<div style="width:48px;height:48px;border-radius:50%;overflow:hidden"><div style="transform:scale(0.111);transform-origin:0 0">'
$safe = '<div style="position:absolute;left:96px;top:96px;width:264px;height:264px;border:1px dashed #888;border-radius:50%"></div>'
$html = @"
<html><body style="margin:0;background:#777;display:flex;gap:24px;padding:24px;align-items:center">
<div style="position:relative">$big$shu</div>$safe</div>
<div style="position:relative">$big$shelf</div>$safe</div>
<div style="display:flex;flex-direction:column;gap:12px">$small$shu</div></div>$small$shelf</div></div></div>
</body></html>
"@
$page = Join-Path $dir 'icons.html'
[IO.File]::WriteAllText($page, $html, (New-Object Text.UTF8Encoding $false))
$ErrorActionPreference = 'Continue'
$edge ="${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
& $edge --headless=new --disable-gpu --hide-scrollbars --window-size=1060,480 `
  "--screenshot=$dir\icons.png" ("file:///" + ($page -replace '\\', '/')) 2>$null | Out-Null
Start-Sleep -Seconds 2
Write-Output "$dir\icons.png"
