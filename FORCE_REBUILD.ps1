#!/usr/bin/env pwsh
# FORCE_REBUILD.ps1 - Complete clean rebuild for ONNX Runtime header cache issues

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   FORCE REBUILD - Clear All Caches" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = "D:\IndiaQGC\qgroundcontrol"

# 1. Delete build folder
if (Test-Path "$projectRoot\build") {
    Write-Host "[1/5] Deleting build/ folder..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force "$projectRoot\build"
    Write-Host "      ✓ Deleted build/" -ForegroundColor Green
} else {
    Write-Host "[1/5] build/ folder not found (OK)" -ForegroundColor Gray
}

# 2. Delete Qt Creator cache
if (Test-Path "$projectRoot\.qtcreator") {
    Write-Host "[2/5] Deleting .qtcreator/ cache..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force "$projectRoot\.qtcreator"
    Write-Host "      ✓ Deleted .qtcreator/" -ForegroundColor Green
} else {
    Write-Host "[2/5] .qtcreator/ folder not found (OK)" -ForegroundColor Gray
}

# 3. Delete Qt Creator user files
Write-Host "[3/5] Deleting Qt Creator user files..." -ForegroundColor Yellow
$userFiles = Get-ChildItem -Path $projectRoot -Filter "*.user*" -File
if ($userFiles) {
    foreach ($file in $userFiles) {
        Remove-Item -Force $file.FullName
        Write-Host "      ✓ Deleted $($file.Name)" -ForegroundColor Green
    }
} else {
    Write-Host "      No *.user files found" -ForegroundColor Gray
}

# 4. Delete CMakeCache files
Write-Host "[4/5] Deleting CMake cache files..." -ForegroundColor Yellow
$cmakeCaches = Get-ChildItem -Path $projectRoot -Filter "CMakeCache.txt" -Recurse -ErrorAction SilentlyContinue
if ($cmakeCaches) {
    foreach ($cache in $cmakeCaches) {
        Remove-Item -Force $cache.FullName
        Write-Host "      ✓ Deleted $($cache.FullName)" -ForegroundColor Green
    }
} else {
    Write-Host "      No CMakeCache.txt found" -ForegroundColor Gray
}

# 5. Verify ONNX Runtime headers
Write-Host "[5/5] Verifying ONNX Runtime headers..." -ForegroundColor Yellow
$apiVersion = Select-String -Path "$projectRoot\utilities\onnxruntime\include\onnxruntime_c_api.h" -Pattern "#define ORT_API_VERSION" | ForEach-Object { $_.Line }
if ($apiVersion -match "(\d+)") {
    Write-Host "      ✓ API VERSION: $($Matches[1])" -ForegroundColor Green
}

$methodCheck = Select-String -Path "$projectRoot\utilities\onnxruntime\include\onnxruntime_cxx_api.h" -Pattern "SetIntraOpNumThreads" -SimpleMatch
if ($methodCheck) {
    Write-Host "      ✓ SetIntraOpNumThreads method exists" -ForegroundColor Green
} else {
    Write-Host "      ✗ SetIntraOpNumThreads method NOT FOUND!" -ForegroundColor Red
    Write-Host "      Please re-download ONNX Runtime headers!" -ForegroundColor Red
}

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   CLEANUP COMPLETE!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Yellow
Write-Host "  1. Close Qt Creator completely" -ForegroundColor White
Write-Host "  2. Reopen Qt Creator" -ForegroundColor White
Write-Host "  3. Reconfigure CMake project" -ForegroundColor White
Write-Host "  4. Rebuild All" -ForegroundColor White
Write-Host ""
