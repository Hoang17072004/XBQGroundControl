# Script: Force rebuild with new ONNX Runtime 1.15.1 headers
# Run this after CLOSING VS Code!

$ErrorActionPreference = "Stop"

Write-Host "`n=== FORCE REBUILD WITH NEW HEADERS ===`n" -ForegroundColor Cyan

# Step 1: Clean all cache
Write-Host "[1/4] Cleaning all caches..." -ForegroundColor Yellow

if (Test-Path "build") {
    Remove-Item "build" -Recurse -Force
    Write-Host "  ✓ build/ deleted" -ForegroundColor Green
}

if (Test-Path ".cache") {
    Remove-Item ".cache" -Recurse -Force
    Write-Host "  ✓ .cache/ deleted" -ForegroundColor Green
}

if (Test-Path ".vscode/ipch") {
    Remove-Item ".vscode/ipch" -Recurse -Force
    Write-Host "  ✓ VS Code IntelliSense cache deleted" -ForegroundColor Green
}

# Step 2: Verify headers
Write-Host "`n[2/4] Verifying headers..." -ForegroundColor Yellow
$headerPath = "utilities\onnxruntime\include\onnxruntime_c_api.h"
$apiVersion = Select-String -Path $headerPath -Pattern "#define ORT_API_VERSION\s+(\d+)" | ForEach-Object { $_.Matches.Groups[1].Value }

if ($apiVersion -eq '15') {
    Write-Host "  ✓ ONNX Runtime 1.15.1 headers confirmed (API v15)" -ForegroundColor Green
} else {
    Write-Host "  ✗ Wrong API version: $apiVersion" -ForegroundColor Red
    exit 1
}

# Step 3: Verify DLLs
Write-Host "`n[3/4] Verifying DLLs..." -ForegroundColor Yellow
$ortDll = Get-Item "utilities\onnxruntime\lib\onnxruntime.dll"
$ortVer = $ortDll.VersionInfo.FileVersion

if ($ortVer -like '1.15.*') {
    Write-Host "  ✓ onnxruntime.dll: $ortVer" -ForegroundColor Green
} else {
    Write-Host "  ✗ onnxruntime.dll: $ortVer (expected 1.15.x)" -ForegroundColor Red
}

$dmlDll = Get-Item "utilities\onnxruntime\lib\DirectML.dll"
$dmlVer = $dmlDll.VersionInfo.FileVersion

if ($dmlVer -like '1.8.*') {
    Write-Host "  ✓ DirectML.dll: $dmlVer (Win10 compatible)" -ForegroundColor Green
} else {
    Write-Host "  ⚠ DirectML.dll: $dmlVer" -ForegroundColor Yellow
}

# Step 4: Instructions
Write-Host "`n[4/4] Build instructions:" -ForegroundColor Yellow
Write-Host ""
Write-Host "  1. CMAKE CONFIGURE:" -ForegroundColor White
Write-Host "     cmake -B build -S . -DCMAKE_BUILD_TYPE=Release" -ForegroundColor Cyan
Write-Host ""
Write-Host "  2. BUILD:" -ForegroundColor White
Write-Host "     cmake --build build --config Release" -ForegroundColor Cyan
Write-Host ""
Write-Host "  3. If still getting errors, check include paths in CMake output" -ForegroundColor Gray
Write-Host ""

Write-Host "=== READY TO BUILD ===" -ForegroundColor Green
Write-Host ""
