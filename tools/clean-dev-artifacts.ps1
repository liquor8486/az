<#
.SYNOPSIS
  Safely clean temporary build artifacts while strictly preserving user data,
  .env secrets, dependencies, and (by default) releases/.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\clean-dev-artifacts.ps1 -Preview
  powershell -ExecutionPolicy Bypass -File tools\clean-dev-artifacts.ps1
  powershell -ExecutionPolicy Bypass -File tools\clean-dev-artifacts.ps1 -IncludeReleases
#>
param(
  [switch]$Preview,
  [switch]$IncludeReleases
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Root = Split-Path -Parent $PSScriptRoot
$Targets = @(
  (Join-Path $Root "build"),
  (Join-Path $Root "coverage")
)
if ($IncludeReleases) {
  $Targets += (Join-Path $Root "releases")
}

Write-Output "=== AZ Dev Artifact Cleanup ($(if ($Preview) { 'PREVIEW' } else { 'EXECUTE' })) ==="
Write-Output "Protected (never touched): .env, %APPDATA%\AZ, user databases, source files."

$foundAny = $false
foreach ($t in $Targets) {
  if (Test-Path $t) {
    $foundAny = $true
    $sizeBytes = (Get-ChildItem $t -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    $sizeMB = [math]::Round(($sizeBytes / 1MB), 2)
    if ($Preview) {
      Write-Output "  [PREVIEW] Would remove: $t ($sizeMB MB)"
    } else {
      Remove-Item -Recurse -Force $t
      Write-Output "  [REMOVED] $t ($sizeMB MB)"
    }
  }
}

# Clean any leftover temp test directories under %TEMP%
$tempMatches = Get-ChildItem $env:TEMP -Directory -Filter "AZ_安装测试*" -ErrorAction SilentlyContinue
foreach ($tm in $tempMatches) {
  $foundAny = $true
  if ($Preview) {
    Write-Output "  [PREVIEW] Would remove temp test dir: $($tm.FullName)"
  } else {
    Remove-Item -Recurse -Force $tm.FullName -ErrorAction SilentlyContinue
    Write-Output "  [REMOVED] $($tm.FullName)"
  }
}

if (-not $foundAny) {
  Write-Output "  Nothing to clean."
}
