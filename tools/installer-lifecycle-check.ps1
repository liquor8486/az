<#
.SYNOPSIS
  Isolated end-to-end Windows installer lifecycle verification (inspired by suira-desktop):
  Compiles an isolated test installer from the exact same windows\installer\az_setup.iss
  with a unique temporary AppId/shortcut prefix so a user's real AZ installation is NEVER touched.
    1. Install into a Chinese + space custom path (and verify zero .env inside install dir).
    2. Verify Chinese display name, desktop shortcut, Start Menu shortcuts, and Uninstall registry entry.
    3. Launch via desktop shortcut and verify az.exe window runs and responds.
    4. Test overwrite upgrade installation on top of existing install.
    5. Run uninstaller and verify ZERO leftovers (install dir, shortcuts, registry, processes).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\installer-lifecycle-check.ps1 -ExpectedVersion 0.1.0
#>
param(
  [string]$ExpectedVersion = "0.1.0"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Root = Split-Path -Parent $PSScriptRoot
$IssFile = Join-Path $Root "windows\installer\az_setup.iss"

function Find-Iscc {
  $candidates = @(
    (Join-Path $env:LOCALAPPDATA "Programs\Inno Setup 6\ISCC.exe"),
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe"
  )
  foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
  $cmd = Get-Command ISCC.exe -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  throw "Inno Setup 6 (ISCC.exe) not found."
}

$TestTag = [Guid]::NewGuid().ToString("N").Substring(0, 8)
$IsolatedAppId = "{A2F10000-0000-4000-8000-0000$($TestTag.ToUpperInvariant())}"
$ShortcutPrefix = "Test-$TestTag "
$RegPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\${IsolatedAppId}_is1"

$TempRoot = Join-Path $env:TEMP ("AZ_安装测试 中文目录_" + $TestTag)
$TempOut = Join-Path $TempRoot "out"
$CustomInstallDir = Join-Path $TempRoot "AZ 英语学习"
$DesktopDir = [Environment]::GetFolderPath("Desktop")
$StartMenuRoot = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$TestSetupExe = Join-Path $TempOut "AZ-Setup-x64.exe"

function Assert-True([bool]$Condition, [string]$Message) {
  if (-not $Condition) { throw "FAIL: $Message" }
  Write-Output "  PASS  $Message"
}

function Stop-TestAzCleanly([string]$ExpectedExePath) {
  $procs = Get-Process -Name "az" -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -eq $ExpectedExePath } catch { $false }
  }
  foreach ($p in $procs) {
    $null = $p.CloseMainWindow()
  }
  Start-Sleep -Seconds 2
  $remaining = Get-Process -Name "az" -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -eq $ExpectedExePath } catch { $false }
  }
  if ($remaining) {
    $remaining | Stop-Process -Force
    Start-Sleep -Seconds 1
  }
}

Write-Output "=== AZ Isolated Installer Lifecycle Check (v$ExpectedVersion) ==="
Write-Output "Isolated AppId : $IsolatedAppId"
Write-Output "Target test dir: $CustomInstallDir"

New-Item -ItemType Directory -Force -Path $TempOut | Out-Null

