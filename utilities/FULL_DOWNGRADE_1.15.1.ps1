#!/usr/bin/env pwsh
# FULL_DOWNGRADE_1.15.1.ps1 - Replace BOTH ONNX Runtime 1.15.1 + DirectML 1.12.0
# ⚠️ WARNING: MUST RECOMPILE CODE AFTER THIS!

$ErrorActionPreference = "Stop"

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  FULL DOWNGRADE: ONNX 1.15.1 + DML 1.12.0" -ForegroundColor Cyan
Write-Host "  ⚠️  REQUIRES CODE RECOMPILATION!" -ForegroundColor Red
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

$ortDir = "D:\IndiaQGC\qgroundcontrol\utilities\onnxruntime"
$backupDir = "D:\IndiaQGC\qgroundcontrol\utilities\onnxruntime_1.17.1_FULL_BACKUP"

# Confirm
Write-Host "⚠️  WARNING: This will replace EVERYTHING:" -ForegroundColor Yellow
Write-Host "   - ONNX Runtime headers (1.17.1 → 1.15.1)" -ForegroundColor White
Write-Host "   - onnxruntime.dll (1.17.1 → 1.15.1)" -ForegroundColor White
Write-Host "   - onnxruntime.lib (1.17.1 → 1.15.1)" -ForegroundColor White
Write-Host "   - DirectML.dll (1.15.4 → 1.12.0)" -ForegroundColor White
Write-Host ""
Write-Host "YOU MUST RECOMPILE YOUR ENTIRE PROJECT!" -ForegroundColor Red
Write-Host "API changes may cause compile errors!" -ForegroundColor Yellow
Write-Host ""
$confirm = Read-Host "Type 'YES' to continue, anything else to abort"
if ($confirm -ne "YES") {
    Write-Host "Aborted." -ForegroundColor Gray
    exit 0
}

# Backup
Write-Host ""
Write-Host "[1/6] Creating full backup..." -ForegroundColor Yellow
if (Test-Path $backupDir) {
    Write-Host "      Backup exists, skipping..." -ForegroundColor Gray
} else {
    Copy-Item -Recurse $ortDir $backupDir
    Write-Host "      ✓ Backed up to: $backupDir" -ForegroundColor Green
}

# Download ONNX Runtime 1.15.1 DirectML
Write-Host ""
Write-Host "[2/6] Downloading ONNX Runtime 1.15.1 DirectML..." -ForegroundColor Yellow
$ortUrl = "https://www.nuget.org/api/v2/package/Microsoft.ML.OnnxRuntime.DirectML/1.15.1"
$ortZip = "$ortDir\onnxruntime-1.15.1-dml.nupkg"
$ortExtract = "$ortDir\ort-1.15.1-temp"

if (-not (Test-Path $ortZip)) {
    try {
        Invoke-WebRequest -Uri $ortUrl -OutFile $ortZip -UseBasicParsing
        Write-Host "      ✓ Downloaded ONNX Runtime 1.15.1" -ForegroundColor Green
    } catch {
        Write-Host "      ✗ Download failed!" -ForegroundColor Red
        Write-Host "      Manual: https://www.nuget.org/packages/Microsoft.ML.OnnxRuntime.DirectML/1.15.1" -ForegroundColor Yellow
        exit 1
    }
}

# Download DirectML 1.12.0
Write-Host ""
Write-Host "[3/6] Downloading DirectML 1.12.0..." -ForegroundColor Yellow
$dmlUrl = "https://www.nuget.org/api/v2/package/Microsoft.AI.DirectML/1.12.0"
$dmlZip = "$ortDir\directml-1.12.0.nupkg"
$dmlExtract = "$ortDir\dml-1.12.0-temp"

if (-not (Test-Path $dmlZip)) {
    try {
        Invoke-WebRequest -Uri $dmlUrl -OutFile $dmlZip -UseBasicParsing
        Write-Host "      ✓ Downloaded DirectML 1.12.0" -ForegroundColor Green
    } catch {
        Write-Host "      ✗ Download failed!" -ForegroundColor Red
        Write-Host "      Manual: https://www.nuget.org/packages/Microsoft.AI.DirectML/1.12.0" -ForegroundColor Yellow
        exit 1
    }
}

# Extract ONNX Runtime
Write-Host ""
Write-Host "[4/6] Extracting ONNX Runtime..." -ForegroundColor Yellow
if (Test-Path $ortExtract) { Remove-Item -Recurse -Force $ortExtract }
Expand-Archive -Path $ortZip -DestinationPath $ortExtract -Force

