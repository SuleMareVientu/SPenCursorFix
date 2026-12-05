# ==============================================================================
# S Pen Cursor Fix - Build & Package Script (v1.0.1)
# PowerShell Native Version
# ==============================================================================

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Split-Path -Parent $ScriptDir
$OutDir = Join-Path $RootDir "out"
$IdcDir = Join-Path $RootDir "idc_module"

$Version = "1.0.1"
$ModuleVersion = (Select-String -Path (Join-Path $IdcDir "module.prop") -Pattern "^version=(.+)$").Matches[0].Groups[1].Value.TrimStart("v")

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Building S Pen Cursor Fix v$Version" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

if (-not (Test-Path $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir | Out-Null
}

# 1. Run Gradle build
Write-Host "[+] Compiling LSPosed Xposed Module APK..." -ForegroundColor Green
$GradleBat = Join-Path $RootDir "gradlew.bat"
if (-not (Test-Path $GradleBat)) {
    Write-Error "gradlew.bat not found in $RootDir"
}

Push-Location $RootDir; & cmd /c "$GradleBat assembleDebug assembleRelease"; Pop-Location
if ($LASTEXITCODE -ne 0) {
    Write-Error "Gradle build failed with exit code $LASTEXITCODE"
}

# 2. Copy APKs
$DebugApk = Join-Path $RootDir "app\build\outputs\apk\debug\app-debug.apk"
$ReleaseApk = Join-Path $RootDir "app\build\outputs\apk\release\app-release.apk"

if (Test-Path $DebugApk) {
    $DestDebug = Join-Path $OutDir "SPenCursorFix-v$Version-debug.apk"
    Copy-Item -Path $DebugApk -Destination $DestDebug -Force
    Write-Host "[+] Copied debug APK: $DestDebug" -ForegroundColor Green
}

if (Test-Path $ReleaseApk) {
    $DestRelease = Join-Path $OutDir "SPenCursorFix-v$Version-release.apk"
    Copy-Item -Path $ReleaseApk -Destination $DestRelease -Force
    Write-Host "[+] Copied signed release APK: $DestRelease" -ForegroundColor Green
}

# 3. Package KernelSU / Magisk IDC Overlay Module
Write-Host "[+] Packaging KernelSU / Magisk IDC Module..." -ForegroundColor Green
$IdcZip = Join-Path $OutDir "spen_idc_overlay-v$ModuleVersion.zip"
if (Test-Path $IdcZip) { Remove-Item $IdcZip -Force }

$FilesToZip = Get-ChildItem -Path $IdcDir | ForEach-Object { $_.FullName }

Compress-Archive -Path $FilesToZip -DestinationPath $IdcZip -Force
Write-Host "[+] Created IDC module: $IdcZip" -ForegroundColor Green

# 4. Generate Complete Bundle
Write-Host "[+] Generating Complete Release Bundle..." -ForegroundColor Green
$BundleTmp = Join-Path $RootDir "build\bundle_tmp"
if (Test-Path $BundleTmp) { Remove-Item $BundleTmp -Recurse -Force }
New-Item -ItemType Directory -Path $BundleTmp | Out-Null

$ReadmeContent = @"
============================================================
S Pen Cursor Fix for LineageOS for Tablets (Android 16 / AOSP)
Version: $Version
============================================================

COMPONENTS:
1. SPenCursorFix-v$Version-debug.apk (or release)
   - LSPosed Xposed module that hooks InputManagerService.setPointerIcon.
   - Replaces the generic desktop pointer with a solid, density-scaled
     OneUI-style circular hover dot.
   - Provides an in-app Settings UI to adjust color, radius, and allowlist.

2. spen_idc_overlay-v$ModuleVersion.zip
   - KernelSU / Magisk module that configures sec_e-pen as touchScreen
     (system/vendor/product IDC + bind mounts), keeps AOSP palm_rejection_enabled=0,
     and tunes kernel Novatek/input palm rejection sysfs parameters at boot.

INSTALLATION:
1. Install SPenCursorFix-v$Version-release.apk (or debug).
2. In LSPosed Manager, enable the module with scope: "System Framework" (android).
3. In KernelSU or Magisk Manager, flash spen_idc_overlay-v$ModuleVersion.zip (alongside the companion Tab S8 kernel).
4. Reboot the tablet.
============================================================
"@
Set-Content -Path (Join-Path $BundleTmp "README.txt") -Value $ReadmeContent

if (Test-Path (Join-Path $OutDir "SPenCursorFix-v$Version-debug.apk")) {
    Copy-Item -Path (Join-Path $OutDir "SPenCursorFix-v$Version-debug.apk") -Destination $BundleTmp -Force
}
if (Test-Path (Join-Path $OutDir "SPenCursorFix-v$Version-release.apk")) {
    Copy-Item -Path (Join-Path $OutDir "SPenCursorFix-v$Version-release.apk") -Destination $BundleTmp -Force
}
Copy-Item -Path $IdcZip -Destination $BundleTmp -Force

$BundleZip = Join-Path $OutDir "SPenCursorFix-v$Version-Complete-Bundle.zip"
if (Test-Path $BundleZip) { Remove-Item $BundleZip -Force }
Compress-Archive -Path (Join-Path $BundleTmp "*") -DestinationPath $BundleZip -Force
Remove-Item $BundleTmp -Recurse -Force
Write-Host "[+] Created release bundle: $BundleZip" -ForegroundColor Green

# 5. Checksums
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Artifact Checksums (SHA256)" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

Get-ChildItem -Path $OutDir -File | ForEach-Object {
    $Hash = (Get-FileHash -Path $_.FullName -Algorithm SHA256).Hash
    Write-Host "$($_.Name) : $Hash"
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Build Completed Successfully!" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

