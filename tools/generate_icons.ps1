# Reproducible vector rasterization; no external service or dependencies.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$projectRoot = Split-Path $PSScriptRoot -Parent
function Write-AthoxIcon([string]$Path, [int]$Size, [bool]$Round = $false) {
    $canvasSize = 1024
    $bitmap = [System.Drawing.Bitmap]::new($canvasSize, $canvasSize)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.Clear([System.Drawing.Color]::Black)
    if ($Round) {
        $graphics.Clear([System.Drawing.Color]::Transparent)
        $graphics.FillEllipse([System.Drawing.Brushes]::Black, 0, 0, 1024, 1024)
    }
    # Símbolo oficial (brand/symbol.svg): viewBox 266 265 1400 1400 dentro de una caja de 600px.
    $k = 600.0/1400.0
    function P([double]$x,[double]$y){ [System.Drawing.PointF]::new([single](212+($x-266)*$k),[single](212+($y-265)*$k)) }
    $outer = [System.Drawing.Pen]::new([System.Drawing.Color]::White, 22)
    $inner = [System.Drawing.Pen]::new([System.Drawing.Color]::White, 14)
    foreach ($pn in @($outer,$inner)) { $pn.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Miter; $pn.MiterLimit = 10 }
    $graphics.DrawLines($outer, [System.Drawing.PointF[]]@((P 309 1476),(P 966 455),(P 1622 1476)))
    $graphics.DrawLines($inner, [System.Drawing.PointF[]]@((P 564 1476),(P 966 772),(P 1368 1476)))
    $purple = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml("#5B16E8"))
    $graphics.FillPolygon($purple, [System.Drawing.PointF[]]@((P 968 1095),(P 1143 1270),(P 968 1445),(P 793 1270)))
    $output = [System.Drawing.Bitmap]::new($Size,$Size)
    $resizer = [System.Drawing.Graphics]::FromImage($output)
    $resizer.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $resizer.DrawImage($bitmap,0,0,$Size,$Size)
    $output.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $resizer.Dispose(); $output.Dispose(); $purple.Dispose(); $outer.Dispose(); $inner.Dispose(); $graphics.Dispose(); $bitmap.Dispose()
}
$densities = @{mdpi=48; hdpi=72; xhdpi=96; xxhdpi=144; xxxhdpi=192}
foreach ($density in $densities.Keys) {
    $directory = Join-Path $projectRoot "android/app/src/main/res/mipmap-$density"
    Write-AthoxIcon (Join-Path $directory 'ic_launcher.png') $densities[$density]
    Write-AthoxIcon (Join-Path $directory 'ic_launcher_round.png') $densities[$density] $true
}
$iconDirectory = Join-Path $projectRoot 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
$catalog = Get-Content (Join-Path $iconDirectory 'Contents.json') -Raw | ConvertFrom-Json
foreach ($item in $catalog.images) {
    $dimension = [double]($item.size -split 'x')[0] * [double]($item.scale -replace 'x','')
    Write-AthoxIcon (Join-Path $iconDirectory $item.filename) ([int]$dimension)
}
Write-AthoxIcon (Join-Path $projectRoot 'brand/app-icon.png') 1024
Write-AthoxIcon (Join-Path $projectRoot 'brand/app-icon-round.png') 1024 $true
Write-AthoxIcon (Join-Path $projectRoot 'site/icon.png') 512 $true
$launchDirectory = Join-Path $projectRoot 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
Write-AthoxIcon (Join-Path $launchDirectory 'LaunchImage.png') 168
Write-AthoxIcon (Join-Path $launchDirectory 'LaunchImage@2x.png') 336
Write-AthoxIcon (Join-Path $launchDirectory 'LaunchImage@3x.png') 504
Write-Output 'Athox icons generated.'