# Replace headers
Remove-Item -Recurse -Force "$ortDir\include" -ErrorAction SilentlyContinue
$ortHeaders = Get-ChildItem -Path $ortExtract -Recurse -Directory | Where-Object { $_.Name -eq "include" } | Select-Object -First 1
if ($ortHeaders) {
    Copy-Item -Recurse $ortHeaders.FullName "$ortDir\include"
    Write-Host "      ✓ Headers replaced" -ForegroundColor Green
} else {
    Write-Host "      ✗ Headers not found in package!" -ForegroundColor Red
    exit 1
}

# Replace libs/dlls
$ortRuntimes = Get-ChildItem -Path $ortExtract -Recurse -Directory | Where-Object { 
    $_.FullName -match "win-x64" -and ($_.FullName -match "native" -or $_.Parent.Name -eq "native")
}
if ($ortRuntimes) {
    $ortNative = $ortRuntimes[0]
    Copy-Item -Force "$($ortNative.FullName)\*.dll" "$ortDir\lib\" -ErrorAction SilentlyContinue
    Copy-Item -Force "$($ortNative.FullName)\*.lib" "$ortDir\lib\" -ErrorAction SilentlyContinue
    Write-Host "      ✓ DLLs/LIBs replaced" -ForegroundColor Green
}

# Extract DirectML
Write-Host ""
Write-Host "[5/6] Extracting DirectML 1.12.0..." -ForegroundColor Yellow
if (Test-Path $dmlExtract) { Remove-Item -Recurse -Force $dmlExtract }
Expand-Archive -Path $dmlZip -DestinationPath $dmlExtract -Force

$dmlFile = Get-ChildItem -Path $dmlExtract -Recurse -Filter "DirectML.dll" | Where-Object { 
    $_.DirectoryName -match "x64" -and $_.DirectoryName -notmatch "arm"
} | Select-Object -First 1

if ($dmlFile) {
    Copy-Item -Force $dmlFile.FullName "$ortDir\lib\DirectML.dll"
    Write-Host "      ✓ DirectML.dll replaced" -ForegroundColor Green
} else {
    Write-Host "      ✗ DirectML.dll not found!" -ForegroundColor Red
}

# Verify
Write-Host ""
Write-Host "[6/6] Verifying..." -ForegroundColor Yellow
$apiVer = Select-String -Path "$ortDir\include\onnxruntime_c_api.h" -Pattern "#define ORT_API_VERSION\s+(\d+)" | ForEach-Object { $_.Matches.Groups[1].Value }
Write-Host "      API Version: $apiVer (should be 15)" -ForegroundColor $(if ($apiVer -eq "15") { "Green" } else { "Red" })

$ortDll = Get-Item "$ortDir\lib\onnxruntime.dll"
$dmlDll = Get-Item "$ortDir\lib\DirectML.dll"
Write-Host "      onnxruntime.dll: $([math]::Round($ortDll.Length/1MB, 2)) MB" -ForegroundColor Cyan
Write-Host "      DirectML.dll: $([math]::Round($dmlDll.Length/1MB, 2)) MB" -ForegroundColor Cyan

# Cleanup
Remove-Item -Recurse -Force $ortExtract,$dmlExtract -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   DOWNGRADE COMPLETE!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  CRITICAL NEXT STEPS:" -ForegroundColor Red
Write-Host ""
Write-Host "1. CLEAN BUILD COMPLETELY:" -ForegroundColor Yellow
Write-Host "   Remove-Item -Recurse -Force D:\IndiaQGC\qgroundcontrol\build" -ForegroundColor Gray
Write-Host "   Remove-Item -Recurse -Force D:\IndiaQGC\qgroundcontrol\.qtcreator" -ForegroundColor Gray
Write-Host ""
Write-Host "2. RECOMPILE IN QT CREATOR:" -ForegroundColor Yellow
Write-Host "   - Close Qt Creator" -ForegroundColor Gray
Write-Host "   - Reopen project" -ForegroundColor Gray
Write-Host "   - Run CMake" -ForegroundColor Gray
Write-Host "   - Build All" -ForegroundColor Gray
Write-Host ""
Write-Host "3. FIX COMPILE ERRORS (if any):" -ForegroundColor Yellow
Write-Host "   - API 1.15 may be missing some 1.17 methods" -ForegroundColor Gray
Write-Host "   - May need code adjustments" -ForegroundColor Gray
Write-Host ""
Write-Host "ROLLBACK (if needed):" -ForegroundColor Yellow
Write-Host "  Remove-Item -Recurse -Force '$ortDir'" -ForegroundColor Gray
Write-Host "  Rename-Item '$backupDir' '$ortDir'" -ForegroundColor Gray
Write-Host ""
