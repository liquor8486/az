<#
.SYNOPSIS
  Generate Apple-style AZ app icons (Apple Blue #0071E3 rounded square + bold white centered "AZ")
  for Windows (multi-resolution .ico) and Android (mipmap-* legacy + Adaptive Icon foreground/background).
#>
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $PSScriptRoot

Add-Type @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;

public static class AzIconGenerator {
    private static GraphicsPath CreateRoundedRect(RectangleF bounds, float radius) {
        float d = radius * 2f;
        var path = new GraphicsPath();
        path.AddArc(bounds.X, bounds.Y, d, d, 180, 90);
        path.AddArc(bounds.Right - d, bounds.Y, d, d, 270, 90);
        path.AddArc(bounds.Right - d, bounds.Bottom - d, d, d, 0, 90);
        path.AddArc(bounds.X, bounds.Bottom - d, d, d, 90, 90);
        path.CloseFigure();
        return path;
    }

    private static void DrawCenteredAzText(Graphics g, float canvasSize, float fontSize) {
        string[] fontCandidates = new[] { "Segoe UI", "Arial", "Helvetica", "Microsoft YaHei UI" };
        FontFamily family = FontFamily.GenericSansSerif;
        foreach (var name in fontCandidates) {
            try {
                family = new FontFamily(name);
                break;
            } catch { }
        }

        using (var path = new GraphicsPath()) {
            using (var sf = new StringFormat(StringFormat.GenericTypographic)) {
                sf.Alignment = StringAlignment.Near;
                sf.LineAlignment = StringAlignment.Near;
                sf.FormatFlags = StringFormatFlags.NoWrap;

                // Use GraphicsPath so we can measure exact ink bounding box and center optically!
                path.AddString("AZ", family, (int)FontStyle.Bold, fontSize, new PointF(0, 0), sf);
            }

            RectangleF bounds = path.GetBounds();
            float tx = (canvasSize - bounds.Width) / 2f - bounds.X;
            float ty = (canvasSize - bounds.Height) / 2f - bounds.Y;

            using (var matrix = new Matrix()) {
                matrix.Translate(tx, ty);
                path.Transform(matrix);
            }

            // Crisp pure white fill
            using (var whiteBrush = new SolidBrush(Color.White)) {
                g.FillPath(whiteBrush, path);
            }
        }
    }

    public static Bitmap RenderRoundedSquareIcon(int size, float outerMarginRatio) {
        // Supersample at 4x (min 512px) then downsample for razor-sharp edges
        int hi = Math.Max(512, size * 4);
        using (var hiBmp = new Bitmap(hi, hi, PixelFormat.Format32bppArgb)) {
            using (var g = Graphics.FromImage(hiBmp)) {
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.CompositingQuality = CompositingQuality.HighQuality;
                g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
                g.Clear(Color.Transparent);

                float margin = hi * outerMarginRatio;
                float boxSize = hi - margin * 2f;
                float radius = boxSize * 0.225f;
                var rect = new RectangleF(margin, margin, boxSize, boxSize);

                using (var bgPath = CreateRoundedRect(rect, radius)) {
                    // Subtle Apple-blue vertical depth (#0A84FF -> #0071E3 -> #0062CC)
                    using (var brush = new LinearGradientBrush(
                        new PointF(0, rect.Top),
                        new PointF(0, rect.Bottom),
                        Color.FromArgb(255, 0x0A, 0x84, 0xFF),
                        Color.FromArgb(255, 0x00, 0x62, 0xCC))) {
                        var blend = new ColorBlend();
                        blend.Positions = new[] { 0.0f, 0.48f, 1.0f };
                        blend.Colors = new[] {
                            Color.FromArgb(255, 0x0A, 0x84, 0xFF),
                            Color.FromArgb(255, 0x00, 0x71, 0xE3),
                            Color.FromArgb(255, 0x00, 0x60, 0xC8)
                        };
                        brush.InterpolationColors = blend;
                        g.FillPath(brush, bgPath);
                    }
                }

                // Font size scaled nicely inside rounded square
                float fontSize = boxSize * 0.50f;
                DrawCenteredAzText(g, hi, fontSize);
            }

            if (size == hi) {
                return (Bitmap)hiBmp.Clone();
            }

            var outBmp = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using (var g2 = Graphics.FromImage(outBmp)) {
                g2.SmoothingMode = SmoothingMode.HighQuality;
                g2.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g2.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g2.CompositingQuality = CompositingQuality.HighQuality;
                g2.Clear(Color.Transparent);
                g2.DrawImage(hiBmp, new Rectangle(0, 0, size, size), new Rectangle(0, 0, hi, hi), GraphicsUnit.Pixel);
            }
            return outBmp;
        }
    }

    public static Bitmap RenderAdaptiveForeground(int size) {
        int hi = Math.Max(512, size * 2);
        using (var hiBmp = new Bitmap(hi, hi, PixelFormat.Format32bppArgb)) {
            using (var g = Graphics.FromImage(hiBmp)) {
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.CompositingQuality = CompositingQuality.HighQuality;
                g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
                g.Clear(Color.Transparent);

                // Android Adaptive Icon safe zone is center 66/108 (~61%). Keep AZ cleanly inside!
                float fontSize = hi * 0.34f;
                DrawCenteredAzText(g, hi, fontSize);
            }

            var outBmp = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using (var g2 = Graphics.FromImage(outBmp)) {
                g2.SmoothingMode = SmoothingMode.HighQuality;
                g2.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g2.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g2.CompositingQuality = CompositingQuality.HighQuality;
                g2.Clear(Color.Transparent);
                g2.DrawImage(hiBmp, new Rectangle(0, 0, size, size), new Rectangle(0, 0, hi, hi), GraphicsUnit.Pixel);
            }
            return outBmp;
        }
    }

    public static void SaveMultiSizeIco(string path, int[] sizes) {
        var pngBlobs = new List<byte[]>();
        foreach (int sz in sizes) {
            // Small icons (<= 32px) use tighter margin for crisp legibility in taskbar/titlebar
            float margin = sz <= 32 ? 0.03f : 0.05f;
            using (var bmp = RenderRoundedSquareIcon(sz, margin))
            using (var ms = new MemoryStream()) {
                bmp.Save(ms, ImageFormat.Png);
                pngBlobs.Add(ms.ToArray());
            }
        }

        using (var fs = new FileStream(path, FileMode.Create, FileAccess.Write))
        using (var bw = new BinaryWriter(fs)) {
            // ICONDIR header
            bw.Write((ushort)0); // reserved
            bw.Write((ushort)1); // type: 1 = ICO
            bw.Write((ushort)sizes.Length); // image count

            int offset = 6 + 16 * sizes.Length;
            for (int i = 0; i < sizes.Length; i++) {
                int sz = sizes[i];
                byte dim = sz >= 256 ? (byte)0 : (byte)sz;
                bw.Write(dim);              // width
                bw.Write(dim);              // height
                bw.Write((byte)0);          // color count
                bw.Write((byte)0);          // reserved
                bw.Write((ushort)1);        // color planes
                bw.Write((ushort)32);       // bits per pixel
                bw.Write((uint)pngBlobs[i].Length); // size in bytes
                bw.Write((uint)offset);     // offset
                offset += pngBlobs[i].Length;
            }

            foreach (var blob in pngBlobs) {
                bw.Write(blob);
            }
        }
    }
}
"@ -ReferencedAssemblies System.Drawing

# 1. Windows multi-resolution app_icon.ico
$winIcoPath = Join-Path $Root "windows\runner\resources\app_icon.ico"
[AzIconGenerator]::SaveMultiSizeIco($winIcoPath, @(16, 24, 32, 48, 64, 128, 256))
Write-Output "Generated Windows ICO: $winIcoPath ($((Get-Item $winIcoPath).Length) bytes)"

# 2. Android legacy mipmap-* ic_launcher.png (rounded square)
$androidRes = Join-Path $Root "android\app\src\main\res"
$legacySizes = @{
  "mipmap-mdpi"    = 48
  "mipmap-hdpi"    = 72
  "mipmap-xhdpi"   = 96
  "mipmap-xxhdpi"  = 144
  "mipmap-xxxhdpi" = 192
}
foreach ($kv in $legacySizes.GetEnumerator()) {
  $dir = Join-Path $androidRes $kv.Key
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $out = Join-Path $dir "ic_launcher.png"
  $bmp = [AzIconGenerator]::RenderRoundedSquareIcon($kv.Value, 0.04)
  try {
    $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
  } finally {
    $bmp.Dispose()
  }
  Write-Output "Generated Android legacy icon: $($kv.Key)/ic_launcher.png ($($kv.Value)x$($kv.Value))"
}

# 3. Android Adaptive Icon foreground PNGs (108dp scaled per density)
$fgSizes = @{
  "mipmap-mdpi"    = 108
  "mipmap-hdpi"    = 162
  "mipmap-xhdpi"   = 216
  "mipmap-xxhdpi"  = 324
  "mipmap-xxxhdpi" = 432
}
foreach ($kv in $fgSizes.GetEnumerator()) {
  $dir = Join-Path $androidRes $kv.Key
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $out = Join-Path $dir "ic_launcher_foreground.png"
  $bmp = [AzIconGenerator]::RenderAdaptiveForeground($kv.Value)
  try {
    $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
  } finally {
    $bmp.Dispose()
  }
  Write-Output "Generated Android adaptive foreground: $($kv.Key)/ic_launcher_foreground.png ($($kv.Value)x$($kv.Value))"
}

# 4. Android Adaptive Icon XMLs
$anyDpiDir = Join-Path $androidRes "mipmap-anydpi-v26"
New-Item -ItemType Directory -Force -Path $anyDpiDir | Out-Null
$adaptiveXml = @'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
'@
[System.IO.File]::WriteAllText((Join-Path $anyDpiDir "ic_launcher.xml"), $adaptiveXml, (New-Object System.Text.UTF8Encoding($false)))

$drawableDir = Join-Path $androidRes "drawable"
New-Item -ItemType Directory -Force -Path $drawableDir | Out-Null
$bgXml = @'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <gradient
        android:angle="270"
        android:startColor="#0A84FF"
        android:centerColor="#0071E3"
        android:endColor="#0060C8"
        android:type="linear" />
</shape>
'@
[System.IO.File]::WriteAllText((Join-Path $drawableDir "ic_launcher_background.xml"), $bgXml, (New-Object System.Text.UTF8Encoding($false)))

Write-Output "Generated Android Adaptive Icon XMLs (mipmap-anydpi-v26/ic_launcher.xml + drawable/ic_launcher_background.xml)"
