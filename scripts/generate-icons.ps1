Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$sizes = @{mdpi=48; hdpi=72; xhdpi=96; xxhdpi=144; xxxhdpi=192}
foreach ($density in $sizes.Keys) {
    $size = $sizes[$density]
    $bitmap = [System.Drawing.Bitmap]::new($size, $size)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.Clear([System.Drawing.ColorTranslator]::FromHtml('#126e69'))
    $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    foreach ($offset in @(0, 0.16, 0.32)) {
        $points = @(
            [System.Drawing.PointF]::new($size * 0.18, $size * (0.30 + $offset)),
            [System.Drawing.PointF]::new($size * 0.50, $size * (0.16 + $offset)),
            [System.Drawing.PointF]::new($size * 0.82, $size * (0.30 + $offset)),
            [System.Drawing.PointF]::new($size * 0.50, $size * (0.44 + $offset))
        )
        $graphics.FillPolygon($brush, [System.Drawing.PointF[]]$points)
    }
    $file = Join-Path $root "android/app/src/main/res/mipmap-$density/ic_launcher.png"
    $bitmap.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $brush.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}
