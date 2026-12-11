<#
.SYNOPSIS
  Build AZ Windows (Installer + Portable ZIP) and Android (APK) release artifacts,
  and generate releases/SHA256SUMS.txt.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\build-release.ps1 -Version 0.1.0 -BuildNumber 1
  powershell -ExecutionPolicy Bypass -File tools\build-release.ps1 -Version 0.1.0 -SkipAndroid
#>
param(
  [string]$Version = "0.1.0",
  [int]$BuildNumber = 1,
  [switch]$SkipChecks,
  [switch]$SkipWindows,
  [switch]$SkipAndroid
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Root = Split-Path -Parent $PSScriptRoot
$ReleasesDir = Join-Path $Root "releases"
Set-Location $Root

function Find-Iscc {
  $candidates = @(
    (Join-Path $env:LOCALAPPDATA "Programs\Inno Setup 6\ISCC.exe"),
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe"
  )
  foreach ($c in $candidates) {
    if (Test-Path $c) { return $c }
  }
  $cmd = Get-Command ISCC.exe -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  throw "Inno Setup 6 (ISCC.exe) not found. Install via: winget install --id JRSoftware.InnoSetup -e"
}

if (-not $SkipChecks) {
  Write-Output "=== [1/5] Static analysis & unit tests ==="
  flutter analyze
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  flutter test
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

New-Item -ItemType Directory -Force -Path $ReleasesDir | Out-Null

if (-not $SkipWindows) {
  Write-Output "=== [2/5] Building Windows Release ($Version+$BuildNumber) ==="
  flutter build windows --release --build-name=$Version --build-number=$BuildNumber
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

  Write-Output "=== [3/5] Packaging Portable ZIP & Inno Setup Installer ==="
  $releaseOut = Join-Path $Root "build\windows\x64\runner\Release"
  $zipPath = Join-Path $ReleasesDir "AZ-windows-x64.zip"
  if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
  Compress-Archive -Path (Join-Path $releaseOut "*") -DestinationPath $zipPath -CompressionLevel Optimal

  $iscc = Find-Iscc
  $issFile = Join-Path $Root "windows\installer\az_setup.iss"
  & $iscc "/DMyAppVersion=$Version" $issFile
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

if (-not $SkipAndroid) {
  Write-Output "=== [4/5] Building Android Release APK ($Version+$BuildNumber) ==="
  if (-not $env:JAVA_HOME -and (Test-Path "C:\src\jdk-21")) { $env:JAVA_HOME = "C:\src\jdk-21" }
  if (-not $env:ANDROID_HOME -and (Test-Path "C:\src\android-sdk")) {
    $env:ANDROID_HOME = "C:\src\android-sdk"
    $env:ANDROID_SDK_ROOT = "C:\src\android-sdk"
  }
  $env:GRADLE_OPTS = "-Djava.net.useSystemProxies=true"

  flutter build apk --release --build-name=$Version --build-number=$BuildNumber
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

  Copy-Item -Force (Join-Path $Root "build\app\outputs\flutter-apk\app-release.apk") (Join-Path $ReleasesDir "AZ-android.apk")
}

Write-Output "=== [5/5] Generating releases/SHA256SUMS.txt ==="
$orderedNames = @("AZ-Setup-x64.exe", "AZ-windows-x64.zip", "AZ-android.apk")
$lines = New-Object System.Collections.Generic.List[string]
foreach ($name in $orderedNames) {
  $full = Join-Path $ReleasesDir $name
  if (Test-Path $full) {
    $hash = (Get-FileHash -Path $full -Algorithm SHA256).Hash.ToLowerInvariant()
    $lines.Add("$hash  $name")
  }
}
if ($lines.Count -eq 0) {
  throw "No release artifacts found in $ReleasesDir"
}
$sumsPath = Join-Path $ReleasesDir "SHA256SUMS.txt"
[System.IO.File]::WriteAllText($sumsPath, (($lines -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))

Write-Output "Done! Artifacts in $ReleasesDir :"
Get-ChildItem $ReleasesDir | Format-Table Name, @{Label="Size(MB)";Expression={[math]::Round($_.Length / 1MB, 2)}}, LastWriteTime -AutoSize
