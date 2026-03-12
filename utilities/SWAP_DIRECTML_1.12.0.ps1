#!/usr/bin/env pwsh
# SWAP_DIRECTML_1.12.0.ps1 - Replace DirectML.dll with Win10-compatible 1.12.0

$ErrorActionPreference = "Stop"

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   Replace DirectML.dll with 1.12.0" -ForegroundColor Cyan
Write-Host "   (Keep ONNX Runtime 1.17.1)" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

$ortLib = "D:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib"
$currentDML = "$ortLib\DirectML.dll"

# Backup
Write-Host "[1/4] Backing up current DirectML.dll..." -ForegroundColor Yellow
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "$ortLib\DirectML.dll.backup_$timestamp"
if (Test-Path $currentDML) {
    Copy-Item $currentDML $backupFile
    $oldSize = [math]::Round((Get-Item $currentDML).Length / 1MB, 2)
    Write-Host "      ✓ Backed up: $oldSize MB → $backupFile" -ForegroundColor Green
} else {
    Write-Host "      ✗ DirectML.dll not found!" -ForegroundColor Red
    exit 1
}

# Download DirectML 1.12.0 from NuGet
Write-Host ""
Write-Host "[2/4] Downloading DirectML 1.12.0 from NuGet..." -ForegroundColor Yellow
$nugetUrl = "https://www.nuget.org/api/v2/package/Microsoft.AI.DirectML/1.12.0"
$nugetZip = "$ortLib\DirectML-1.12.0.nupkg"
$extractDir = "$ortLib\DirectML-1.12.0-temp"

if (Test-Path $nugetZip) {
    Write-Host "      Package exists, skipping download..." -ForegroundColor Gray
} else {
    try {
        Invoke-WebRequest -Uri $nugetUrl -OutFile $nugetZip -UseBasicParsing
        Write-Host "      ✓ Downloaded: $([math]::Round((Get-Item $nugetZip).Length/1MB, 2)) MB" -ForegroundColor Green
    } catch {
        Write-Host "      ✗ Download failed!" -ForegroundColor Red
        Write-Host ""
        Write-Host "MANUAL DOWNLOAD:" -ForegroundColor Yellow
        Write-Host "  1. Open: https://www.nuget.org/packages/Microsoft.AI.DirectML/1.12.0" -ForegroundColor White
        Write-Host "  2. Click 'Download package'" -ForegroundColor White
        Write-Host "  3. Save as: $nugetZip" -ForegroundColor White
        Write-Host "  4. Run this script again" -ForegroundColor White
        exit 1
    }
}

# Extract
Write-Host ""
Write-Host "[3/4] Extracting DirectML.dll..." -ForegroundColor Yellow
if (Test-Path $extractDir) { Remove-Item -Recurse -Force $extractDir }
Expand-Archive -Path $nugetZip -DestinationPath $extractDir -Force

# Find x64 DirectML.dll
$dmlFiles = Get-ChildItem -Path $extractDir -Recurse -Filter "DirectML.dll" | Where-Object { 
    $_.DirectoryName -match "x64" -and $_.DirectoryName -notmatch "arm" 
}

if ($dmlFiles.Count -eq 0) {
    Write-Host "      ✗ x64 DirectML.dll not found!" -ForegroundColor Red
    Write-Host "      Files in package:" -ForegroundColor Yellow
    Get-ChildItem -Path $extractDir -Recurse -Filter "*.dll" | Select-Object FullName
    exit 1
}

$dmlDll = $dmlFiles[0]
$newSize = [math]::Round($dmlDll.Length / 1MB, 2)
Write-Host "      ✓ Found: $($dmlDll.DirectoryName | Split-Path -Leaf)\DirectML.dll" -ForegroundColor Green
Write-Host "      Size: $newSize MB" -ForegroundColor Cyan

# Verify Win10 compatible size (should be ~9-11 MB)
if ($newSize -gt 15) {
    Write-Host "      ⚠ WARNING: Size > 15 MB may indicate Win11-only version!" -ForegroundColor Yellow
}

# Replace
Write-Host ""
Write-Host "[4/4] Replacing DirectML.dll..." -ForegroundColor Yellow
Copy-Item -Force $dmlDll.FullName $currentDML
Write-Host "      ✓ Replaced successfully!" -ForegroundColor Green
Write-Host "        Old: $oldSize MB (DirectML 1.15.4 - Win11)" -ForegroundColor Gray
Write-Host "        New: $newSize MB (DirectML 1.12.0 - Win10)" -ForegroundColor Gray

# Cleanup
Remove-Item -Recurse -Force $extractDir -ErrorAction SilentlyContinue

# Summary
Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   SWAP COMPLETE!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "UNCHANGED:" -ForegroundColor Yellow
Write-Host "  ✓ ONNX Runtime 1.17.1 headers" -ForegroundColor Green
Write-Host "  ✓ onnxruntime.dll 1.17.1" -ForegroundColor Green
Write-Host "  ✓ onnxruntime.lib 1.17.1" -ForegroundColor Green
Write-Host ""
Write-Host "CHANGED:" -ForegroundColor Yellow  
Write-Host "  → DirectML.dll: 1.15.4 → 1.12.0" -ForegroundColor Cyan
Write-Host ""
Write-Host "BACKUP:" -ForegroundColor Yellow
Write-Host "  $backupFile" -ForegroundColor Gray
Write-Host ""
Write-Host "NO REBUILD NEEDED - Test directly on Win10!" -ForegroundColor Green
Write-Host ""
Write-Host "RESTORE COMMAND (if needed):" -ForegroundColor Yellow
Write-Host "  Copy-Item '$backupFile' '$currentDML' -Force" -ForegroundColor Gray
Write-Host ""