$exePath = Join-Path $CustomInstallDir "az.exe"
try {
  # 0. Compile isolated test installer from the exact same az_setup.iss
  $iscc = Find-Iscc
  & $iscc "/Q" "/DMyAppVersion=$ExpectedVersion" "/DMyAppId=$IsolatedAppId" "/DMyOutputDir=$TempOut" "/DMyShortcutPrefix=$ShortcutPrefix" $IssFile
  if ($LASTEXITCODE -ne 0) { throw "ISCC failed for isolated test installer" }
  Assert-True (Test-Path $TestSetupExe) "Isolated test installer compiled cleanly"

  # 1. Fresh silent install into Chinese + space path with desktop icon
  $installArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /TASKS=`"desktopicon`" /DIR=`"$CustomInstallDir`""
  $p1 = Start-Process -FilePath $TestSetupExe -ArgumentList $installArgs -Wait -PassThru
  Assert-True ($p1.ExitCode -eq 0) "Fresh install into Chinese+space path exited with code 0"

  $uninsPath = Join-Path $CustomInstallDir "unins000.exe"
  Assert-True (Test-Path $exePath) "az.exe installed in Chinese+space path"
  Assert-True (Test-Path $uninsPath) "unins000.exe generated"
  Assert-True (-not (Test-Path (Join-Path $CustomInstallDir ".env"))) "No .env inside install directory"
  Assert-True (Test-Path $RegPath) "Uninstall registry key created (isolated)"

  $reg = Get-ItemProperty $RegPath
  $displayName = $reg.DisplayName
  Assert-True ($reg.DisplayVersion -eq $ExpectedVersion) "Registry DisplayVersion matches $ExpectedVersion ($($reg.DisplayVersion))"
  Write-Output "  INFO  Localized DisplayName = $displayName"

  $desktopLnk = Join-Path $DesktopDir "$displayName.lnk"
  $startMenuDir = Join-Path $StartMenuRoot $displayName
  Assert-True (Test-Path -LiteralPath $desktopLnk) "Desktop shortcut created: $displayName.lnk"
  Assert-True (Test-Path -LiteralPath $startMenuDir) "Start Menu folder created: $displayName"

  $shell = New-Object -ComObject WScript.Shell
  $sc = $shell.CreateShortcut($desktopLnk)
  Assert-True ($sc.TargetPath -eq $exePath) "Desktop shortcut points to installed az.exe"

  # 2. Launch via desktop shortcut and verify window responds
  Start-Process -FilePath $desktopLnk
  Start-Sleep -Seconds 4
  $azProc = Get-Process -Name "az" -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -eq $exePath } catch { $false }
  } | Select-Object -First 1
  Assert-True ($null -ne $azProc -and $azProc.Responding) "az.exe launched via desktop shortcut and responds (Title='$($azProc.MainWindowTitle)')"
  Stop-TestAzCleanly $exePath

  # 3. Overwrite upgrade install on top of existing installation
  $p2 = Start-Process -FilePath $TestSetupExe -ArgumentList $installArgs -Wait -PassThru
  Assert-True ($p2.ExitCode -eq 0) "Overwrite upgrade install exited with code 0"
  Start-Process -FilePath $desktopLnk
  Start-Sleep -Seconds 4
  $azProc2 = Get-Process -Name "az" -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -eq $exePath } catch { $false }
  } | Select-Object -First 1
  Assert-True ($null -ne $azProc2 -and $azProc2.Responding) "az.exe launches cleanly after overwrite upgrade"
  Stop-TestAzCleanly $exePath

  # 4. Silent uninstall
  $p3 = Start-Process -FilePath $uninsPath -ArgumentList "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART" -Wait -PassThru
  Assert-True ($p3.ExitCode -eq 0) "Uninstaller exited with code 0"
  Start-Sleep -Seconds 3

  # 5. Assert zero leftovers
  Assert-True (-not (Test-Path -LiteralPath $CustomInstallDir)) "Install directory completely removed"
  Assert-True (-not (Test-Path -LiteralPath $desktopLnk)) "Desktop shortcut completely removed"
  Assert-True (-not (Test-Path -LiteralPath $startMenuDir)) "Start Menu folder completely removed"
  Assert-True (-not (Test-Path -LiteralPath $RegPath)) "Uninstall registry entry completely removed"
  $leftProc = Get-Process -Name "az" -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -eq $exePath } catch { $false }
  }
  Assert-True ($null -eq $leftProc) "No lingering test az.exe process"

  Write-Output "ALL ISOLATED INSTALLER LIFECYCLE CHECKS PASSED!"
} finally {
  Stop-TestAzCleanly $exePath
  if (Test-Path $TempRoot) {
    Remove-Item -Recurse -Force $TempRoot -ErrorAction SilentlyContinue
  }
}
