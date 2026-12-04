Add-Type -AssemblyName System.Drawing

function Add-RoundedRect {
    param($path, [System.Drawing.RectangleF]$rect, [float]$radius)
    $d = $radius * 2
    $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
    $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
    $path.CloseFigure()
}

function New-ArcadeBitmap {
    param([int]$size)

    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $f = $size / 256.0

    # --- dark rounded slab ---
    $pad = 8 * $f
    $rect = New-Object System.Drawing.RectangleF($pad, $pad, ($size - 2 * $pad), ($size - 2 * $pad))
    $bg = New-Object System.Drawing.Drawing2D.GraphicsPath
    Add-RoundedRect $bg $rect (56 * $f)
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0, 0)),
        (New-Object System.Drawing.PointF(0, $size)),
        [System.Drawing.Color]::FromArgb(255, 30, 30, 38),
        [System.Drawing.Color]::FromArgb(255, 14, 14, 19))
    $g.FillPath($bgBrush, $bg)

    $edgePen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 62, 62, 76)), (2.5 * $f)
    $g.DrawPath($edgePen, $bg)

    # --- doorway (arch) ---
    $dw = 104 * $f
    $dh = 148 * $f
    $dx = ($size - $dw) / 2.0
    $dy = ($size - 34 * $f) - $dh
    $rad = $dw / 2.0

    $arch = New-Object System.Drawing.Drawing2D.GraphicsPath
    $arch.AddArc($dx, $dy, $dw, $dw, 180, 180)
    $arch.AddLine(($dx + $dw), ($dy + $rad), ($dx + $dw), ($dy + $dh))
    $arch.AddLine(($dx + $dw), ($dy + $dh), $dx, ($dy + $dh))
    $arch.AddLine($dx, ($dy + $dh), $dx, ($dy + $rad))
    $arch.CloseFigure()

    $doorBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0, $dy)),
        (New-Object System.Drawing.PointF(0, ($dy + $dh))),
        [System.Drawing.Color]::FromArgb(255, 255, 214, 138),
        [System.Drawing.Color]::FromArgb(255, 231, 126, 34))
    $g.FillPath($doorBrush, $arch)

    # --- handle ---
    $hs = 11 * $f
    $hx = $dx + $dw * 0.71 - $hs / 2.0
    $hy = $dy + $dh * 0.60
    $handleBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 26, 22, 16))
    $g.FillEllipse($handleBrush, $hx, $hy, $hs, $hs)

    $g.Dispose()
    return $bmp
}

function Save-Ico {
    param([string]$Path, [int[]]$Sizes)

    $entries = @()
    foreach ($s in $Sizes) {
        $bmp = New-ArcadeBitmap $s
        $ms = New-Object System.IO.MemoryStream
        $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        $entries += , @{ Size = $s; Data = $ms.ToArray() }
        $bmp.Dispose()
        $ms.Dispose()
    }

    $fs = [System.IO.File]::Create($Path)
    $bw = New-Object System.IO.BinaryWriter($fs)
    $bw.Write([UInt16]0)
    $bw.Write([UInt16]1)
    $bw.Write([UInt16]$entries.Count)

    $offset = 6 + 16 * $entries.Count
    foreach ($e in $entries) {
        $d = if ($e.Size -ge 256) { [Byte]0 } else { [Byte]$e.Size }
        $bw.Write($d)
        $bw.Write($d)
        $bw.Write([Byte]0)
        $bw.Write([Byte]0)
        $bw.Write([UInt16]1)
        $bw.Write([UInt16]32)
        $bw.Write([UInt32]$e.Data.Length)
        $bw.Write([UInt32]$offset)
        $offset += $e.Data.Length
    }
    foreach ($e in $entries) { $bw.Write($e.Data) }

    $bw.Flush(); $bw.Close(); $fs.Close()
}

$dir = $PSScriptRoot
Save-Ico -Path (Join-Path $dir 'arcade.ico') -Sizes @(256, 128, 64, 48, 32, 16)

# preview
$prev = New-ArcadeBitmap 256
$prev.Save((Join-Path $dir 'arcade-preview.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$prev.Dispose()

$ico = Get-Item (Join-Path $dir 'arcade.ico')
"icon written: $($ico.FullName)  $($ico.Length) bytes"
