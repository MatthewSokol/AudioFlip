# Converts an image Windows can decode (WebP, JPG, ...) to PNG.
#   powershell -ExecutionPolicy Bypass -File tools/to-png.ps1 -Src in.webp -Dst docs/icons/x.png
#   -Size 400 also scales it to 400x400 (square sources).
param([Parameter(Mandatory)][string]$Src, [Parameter(Mandatory)][string]$Dst, [int]$Size = 0)
Add-Type -AssemblyName PresentationCore
$fs = [IO.File]::OpenRead((Resolve-Path $Src))
try {
    $frame = [Windows.Media.Imaging.BitmapDecoder]::Create($fs, [Windows.Media.Imaging.BitmapCreateOptions]::None,
        [Windows.Media.Imaging.BitmapCacheOption]::OnLoad).Frames[0]
} finally { $fs.Close() }
if ($Size -gt 0) {
    $frame = New-Object Windows.Media.Imaging.TransformedBitmap($frame,
        (New-Object Windows.Media.ScaleTransform(($Size / $frame.PixelWidth), ($Size / $frame.PixelHeight))))
    $frame = [Windows.Media.Imaging.BitmapFrame]::Create($frame)
}
$enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
$enc.Frames.Add($frame)
New-Item -ItemType Directory -Force (Split-Path $Dst) | Out-Null
$out = [IO.File]::Create($Dst)
try { $enc.Save($out) } finally { $out.Close() }
Write-Host "Wrote $Dst"
