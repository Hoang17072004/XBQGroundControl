#!/usr/bin/env pwsh
# SWAP_DIRECTML_ONLY.ps1 - Replace only DirectML.dll with Win10-compatible version

$ErrorActionPreference = "Stop"

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   Swap DirectML.dll to Win10 Version" -ForegroundColor Cyan
Write-Host "   (Keep ONNX Runtime 1.17.1 unchanged)" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = "D:\IndiaQGC\qgroundcontrol"
$ortLib = "$projectRoot\utilities\onnxruntime\lib"
$currentDML = "$ortLib\DirectML.dll"

# Backup current DirectML.dll
Write-Host "[1/5] Backing up current DirectML.dll..." -ForegroundColor Yellow
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "$ortLib\DirectML.dll.1.15.4_backup_$timestamp"
if (Test-Path $currentDML) {
    Copy-Item $currentDML $backupFile
    $currentSize = [math]::Round((Get-Item $currentDML).Length / 1MB, 2)
    Write-Host "      ✓ Backed up: DirectML.dll ($currentSize MB)" -ForegroundColor Green
    Write-Host "      → $backupFile" -ForegroundColor Gray
} else {
    Write-Host "      ✗ DirectML.dll not found!" -ForegroundColor Red
    exit 1
}

# Download DirectML 1.13.1 (Win10 compatible, known stable)
Write-Host ""
Write-Host "[2/5] Downloading DirectML 1.13.1 (Win10 compatible)..." -ForegroundColor Yellow

# DirectML 1.13.1 from NuGet package
$nugetUrl = "https://www.nuget.org/api/v2/package/Microsoft.AI.DirectML/1.13.1"
$nugetZip = "$ortLib\DirectML-1.13.1.nupkg"
$extractDir = "$ortLib\DirectML-1.13.1-temp"

if (Test-Path $nugetZip) {
    Write-Host "      Package already exists, skipping download..." -ForegroundColor Gray
} else {
    try {
        Write-Host "      Downloading from NuGet..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri $nugetUrl -OutFile $nugetZip -UseBasicParsing
        Write-Host "      ✓ Downloaded: $nugetZip" -ForegroundColor Green
    } catch {
        Write-Host "      ✗ Download failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        Write-Host "MANUAL DOWNLOAD REQUIRED:" -ForegroundColor Yellow
        Write-Host "  Option A - NuGet Package:" -ForegroundColor White
        Write-Host "    1. Open: https://www.nuget.org/packages/Microsoft.AI.DirectML/1.13.1" -ForegroundColor Gray
        Write-Host "    2. Click 'Download package' on right side" -ForegroundColor Gray
        Write-Host "    3. Save as: $nugetZip" -ForegroundColor Gray
        Write-Host ""
        Write-Host "  Option B - Direct DLL:" -ForegroundColor White
        Write-Host "    1. Download ONNX Runtime 1.13.1 DirectML from:" -ForegroundColor Gray
        Write-Host "       https://github.com/microsoft/onnxruntime/releases/tag/v1.13.1" -ForegroundColor Gray
        Write-Host "    2. Extract and copy DirectML.dll to: $currentDML" -ForegroundColor Gray
        Write-Host ""
        exit 1
    }
}

# Extract NuGet package (it's just a zip)
Write-Host ""
Write-Host "[3/5] Extracting DirectML.dll from package..." -ForegroundColor Yellow
if (Test-Path $extractDir) {
    Remove-Item -Recurse -Force $extractDir
}
Expand-Archive -Path $nugetZip -DestinationPath $extractDir -Force

# Find DirectML.dll (usually in bin/x64-win/)
$dmlFiles = Get-ChildItem -Path $extractDir -Recurse -Filter "DirectML.dll"
if ($dmlFiles.Count -eq 0) {
    Write-Host "      ✗ DirectML.dll not found in package!" -ForegroundColor Red
    Write-Host "      Package structure:" -ForegroundColor Yellow
    Get-ChildItem -Path $extractDir -Recurse | Select-Object FullName | Format-Table -AutoSize
    exit 1
}

# Find x64 version (skip ARM64)
$dmlDll = $dmlFiles | Where-Object { $_.DirectoryName -match "x64" } | Select-Object -First 1
if (-not $dmlDll) {
    $dmlDll = $dmlFiles[0]  # Fallback to first found
}

Write-Host "      ✓ Found: $($dmlDll.FullName)" -ForegroundColor Green
$newSize = [math]::Round($dmlDll.Length / 1MB, 2)
Write-Host "      Size: $newSize MB" -ForegroundColor Cyan

# Verify size (DirectML 1.13-1.14 should be ~9-12 MB for Win10)
if ($newSize -lt 8 -or $newSize -gt 15) {
    Write-Host "      ⚠ Unexpected size for DirectML 1.13.1!" -ForegroundColor Yellow
    Write-Host "      Expected: 9-12 MB, Got: $newSize MB" -ForegroundColor Yellow
}

# Replace DirectML.dll
Write-Host ""
Write-Host "[4/5] Replacing DirectML.dll..." -ForegroundColor Yellow
Copy-Item -Force $dmlDll.FullName $currentDML
Write-Host "      ✓ Replaced: $currentDML" -ForegroundColor Green
Write-Host "        Old: $currentSize MB (DirectML 1.15.4 - Win11)" -ForegroundColor Gray
Write-Host "        New: $newSize MB (DirectML 1.13.1 - Win10)" -ForegroundColor Gray

# Cleanup
Write-Host ""
Write-Host "[5/5] Cleaning up..." -ForegroundColor Yellow
Remove-Item -Recurse -Force $extractDir -ErrorAction SilentlyContinue
Write-Host "      ✓ Temporary files removed" -ForegroundColor Green

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   DirectML.dll SWAP COMPLETE!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "SUMMARY:" -ForegroundColor Yellow
Write-Host "  ✓ ONNX Runtime 1.17.1 headers: UNCHANGED" -ForegroundColor Green
Write-Host "  ✓ onnxruntime.dll: UNCHANGED" -ForegroundColor Green
Write-Host "  ✓ DirectML.dll: REPLACED with 1.13.1 (Win10)" -ForegroundColor Green
Write-Host "  ✓ Backup: $backupFile" -ForegroundColor Cyan
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Yellow
Write-Host "  1. NO NEED to rebuild! Just run on Win10" -ForegroundColor White
Write-Host "  2. Test YOLO detection on Windows 10 machine" -ForegroundColor White
Write-Host "  3. Check for runtime errors in console" -ForegroundColor White
Write-Host ""
Write-Host "IF ERRORS OCCUR:" -ForegroundColor Yellow
Write-Host "  Restore backup:" -ForegroundColor White
Write-Host "    Copy-Item '$backupFile' '$currentDML' -Force" -ForegroundColor Gray
Write-Host ""
Write-Host "EXPECTED BEHAVIOR:" -ForegroundColor Cyan
Write-Host "  ✓ Should work if ONNX Runtime only uses basic DirectML APIs" -ForegroundColor White
Write-Host "  ✗ May crash if using DirectML 1.15-specific features" -ForegroundColor White
Write-Host ""
