# SaleBook Windows build script.
# Mirrors .github/workflows/build-windows.yml so you can build the same
# artifact locally on a Windows machine, without GitHub Actions.
#
# Run from the repo root in PowerShell:
#     .\scripts\build_windows.ps1
# Or with a custom output directory:
#     .\scripts\build_windows.ps1 -OutputDir dist

[CmdletBinding()]
param(
    [string]$OutputDir = "dist",
    [switch]$SkipZip
)

$ErrorActionPreference = "Stop"

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Ok($msg)   { Write-Host "    $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "    $msg" -ForegroundColor Yellow }

# --- Sanity ---------------------------------------------------------------
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "flutter is not on PATH. Install Flutter and re-run."
}

Step "1/7 flutter pub get"
flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }

Step "2/7 Generating Hive adapters"
dart run build_runner build --delete-conflicting-outputs
if ($LASTEXITCODE -ne 0) { throw "build_runner failed" }

Step "3/7 Generating localizations"
flutter gen-l10n
if ($LASTEXITCODE -ne 0) { throw "flutter gen-l10n failed" }

# --- Strip firebase_auth ----------------------------------------------------
# firebase_auth 5.2.0's Windows plugin fails to compile on MSVC 14.3x+
# (std::variant error in encodable_value.h). The package is optional for
# Windows users — they can use the app fully offline. We remove it from the
# generated plugin lists before invoking flutter build.
$pluginsCmake = Join-Path $repoRoot "windows/flutter/generated_plugins.cmake"
$registrantCc = Join-Path $repoRoot "windows/flutter/generated_plugin_registrant.cc"

Step "4/7 Stripping firebase_auth from generated plugin files"
if (Test-Path $pluginsCmake) {
    (Get-Content $pluginsCmake) |
        Where-Object { $_ -notmatch 'firebase_auth' } |
        Set-Content $pluginsCmake
    Ok "  cleaned $pluginsCmake"
} else {
    Warn "  $pluginsCmake not found (run flutter build once first to generate it)"
}

if (Test-Path $registrantCc) {
    (Get-Content $registrantCc) |
        Where-Object { $_ -notmatch 'firebase_auth' } |
        Set-Content $registrantCc
    Ok "  cleaned $registrantCc"
} else {
    Warn "  $registrantCc not found (run flutter build once first to generate it)"
}

Step "5/7 flutter build windows --release"
flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build windows failed" }

$releaseDir = Join-Path $repoRoot "build/windows/x64/runner/Release"
if (-not (Test-Path $releaseDir)) {
    throw "Expected build output at $releaseDir but it does not exist."
}

Step "6/7 Packaging release"
$exePath = Join-Path $releaseDir "salebook.exe"
if (Test-Path $exePath) {
    Ok "  executable: $exePath"
} else {
    Warn "  salebook.exe not found at expected path (binary name may differ)"
}

if ($SkipZip) {
    Ok "  skipping zip (per -SkipZip)"
} else {
    if (-not (Test-Path $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir | Out-Null }
    $zipPath = Join-Path $OutputDir "salebook-windows.zip"
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

    if (Get-Command 7z -ErrorAction SilentlyContinue) {
        Push-Location $releaseDir
        7z a $zipPath . -mx=5 | Out-Null
        Pop-Location
    } elseif (Get-Command Compress-Archive -ErrorAction SilentlyContinue) {
        # PowerShell 5+ built-in. Slower than 7z, but always available.
        Compress-Archive -Path (Join-Path $releaseDir "*") -DestinationPath $zipPath -Force
    } else {
        Warn "  no archiver found (7z or Compress-Archive). Skipping zip."
    }

    if (Test-Path $zipPath) {
        Ok "  zip: $zipPath"
    }
}

Step "7/7 Done"
Ok "Build artifacts: $releaseDir"
if (-not $SkipZip -and (Test-Path (Join-Path $OutputDir "salebook-windows.zip"))) {
    Ok "Distributable:  $((Resolve-Path (Join-Path $OutputDir 'salebook-windows.zip')).Path)"
}
