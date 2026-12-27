# Renders assets/branding/icon_shu_full.svg into the PNG launcher icons
# for Android 7 and older (mipmap-*/ic_launcher.png), with Microsoft Edge
# headless. Newer Android versions use the adaptive icon instead.
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."
$svg = Get-Content (Join-Path $root 'assets\branding\icon_shu_full.svg') -Raw -Encoding UTF8
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$tmp = Join-Path $root 'tool\.cache\legacy-icons'
New-Item -ItemType Directory -Force $tmp | Out-Null
$sizes = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
foreach ($density in $sizes.Keys) {
  $px = $sizes[$density]
  # The adaptive canvas is 108 units: show the middle 84 (the mark keeps a
  # margin) at the icon size, with rounded corners like a legacy icon.
  $icon = $svg -replace 'viewBox="0 0 108 108"', 'viewBox="12 12 84 84"' `
    -replace 'width="\d+" height="\d+"', "width=`"$px`" height=`"$px`" style=`"display:block`""
  $html = "<html><body style='margin:0;background:transparent;overflow:hidden'>" +
    "<div style='width:${px}px;height:${px}px;border-radius:$([int]($px*0.18))px;overflow:hidden'>" +
    $icon + "</div></body></html>"
  $page = Join-Path $tmp "$density.html"
  [IO.File]::WriteAllText($page, $html, (New-Object Text.UTF8Encoding $false))
  $png = Join-Path $root "android\app\src\main\res\mipmap-$density\ic_launcher.png"
  $ErrorActionPreference = 'Continue'
  & $edge --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 `
    "--window-size=$px,$px" "--screenshot=$png" ("file:///" + ($page -replace '\\', '/')) 2>$null | Out-Null
  $ErrorActionPreference = 'Stop'
  Start-Sleep -Milliseconds 800
  Write-Output "mipmap-$density/ic_launcher.png ($px px)"
}
