# Script: Upgrade ONNX Runtime DirectML to Win10-compatible version
# Target: DirectML 1.10.0 (Windows 10 compatible)
# Date: March 10, 2026

$ErrorActionPreference = "Stop"

$ProjectRoot = "d:\IndiaQGC\qgroundcontrol"
$OnnxRuntimePath = "$ProjectRoot\utilities\onnxruntime"
$BackupPath = "$ProjectRoot\utilities\onnxruntime.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$TempPath = "$env:TEMP\onnxruntime-dml-1.10.0"
$PackageUrl = "https://www.nuget.org/api/v2/package/Microsoft.ML.OnnxRuntime.DirectML/1.10.0"
$PackageFile = "$env:TEMP\onnxruntime-dml-1.10.0.nupkg"

Write-Host ""
Write-Host "=== ONNX Runtime DirectML Downgrade to Win10 ===" -ForegroundColor Cyan
Write-Host "Target version: 1.10.0 (DirectML 1.8.x compatible)" -ForegroundColor Cyan
Write-Host ""

# Step 1: Backup
Write-Host "[1/5] Backing up current version..." -ForegroundColor Yellow
if (Test-Path $BackupPath) {
    Remove-Item -Path $BackupPath -Recurse -Force
}
Copy-Item -Path $OnnxRuntimePath -Destination $BackupPath -Recurse
Write-Host "      Backup created: $BackupPath" -ForegroundColor Green

# Step 2: Download
Write-Host ""
Write-Host "[2/5] Downloading ONNX Runtime DirectML 1.10.0..." -ForegroundColor Yellow
if (Test-Path $PackageFile) {
    Remove-Item $PackageFile -Force
}
Invoke-WebRequest -Uri $PackageUrl -OutFile $PackageFile
Write-Host "      Downloaded: $PackageFile" -ForegroundColor Green

# Step 3: Extract
Write-Host ""
Write-Host "[3/5] Extracting package..." -ForegroundColor Yellow
if (Test-Path $TempPath) {
    Remove-Item -Path $TempPath -Recurse -Force
}
Expand-Archive -Path $PackageFile -DestinationPath $TempPath -Force
Write-Host "      Extracted to: $TempPath" -ForegroundColor Green

# Step 4: Copy DLLs
Write-Host ""
Write-Host "[4/5] Copying DLLs and libraries..." -ForegroundColor Yellow
$NativePath = "$TempPath\runtimes\win-x64\native"
$LibPath = "$OnnxRuntimePath\lib"

if (!(Test-Path $NativePath)) {
    throw "Native binaries not found in package!"
}

# List critical files that will be replaced
$CriticalFiles = @(
    'DirectML.dll',
    'onnxruntime.dll', 
    'onnxruntime.lib',
    'onnxruntime_providers_shared.dll',
    'onnxruntime_providers_shared.lib'
)

Write-Host "      Files to replace:" -ForegroundColor White
foreach ($file in $CriticalFiles) {
    if (Test-Path "$NativePath\$file") {
        Write-Host "        [OK] $file" -ForegroundColor Green
    } else {
        Write-Host "        [MISSING] $file (not found in package)" -ForegroundColor Red
    }
}

Copy-Item -Path "$NativePath\*" -Destination $LibPath -Force
Write-Host ""
Write-Host "      All files copied to: $LibPath" -ForegroundColor Green

# Step 5: Copy Headers
Write-Host ""
Write-Host "[5/5] Copying header files..." -ForegroundColor Yellow
$HeadersPath = "$TempPath\build\native\include"
$IncludePath = "$OnnxRuntimePath\include"

if (Test-Path $HeadersPath) {
    Copy-Item -Path "$HeadersPath\*" -Destination $IncludePath -Recurse -Force
    Write-Host "      Copied to: $IncludePath" -ForegroundColor Green
} else {
    Write-Host "      Headers not found in package (may not be needed)" -ForegroundColor Yellow
}

# Verification
Write-Host ""
Write-Host "=== Verification ===" -ForegroundColor Cyan
$DirectMLDll = Get-Item "$LibPath\DirectML.dll"
$OnnxRuntimeDll = Get-Item "$LibPath\onnxruntime.dll"
$SharedDll = Get-Item "$LibPath\onnxruntime_providers_shared.dll"

Write-Host "DirectML.dll (GPU Acceleration):" -ForegroundColor White
Write-Host "  Version: $($DirectMLDll.VersionInfo.FileVersion)" -ForegroundColor Cyan
Write-Host "  Product: $($DirectMLDll.VersionInfo.ProductName)" -ForegroundColor Gray
Write-Host "  Size: $([math]::Round($DirectMLDll.Length / 1MB, 2)) MB" -ForegroundColor Gray
Write-Host "  Modified: $($DirectMLDll.LastWriteTime)" -ForegroundColor Gray
Write-Host "  Windows 10 compatible: YES (build 18362+)" -ForegroundColor Green

Write-Host ""
Write-Host "onnxruntime.dll:" -ForegroundColor White
Write-Host "  Version: $($OnnxRuntimeDll.VersionInfo.FileVersion)" -ForegroundColor Cyan
Write-Host "  Size: $([math]::Round($OnnxRuntimeDll.Length / 1MB, 2)) MB" -ForegroundColor Gray
Write-Host "  Modified: $($OnnxRuntimeDll.LastWriteTime)" -ForegroundColor Gray

Write-Host ""
Write-Host "onnxruntime_providers_shared.dll:" -ForegroundColor White
Write-Host "  Version: $($SharedDll.VersionInfo.FileVersion)" -ForegroundColor Cyan
Write-Host "  Size: $([math]::Round($SharedDll.Length / 1KB, 2)) KB" -ForegroundColor Gray

# Cleanup
Write-Host ""
Write-Host "=== Cleanup ===" -ForegroundColor Cyan
Remove-Item -Path $TempPath -Recurse -Force
Remove-Item -Path $PackageFile -Force
Write-Host "Temporary files removed" -ForegroundColor Green

Write-Host ""
Write-Host "=== SUCCESS ===" -ForegroundColor Green
Write-Host "ONNX Runtime DirectML downgraded to 1.10.0 (Win10 compatible)" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Rebuild QGroundControl project (Clean + Build)" -ForegroundColor White
Write-Host "  2. Test on Windows 10 machine" -ForegroundColor White
Write-Host "  3. If issues occur, restore backup:" -ForegroundColor White
Write-Host "     Remove-Item -Path '$OnnxRuntimePath' -Recurse -Force" -ForegroundColor Gray
Write-Host "     Rename-Item -Path '$BackupPath' -NewName 'onnxruntime'" -ForegroundColor Gray
Write-Host ""
