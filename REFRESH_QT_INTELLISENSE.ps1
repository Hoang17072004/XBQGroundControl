#!/usr/bin/env pwsh
# REFRESH_QT_INTELLISENSE.ps1 - Clear Qt Creator Clangd cache

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   Clear Qt Creator IntelliSense Cache" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = "D:\IndiaQGC\qgroundcontrol"

# 1. Clear .qtcreator cache
if (Test-Path "$projectRoot\.qtcreator") {
    Write-Host "[1/3] Deleting .qtcreator/ cache..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force "$projectRoot\.qtcreator"
    Write-Host "      ✓ Deleted .qtcreator/" -ForegroundColor Green
} else {
    Write-Host "[1/3] .qtcreator/ not found (OK)" -ForegroundColor Gray
}

# 2. Clear Clangd cache in AppData
$clangdCache = "$env:LOCALAPPDATA\QtProject\qtcreator\clangd"
if (Test-Path $clangdCache) {
    Write-Host "[2/3] Deleting Clangd cache in AppData..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force "$clangdCache\*" -ErrorAction SilentlyContinue
    Write-Host "      ✓ Cleared Clangd cache" -ForegroundColor Green
} else {
    Write-Host "[2/3] Clangd cache not found (OK)" -ForegroundColor Gray
}

# 3. Delete compile_commands.json
$compileCommands = Get-ChildItem -Path $projectRoot -Filter "compile_commands.json" -Recurse -ErrorAction SilentlyContinue
if ($compileCommands) {
    Write-Host "[3/3] Deleting compile_commands.json..." -ForegroundColor Yellow
    foreach ($file in $compileCommands) {
        Remove-Item -Force $file.FullName
        Write-Host "      ✓ Deleted $($file.FullName)" -ForegroundColor Green
    }
} else {
    Write-Host "[3/3] compile_commands.json not found (OK)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   CACHE CLEARED!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Yellow
Write-Host "  1. Close Qt Creator" -ForegroundColor White
Write-Host "  2. Reopen Qt Creator" -ForegroundColor White
Write-Host "  3. Wait for Clangd to reindex (~30 seconds)" -ForegroundColor White
Write-Host "  4. Red squiggles should disappear!" -ForegroundColor White
Write-Host ""
Write-Host "TIP: If still red, restart your PC (Clangd process may be stuck)" -ForegroundColor Cyan
Write-Host ""
