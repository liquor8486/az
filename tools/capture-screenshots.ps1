<#
.SYNOPSIS
  Launch the compiled Windows Release az.exe and capture 3 real product screenshots
  into docs/screenshots/:
    1. desktop-home.png       (Home top dashboard & curated seed overview)
    2. desktop-tts-studio.png (Home scrolled to Edge Neural TTS & Slow Listening Studio)
    3. desktop-profile.png    (Personal Center: profile, stats, sync, update checker)

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\capture-screenshots.ps1
#>
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName System.Drawing

Add-Type @"
using System;
using System.Drawing;
using System.Runtime.InteropServices;

public static class AzWinCapture {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT {
        public int Left;
        public int Top;
        public int Right;
        public int Bottom;
    }

    [DllImport("user32.dll")]
    public static extern bool SetProcessDpiAwarenessContext(IntPtr value);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("dwmapi.dll")]
    public static extern int DwmGetWindowAttribute(IntPtr hwnd, int dwAttribute, out RECT pvAttribute, int cbAttribute);

    [DllImport("user32.dll")]
    public static extern bool PrintWindow(IntPtr hwnd, IntPtr hdcBlt, uint nFlags);

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern bool SetCursorPos(int X, int Y);

    [DllImport("user32.dll")]
    public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);

    [DllImport("user32.dll")]
    public static extern void mouse_event(uint dwFlags, int dx, int dy, int dwData, UIntPtr dwExtraInfo);

    public const uint MOUSEEVENTF_LEFTDOWN = 0x0002;
    public const uint MOUSEEVENTF_LEFTUP = 0x0004;
    public const uint MOUSEEVENTF_WHEEL = 0x0800;
    public const byte VK_NEXT = 0x22; // PageDown
    public const uint KEYEVENTF_KEYUP = 0x0002;
    public const int SW_RESTORE = 9;
    public const int DWMWA_EXTENDED_FRAME_BOUNDS = 9;
    public const uint PW_RENDERFULLCONTENT = 0x00000002;

    public static void CaptureWindow(IntPtr hwnd, string outPath) {
        SetProcessDpiAwarenessContext(new IntPtr(-4)); // PER_MONITOR_AWARE_V2
        RECT rect;
        if (!GetWindowRect(hwnd, out rect)) {
            throw new Exception("GetWindowRect failed");
        }
        int width = rect.Right - rect.Left;
        int height = rect.Bottom - rect.Top;
        if (width <= 0 || height <= 0) {
            throw new Exception("Invalid window dimensions: " + width + "x" + height);
        }

        using (var fullBmp = new Bitmap(width, height, System.Drawing.Imaging.PixelFormat.Format32bppArgb)) {
            using (var g = Graphics.FromImage(fullBmp)) {
                IntPtr hdc = g.GetHdc();
                try {
                    bool ok = PrintWindow(hwnd, hdc, PW_RENDERFULLCONTENT);
                    if (!ok) {
                        PrintWindow(hwnd, hdc, 0);
                    }
                } finally {
                    g.ReleaseHdc(hdc);
                }
            }

            // Crop invisible Windows 11 drop-shadow border using DWM extended frame bounds
            RECT frameRect;
            int hr = DwmGetWindowAttribute(hwnd, DWMWA_EXTENDED_FRAME_BOUNDS, out frameRect, Marshal.SizeOf(typeof(RECT)));
            if (hr == 0) {
                int cropX = Math.Max(0, frameRect.Left - rect.Left);
                int cropY = Math.Max(0, frameRect.Top - rect.Top);
                int cropW = Math.Min(width - cropX, frameRect.Right - frameRect.Left);
                int cropH = Math.Min(height - cropY, frameRect.Bottom - frameRect.Top);
                if (cropW > 200 && cropH > 200) {
                    using (var cropped = fullBmp.Clone(new Rectangle(cropX, cropY, cropW, cropH), fullBmp.PixelFormat)) {
                        cropped.Save(outPath, System.Drawing.Imaging.ImageFormat.Png);
                        return;
                    }
                }
            }
            fullBmp.Save(outPath, System.Drawing.Imaging.ImageFormat.Png);
        }
    }

    public static void ScrollWindowDown(IntPtr hwnd, int ticks) {
        SetProcessDpiAwarenessContext(new IntPtr(-4));
        RECT rect;
        if (GetWindowRect(hwnd, out rect)) {
            int cx = rect.Left + (int)((rect.Right - rect.Left) * 0.65);
            int cy = rect.Top + (int)((rect.Bottom - rect.Top) * 0.55);
            SetForegroundWindow(hwnd);
            System.Threading.Thread.Sleep(200);
            SetCursorPos(cx, cy);
            System.Threading.Thread.Sleep(100);
            // Focus the right-hand scrollable pane first
            mouse_event(MOUSEEVENTF_LEFTDOWN, 0, 0, 0, UIntPtr.Zero);
            System.Threading.Thread.Sleep(40);
            mouse_event(MOUSEEVENTF_LEFTUP, 0, 0, 0, UIntPtr.Zero);
            System.Threading.Thread.Sleep(150);
            for (int i = 0; i < ticks; i++) {
                mouse_event(MOUSEEVENTF_WHEEL, 0, 0, -240, UIntPtr.Zero);
                System.Threading.Thread.Sleep(90);
            }
            // Fallback PageDown key
            keybd_event(VK_NEXT, 0, 0, UIntPtr.Zero);
            System.Threading.Thread.Sleep(40);
            keybd_event(VK_NEXT, 0, KEYEVENTF_KEYUP, UIntPtr.Zero);
        }
    }
}
"@ -ReferencedAssemblies System.Drawing

