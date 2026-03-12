#!/usr/bin/env pwsh
# DOWNGRADE_TO_1.16.3.ps1 - Downgrade ONNX Runtime to Win10-compatible version

$ErrorActionPreference = "Stop"

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   Downgrade ONNX Runtime to 1.16.3" -ForegroundColor Cyan
Write-Host "   (Win10 Compatible with DirectML 1.14)" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = "D:\IndiaQGC\qgroundcontrol"
$utilDir = "$projectRoot\utilities"
$ortDir = "$utilDir\onnxruntime"
$backupDir = "$utilDir\onnxruntime_1.17.1_backup"

# Download URL for ONNX Runtime 1.16.3 with DirectML
$downloadUrl = "https://github.com/microsoft/onnxruntime/releases/download/v1.16.3/onnxruntime-win-x64-gpu-dml-1.16.3.zip"
$zipFile = "$utilDir\onnxruntime-1.16.3-dml.zip"
$extractDir = "$utilDir\onnxruntime-1.16.3-extract"

Write-Host "[1/7] Creating backup of current ONNX Runtime 1.17.1..." -ForegroundColor Yellow
if (Test-Path $backupDir) {
    Write-Host "      Backup already exists, skipping..." -ForegroundColor Gray
} else {
    Copy-Item -Recurse -Force $ortDir $backupDir
    Write-Host "      ✓ Backed up to: $backupDir" -ForegroundColor Green
}

Write-Host ""
Write-Host "[2/7] Downloading ONNX Runtime 1.16.3 DirectML (~60 MB)..." -ForegroundColor Yellow
if (Test-Path $zipFile) {
    Write-Host "      File already exists, skipping download..." -ForegroundColor Gray
} else {
    try {
        Invoke-WebRequest -Uri $downloadUrl -OutFile $zipFile -UseBasicParsing
        Write-Host "      ✓ Downloaded: $zipFile" -ForegroundColor Green
    } catch {
        Write-Host "      ✗ Download failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        Write-Host "MANUAL DOWNLOAD:" -ForegroundColor Yellow
        Write-Host "  1. Open: $downloadUrl" -ForegroundColor White
        Write-Host "  2. Save to: $zipFile" -ForegroundColor White
        Write-Host "  3. Run this script again" -ForegroundColor White
        exit 1
    }
}

Write-Host ""
Write-Host "[3/7] Extracting archive..." -ForegroundColor Yellow
if (Test-Path $extractDir) {
    Remove-Item -Recurse -Force $extractDir
}
Expand-Archive -Path $zipFile -DestinationPath $extractDir -Force
Write-Host "      ✓ Extracted to: $extractDir" -ForegroundColor Green

# Find extracted folder (usually onnxruntime-win-x64-gpu-dml-1.16.3)
$extractedFolder = Get-ChildItem -Path $extractDir -Directory | Select-Object -First 1

Write-Host ""
Write-Host "[4/7] Replacing headers..." -ForegroundColor Yellow
Remove-Item -Recurse -Force "$ortDir\include"
Copy-Item -Recurse -Force "$($extractedFolder.FullName)\include" "$ortDir\include"
Write-Host "      ✓ Headers replaced" -ForegroundColor Green

Write-Host ""
Write-Host "[5/7] Replacing libraries..." -ForegroundColor Yellow
Remove-Item -Force "$ortDir\lib\*.lib" -ErrorAction SilentlyContinue
Remove-Item -Force "$ortDir\lib\*.dll" -ErrorAction SilentlyContinue
Copy-Item -Force "$($extractedFolder.FullName)\lib\*" "$ortDir\lib\"
Write-Host "      ✓ Libraries replaced" -ForegroundColor Green

Write-Host ""
Write-Host "[6/7] Verifying installation..." -ForegroundColor Yellow

# Check API version
$apiVersion = Select-String -Path "$ortDir\include\onnxruntime_c_api.h" -Pattern "#define ORT_API_VERSION\s+(\d+)" | ForEach-Object { $_.Matches.Groups[1].Value }
Write-Host "      API Version: $apiVersion" -ForegroundColor $(if ($apiVersion -eq "16") { "Green" } else { "Yellow" })

# Check DLL sizes
$ortDll = Get-Item "$ortDir\lib\onnxruntime.dll"
$dmlDll = Get-Item "$ortDir\lib\DirectML.dll"
Write-Host "      onnxruntime.dll: $([math]::Round($ortDll.Length/1MB, 2)) MB" -ForegroundColor Cyan
Write-Host "      DirectML.dll: $([math]::Round($dmlDll.Length/1MB, 2)) MB (should be ~9-12 MB for Win10)" -ForegroundColor Cyan

# Check if DirectML is Win10 compatible (size < 15 MB usually means 1.14 or earlier)
if ($dmlDll.Length -lt 15MB) {
    Write-Host "      ✓ DirectML appears to be Win10 compatible!" -ForegroundColor Green
} else {
    Write-Host "      ⚠ DirectML size > 15MB - may still be Win11 only!" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[7/7] Cleaning up temporary files..." -ForegroundColor Yellow
Remove-Item -Recurse -Force $extractDir -ErrorAction SilentlyContinue
# Keep zip file for future use
Write-Host "      ✓ Cleanup complete (kept .zip file)" -ForegroundColor Green

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   DOWNGRADE COMPLETE!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Yellow
Write-Host "  1. Clean build directory:" -ForegroundColor White
Write-Host "     Remove-Item -Recurse -Force $projectRoot\build" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Rebuild project in Qt Creator:" -ForegroundColor White
Write-Host "     - Clean All" -ForegroundColor Gray
Write-Host "     - Run CMake" -ForegroundColor Gray
Write-Host "     - Build All" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. Test on Windows 10 machine" -ForegroundColor White
Write-Host ""
Write-Host "ROLLBACK (if needed):" -ForegroundColor Yellow
Write-Host "  Remove-Item -Recurse -Force $ortDir" -ForegroundColor Gray
Write-Host "  Rename-Item $backupDir $ortDir" -ForegroundColor Gray
Write-Host ""
