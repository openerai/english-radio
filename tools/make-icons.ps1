# Generates PWA / apple-touch icons with System.Drawing (Windows PowerShell 5.1).
# Run:  powershell -ExecutionPolicy Bypass -File tools\make-icons.ps1
Add-Type -AssemblyName System.Drawing

$outDir = Join-Path $PSScriptRoot "..\icons"
New-Item -ItemType Directory -Force $outDir | Out-Null

function New-Icon([int]$size, [string]$path) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

    # background: diagonal gradient (full bleed - iOS/Android apply their own mask)
    $rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
    $c1 = [System.Drawing.Color]::FromArgb(255, 26, 38, 58)
    $c2 = [System.Drawing.Color]::FromArgb(255, 10, 14, 22)
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $c1, $c2, 55.0)
    $g.FillRectangle($bg, $rect)

    $accent = [System.Drawing.Color]::FromArgb(255, 77, 163, 255)
    $cx = $size * 0.5
    $cy = $size * 0.62

    # three broadcast arcs opening upward
    for ($i = 1; $i -le 3; $i++) {
        $r = $size * (0.10 * $i + 0.05)
        $alpha = [int](255 - ($i - 1) * 55)
        $col = [System.Drawing.Color]::FromArgb($alpha, $accent.R, $accent.G, $accent.B)
        $pen = New-Object System.Drawing.Pen($col, [float]($size * 0.052))
        $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $pen.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
        $g.DrawArc($pen, [float]($cx - $r), [float]($cy - $r), [float]($r * 2), [float]($r * 2), 202.0, 136.0)
        $pen.Dispose()
    }

    # emitter dot
    $dot = $size * 0.075
    $sb  = New-Object System.Drawing.SolidBrush($accent)
    $g.FillEllipse($sb, [float]($cx - $dot), [float]($cy - $dot), [float]($dot * 2), [float]($dot * 2))

    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    "{0}  ({1}x{1})" -f (Split-Path $path -Leaf), $size
}

foreach ($s in 32, 180, 192, 512) {
    New-Icon $s (Join-Path $outDir ("icon-{0}.png" -f $s))
}