$Root = Split-Path -Parent $PSScriptRoot
$ExePath = Join-Path $Root "build\windows\x64\runner\Release\az.exe"
$OutDir = Join-Path $Root "docs\screenshots"
if (!(Test-Path $ExePath)) {
  throw "az.exe not found at $ExePath. Run flutter build windows --release first."
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

function Wait-ForWindow([System.Diagnostics.Process]$Proc) {
  for ($i = 0; $i -lt 50; $i++) {
    $Proc.Refresh()
    if ($Proc.HasExited) { throw "az.exe exited prematurely with code $($Proc.ExitCode)" }
    if ($Proc.MainWindowHandle -ne [IntPtr]::Zero) {
      return $Proc.MainWindowHandle
    }
    Start-Sleep -Milliseconds 200
  }
  throw "Timed out waiting for az.exe window handle"
}

function Close-App([System.Diagnostics.Process]$Proc) {
  if ($Proc -and -not $Proc.HasExited) {
    $null = $Proc.CloseMainWindow()
    Start-Sleep -Seconds 1
    $Proc.Refresh()
    if (-not $Proc.HasExited) {
      $Proc.Kill()
      Start-Sleep -Milliseconds 500
    }
  }
}

# 1: Capture Home top (/home) — cloud-white Apple light aesthetic
Write-Output "Capturing desktop-home.png..."
$pHome = Start-Process -FilePath $ExePath -ArgumentList "--route=/home", "--theme=light" -WorkingDirectory $env:TEMP -PassThru
try {
  $hwnd = Wait-ForWindow $pHome
  [AzWinCapture]::ShowWindow($hwnd, [AzWinCapture]::SW_RESTORE) | Out-Null
  Start-Sleep -Seconds 3

  $homePng = Join-Path $OutDir "desktop-home.png"
  [AzWinCapture]::CaptureWindow($hwnd, $homePng)
  Write-Output "Saved $homePng"
} finally {
  Close-App $pHome
}

# 2: Capture Home modules & dark macOS aesthetic (/home?focus=tts --theme=dark)
Write-Output "Capturing desktop-tts-studio.png..."
$pTts = Start-Process -FilePath $ExePath -ArgumentList "--route=/home", "--theme=dark" -WorkingDirectory $env:TEMP -PassThru
try {
  $hwnd = Wait-ForWindow $pTts
  [AzWinCapture]::ShowWindow($hwnd, [AzWinCapture]::SW_RESTORE) | Out-Null
  Start-Sleep -Seconds 3

  $ttsPng = Join-Path $OutDir "desktop-tts-studio.png"
  [AzWinCapture]::CaptureWindow($hwnd, $ttsPng)
  Write-Output "Saved $ttsPng"
} finally {
  Close-App $pTts
}

# 3: Capture Personal Center (/profile --theme=light)
Write-Output "Capturing desktop-profile.png..."
$pProf = Start-Process -FilePath $ExePath -ArgumentList "--route=/profile", "--theme=light" -WorkingDirectory $env:TEMP -PassThru
try {
  $hwnd = Wait-ForWindow $pProf
  [AzWinCapture]::ShowWindow($hwnd, [AzWinCapture]::SW_RESTORE) | Out-Null
  Start-Sleep -Seconds 3

  $profPng = Join-Path $OutDir "desktop-profile.png"
  [AzWinCapture]::CaptureWindow($hwnd, $profPng)
  Write-Output "Saved $profPng"
} finally {
  Close-App $pProf
}

Get-ChildItem $OutDir -Filter "desktop-*.png" | Select-Object Name, Length, LastWriteTime
