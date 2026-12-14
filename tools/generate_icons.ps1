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
    $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::White, 23.04)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    foreach ($y in @(34,61)) {
        $points = [System.Drawing.PointF[]]@(
            [System.Drawing.PointF]::new((256+14*5.12),(256+($y+18)*5.12)),
            [System.Drawing.PointF]::new(512,(256+$y*5.12)),
            [System.Drawing.PointF]::new((256+86*5.12),(256+($y+18)*5.12)))
        $graphics.DrawLines($pen, $points)
    }
    $purple = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml('#5B16E8'))
    $diamond = [System.Drawing.PointF[]]@(
        [System.Drawing.PointF]::new(512,256), [System.Drawing.PointF]::new(558.08,307.2),
        [System.Drawing.PointF]::new(512,358.4), [System.Drawing.PointF]::new(465.92,307.2))
    $graphics.FillPolygon($purple, $diamond)
    $output = [System.Drawing.Bitmap]::new($Size,$Size)
    $resizer = [System.Drawing.Graphics]::FromImage($output)
    $resizer.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $resizer.DrawImage($bitmap,0,0,$Size,$Size)
    $output.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $resizer.Dispose(); $output.Dispose(); $purple.Dispose(); $pen.Dispose(); $graphics.Dispose(); $bitmap.Dispose()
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
$launchDirectory = Join-Path $projectRoot 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
Write-AthoxIcon (Join-Path $launchDirectory 'LaunchImage.png') 168
Write-AthoxIcon (Join-Path $launchDirectory 'LaunchImage@2x.png') 336
Write-AthoxIcon (Join-Path $launchDirectory 'LaunchImage@3x.png') 504
Write-Output 'Athox icons generated.'
