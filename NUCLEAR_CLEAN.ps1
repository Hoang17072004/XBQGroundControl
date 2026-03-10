# FORCE CLEAN AND RECONFIGURE
# Run this script, then close Qt Creator, then reopen and build

Write-Host "`n=== NUCLEAR CLEAN ===" -ForegroundColor Red
Write-Host "This will delete ALL build artifacts and caches`n" -ForegroundColor Yellow

cd d:\IndiaQGC\qgroundcontrol

# 1. Delete build folder
if (Test-Path "build") {
    Write-Host "[1/5] Deleting build folder..." -ForegroundColor Yellow
    Remove-Item "build" -Recurse -Force
    Write-Host "      Done" -ForegroundColor Green
}

# 2. Delete CMake cache files
Write-Host "[2/5] Deleting CMake cache files..." -ForegroundColor Yellow
Get-ChildItem -Recurse -Filter "CMakeCache.txt" -ErrorAction SilentlyContinue | Remove-Item -Force
Get-ChildItem -Recurse -Filter "CMakeFiles" -Directory -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force
Write-Host "      Done" -ForegroundColor Green

# 3. Delete Qt Creator user files
Write-Host "[3/5] Deleting Qt Creator user files..." -ForegroundColor Yellow
Get-ChildItem -Filter "*.user*" -ErrorAction SilentlyContinue | Remove-Item -Force
Write-Host "      Done" -ForegroundColor Green

# 4. Verify headers and DLLs
Write-Host "[4/5] Verifying installation..." -ForegroundColor Yellow

$apiVersion = Select-String -Path "utilities\onnxruntime\include\onnxruntime_c_api.h" -Pattern "#define ORT_API_VERSION\s+(\d+)" | ForEach-Object { $_.Matches.Groups[1].Value }
if ($apiVersion -eq '15') {
    Write-Host "      Headers: API v15 (ONNX Runtime 1.15.x) " -NoNewline
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "      Headers: API v$apiVersion " -NoNewline
    Write-Host "ERROR!" -ForegroundColor Red
    exit 1
}

$ortDll = Get-Item "utilities\onnxruntime\lib\onnxruntime.dll"
$ortVer = $ortDll.VersionInfo.FileVersion
Write-Host "      onnxruntime.dll: $ortVer " -NoNewline
if ($ortVer -like '1.15.*') {
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "WARNING" -ForegroundColor Yellow
}

$dmlDll = Get-Item "utilities\onnxruntime\lib\DirectML.dll"
$dmlVer = $dmlDll.VersionInfo.FileVersion
Write-Host "      DirectML.dll: $dmlVer " -NoNewline
if ($dmlVer -like '1.8.*') {
    Write-Host "OK (Win10 compatible)" -ForegroundColor Green
} else {
    Write-Host "WARNING" -ForegroundColor Yellow
}

# 5. Create new build directory
Write-Host "[5/5] Creating fresh build directory..." -ForegroundColor Yellow
New-Item -Path "build" -ItemType Directory -Force | Out-Null
Write-Host "      Done" -ForegroundColor Green

Write-Host "`n=== SUCCESS ===" -ForegroundColor Green
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Cyan
Write-Host "  1. Close Qt Creator completely (if open)" -ForegroundColor White
Write-Host "  2. Open Qt Creator" -ForegroundColor White  
Write-Host "  3. Open project: d:\IndiaQGC\qgroundcontrol\CMakeLists.txt" -ForegroundColor White
Write-Host "  4. Configure project (it will use the fresh build folder)" -ForegroundColor White
Write-Host "  5. Build" -ForegroundColor White
Write-Host ""
Write-Host "If errors persist, check the include directories in CMake configuration output." -ForegroundColor Gray
Write-Host ""
