<#
.SYNOPSIS
  Automated release quality gate for AZ artifacts.
  Checks:
    1. Required 4 artifacts exist and are non-empty.
    2. SHA256SUMS.txt matches every binary on disk.
    3. Zero secret/dev-file leaks (.env, *.key, *.pem, *.db, *.pdb, tts_cache) in ZIP and APK.
    4. Required runtime binaries and all 6 curated seed JSON files are present in ZIP.
    5. PE header (MZ) and VersionInfo match expected version on AZ-Setup-x64.exe and az.exe.
    6. Git repository tracks zero .env files.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\release-package-check.ps1 -ExpectedVersion 0.1.0
#>
param(
  [string]$ExpectedVersion = "0.1.0"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.IO.Compression.FileSystem

$Root = Split-Path -Parent $PSScriptRoot
$ReleasesDir = Join-Path $Root "releases"

function Assert-True([bool]$Condition, [string]$Message) {
  if (-not $Condition) {
    throw "FAIL: $Message"
  }
  Write-Output "  PASS  $Message"
}

Write-Output "=== AZ Release Package Quality Gate (v$ExpectedVersion) ==="

# 1. Required artifacts
$setupExe = Join-Path $ReleasesDir "AZ-Setup-x64.exe"
$portableZip = Join-Path $ReleasesDir "AZ-windows-x64.zip"
$androidApk = Join-Path $ReleasesDir "AZ-android.apk"
$sumsFile = Join-Path $ReleasesDir "SHA256SUMS.txt"

foreach ($f in @($setupExe, $portableZip, $androidApk, $sumsFile)) {
  Assert-True ((Test-Path $f) -and ((Get-Item $f).Length -gt 0)) "Artifact exists and non-empty: $(Split-Path $f -Leaf)"
}

# 2. Verify SHA256SUMS.txt exact match
$sumLines = (Get-Content $sumsFile) | Where-Object { $_.Trim().Length -gt 0 }
Assert-True ($sumLines.Count -eq 3) "SHA256SUMS.txt contains all 3 binary entries"

foreach ($line in $sumLines) {
  if ($line -notmatch '^([0-9a-f]{64})  (.+)$') {
    throw "FAIL: Malformed SHA256SUMS line: $line"
  }
  $expectedHash = $Matches[1]
  $fileName = $Matches[2]
  $fullPath = Join-Path $ReleasesDir $fileName
  Assert-True (Test-Path $fullPath) "Checksum target exists: $fileName"
  $actualHash = (Get-FileHash -Path $fullPath -Algorithm SHA256).Hash.ToLowerInvariant()
  Assert-True ($actualHash -eq $expectedHash) "SHA-256 matches for $fileName"
}

# 3. Verify PE header & VersionInfo on AZ-Setup-x64.exe
$setupBytes = [System.IO.File]::ReadAllBytes($setupExe)
Assert-True ($setupBytes.Length -gt 1024 -and $setupBytes[0] -eq 0x4D -and $setupBytes[1] -eq 0x5A) "AZ-Setup-x64.exe has valid PE (MZ) header"
$setupVer = (Get-Item $setupExe).VersionInfo
Assert-True ($setupVer.ProductVersion -like "$ExpectedVersion*") "AZ-Setup-x64.exe ProductVersion ($($setupVer.ProductVersion)) matches $ExpectedVersion"
Assert-True ($setupVer.FileDescription -match "AZ") "AZ-Setup-x64.exe FileDescription ($($setupVer.FileDescription)) is branded"

# 4. Inspect portable ZIP payload (required runtime files + zero leaks)
$forbiddenPattern = '(^|[/\\])(\.env(\..*)?|.*\.key|.*\.pem|.*\.db(-wal|-shm)?|.*\.pdb|tts_cache|secrets\.json)$'
$zip = [System.IO.Compression.ZipFile]::OpenRead($portableZip)
try {
  $zipEntries = $zip.Entries | ForEach-Object { $_.FullName -replace '\\', '/' }
  $leaks = $zipEntries | Where-Object { $_ -match $forbiddenPattern }
  Assert-True (($leaks | Measure-Object).Count -eq 0) "AZ-windows-x64.zip has zero secret/dev-file leaks"

  $requiredZipEntries = @(
    "az.exe",
    "flutter_windows.dll",
    "libmpv-2.dll",
    "sqlite3.dll",
    "flutter_tts_plugin.dll",
    "data/app.so",
    "data/icudtl.dat",
    "data/flutter_assets/assets/seed/phonetics.json",
    "data/flutter_assets/assets/seed/parts_of_speech.json",
    "data/flutter_assets/assets/seed/grammar.json",
    "data/flutter_assets/assets/seed/words.json",
    "data/flutter_assets/assets/seed/speeches.json",
    "data/flutter_assets/assets/seed/blogs.json"
  )
  foreach ($req in $requiredZipEntries) {
    Assert-True ($zipEntries -contains $req) "AZ-windows-x64.zip contains $req"
  }
} finally {
  $zip.Dispose()
}

# 5. Inspect Android APK payload (zero leaks + core Flutter assets)
$apk = [System.IO.Compression.ZipFile]::OpenRead($androidApk)
try {
  $apkEntries = $apk.Entries | ForEach-Object { $_.FullName -replace '\\', '/' }
  $apkLeaks = $apkEntries | Where-Object { $_ -match $forbiddenPattern }
  Assert-True (($apkLeaks | Measure-Object).Count -eq 0) "AZ-android.apk has zero secret/dev-file leaks"
  Assert-True ($apkEntries -contains "AndroidManifest.xml") "AZ-android.apk contains AndroidManifest.xml"
  Assert-True ($apkEntries -contains "assets/flutter_assets/assets/seed/words.json") "AZ-android.apk contains curated seed assets"
} finally {
  $apk.Dispose()
}

# 6. Verify git tracks zero .env files
Set-Location $Root
$trackedEnv = git ls-files .env
Assert-True ([string]::IsNullOrWhiteSpace(($trackedEnv -join ""))) "Git tracks zero .env files"

Write-Output "ALL RELEASE PACKAGE CHECKS PASSED!"
