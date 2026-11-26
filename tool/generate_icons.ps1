# Renders the PNG launcher icons (Android 7.x fallback, iOS, store listing).
# Uses only System.Drawing, so run it with Windows PowerShell from the project
# root:  powershell -ExecutionPolicy Bypass -File tool\generate_icons.ps1
#
# The geometry matches android/app/src/main/res/drawable/ic_launcher_foreground.xml
# (a 108-unit canvas, of which the middle 72 units are visible once masked).

param([string]$PreviewPath)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot

function New-Color([string]$hex) { [Drawing.ColorTranslator]::FromHtml($hex) }

$blue = New-Color '#1B5BC7'
$teal = New-Color '#12A594'
$white = New-Color '#FFFFFF'

# Draws one icon at 1024px. Shape: 'square' (iOS, store), 'rounded' or 'circle'.
function New-Master([string]$shape) {
    $size = 1024
    $bitmap = New-Object Drawing.Bitmap $size, $size
    $g = [Drawing.Graphics]::FromImage($bitmap)
    $g.SmoothingMode = 'AntiAlias'
    $g.Clear([Drawing.Color]::Transparent)

    $inset = if ($shape -eq 'square') { 0 } else { 48 }
    $side = $size - 2 * $inset
    $background = New-Object Drawing.SolidBrush $blue
    if ($shape -eq 'circle') {
        $g.FillEllipse($background, $inset, $inset, $side, $side)
    } elseif ($shape -eq 'rounded') {
        $d = 360
        $far = $inset + $side - $d
        $path = New-Object Drawing.Drawing2D.GraphicsPath
        $path.AddArc($inset, $inset, $d, $d, 180, 90)
        $path.AddArc($far, $inset, $d, $d, 270, 90)
        $path.AddArc($far, $far, $d, $d, 0, 90)
        $path.AddArc($inset, $far, $d, $d, 90, 90)
        $path.CloseFigure()
        $g.FillPath($background, $path)
    } else {
        $g.FillRectangle($background, 0, 0, $size, $size)
    }

    # Map viewport units 18..90 onto the drawn background.
    $scale = $side / 72
    $g.TranslateTransform($inset, $inset)
    $g.ScaleTransform($scale, $scale)
    $g.TranslateTransform(-18, -18)

    $bubble = New-Object Drawing.Drawing2D.GraphicsPath
    $bubble.AddLine(39, 31, 69, 31)
    $bubble.AddArc(57, 31, 24, 24, 270, 90)
    $bubble.AddLine(81, 43, 81, 58)
    $bubble.AddArc(57, 46, 24, 24, 0, 90)
    $bubble.AddLine(69, 70, 52, 70)
    $bubble.AddLine(52, 70, 38, 80)
    $bubble.AddLine(38, 80, 40, 70)
    $bubble.AddLine(40, 70, 39, 70)
    $bubble.AddArc(27, 46, 24, 24, 90, 90)
    $bubble.AddLine(27, 58, 27, 43)
    $bubble.AddArc(27, 31, 24, 24, 180, 90)
    $bubble.CloseFigure()
    $g.FillPath((New-Object Drawing.SolidBrush $white), $bubble)

    $ink = New-Object Drawing.Pen $blue, 4
    $trailPen = New-Object Drawing.Pen $teal, 3
    foreach ($pen in $ink, $trailPen) {
        $pen.StartCap = 'Round'
        $pen.EndCap = 'Round'
        $pen.LineJoin = 'Round'
    }
    function Add-Letter([scriptblock]$build) {
        $letter = New-Object Drawing.Drawing2D.GraphicsPath
        & $build $letter
        $g.DrawPath($ink, $letter)
        $letter.Dispose()
    }
    # A
    Add-Letter { param($p) $p.AddLine(32, 56, 38, 39); $p.AddLine(38, 39, 44, 56) }
    Add-Letter { param($p) $p.AddLine([single]34.5, 50, [single]41.5, 50) }
    # B
    Add-Letter { param($p) $p.AddLine(49, 39, 49, 56) }
    Add-Letter { param($p) $p.AddLine(49, 39, 54, 39); $p.AddArc([single]49.75, 39, [single]8.5, [single]8.5, 270, 180); $p.AddLine(54, [single]47.5, 49, [single]47.5) }
    Add-Letter { param($p) $p.AddLine(54, [single]47.5, 55, [single]47.5); $p.AddArc([single]50.75, [single]47.5, [single]8.5, [single]8.5, 270, 180); $p.AddLine(55, 56, 49, 56) }
    # C: an open ellipse
    Add-Letter { param($p) $p.AddArc(64, 39, 13, 17, 52, 256) }

    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddBezier(37, 64, 47, 68, 56, 60, 67, 63)
    $g.DrawPath($trailPen, $path)
    $g.FillEllipse((New-Object Drawing.SolidBrush $teal), [single]66.5, [single]59.5, 7, 7)

    $g.Dispose()
    return $bitmap
}

# iOS rejects icons with an alpha channel, hence the -Opaque switch.
function Save-Resized($master, [int]$pixels, [string]$path, [switch]$Opaque) {
    $format = if ($Opaque) { 'Format24bppRgb' } else { 'Format32bppArgb' }
    $target = New-Object Drawing.Bitmap $pixels, $pixels, ([Drawing.Imaging.PixelFormat]::$format)
    $g = [Drawing.Graphics]::FromImage($target)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.CompositingQuality = 'HighQuality'
    $attributes = New-Object Drawing.Imaging.ImageAttributes
    $attributes.SetWrapMode('TileFlipXY')
    $rect = New-Object Drawing.Rectangle 0, 0, $pixels, $pixels
    $g.DrawImage($master, $rect, 0, 0, $master.Width, $master.Height, 'Pixel', $attributes)
    $g.Dispose()
    $target.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    $target.Dispose()
}

$rounded = New-Master 'rounded'
$square = New-Master 'square'

$densities = @{ mdpi = 48; hdpi = 72; xhdpi = 96; xxhdpi = 144; xxxhdpi = 192 }
foreach ($entry in $densities.GetEnumerator()) {
    $path = Join-Path $root "android\app\src\main\res\mipmap-$($entry.Key)\ic_launcher.png"
    Save-Resized $rounded $entry.Value $path
}

$iosDir = Join-Path $root 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
foreach ($file in Get-ChildItem $iosDir -Filter '*.png') {
    $current = [Drawing.Image]::FromFile($file.FullName)
    $pixels = $current.Width
    $current.Dispose()
    Save-Resized $square $pixels $file.FullName -Opaque
}

$branding = Join-Path $root 'docs\branding'
New-Item -ItemType Directory -Force $branding | Out-Null
Save-Resized $square 512 (Join-Path $branding 'play_store_icon_512.png') -Opaque

if ($PreviewPath) {
    # Large circle and rounded masks, plus small sizes to check legibility.
    $circle = New-Master 'circle'
    $sheet = New-Object Drawing.Bitmap 900, 360
    $g = [Drawing.Graphics]::FromImage($sheet)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.Clear((New-Color '#E9ECF1'))
    $g.DrawImage($circle, 20, 30, 300, 300)
    $g.DrawImage($rounded, 340, 30, 300, 300)
    $g.DrawImage($rounded, 690, 50, 96, 96)
    $g.DrawImage($circle, 690, 170, 72, 72)
    $g.DrawImage($rounded, 690, 260, 48, 48)
    $g.Dispose()
    $sheet.Save($PreviewPath, [Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
    $circle.Dispose()
}

$rounded.Dispose()
$square.Dispose()
Write-Output 'Icons generated.'
