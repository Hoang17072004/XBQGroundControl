# Hướng dẫn Upgrade ONNX Runtime DirectML (Win10 Compatible)

## Cách 1: Download thủ công (ĐƠN GIẢN NHẤT)

### Bước 1: Backup
```powershell
Copy-Item -Path "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime" -Destination "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime.backup.manual" -Recurse
```

### Bước 2: Download package

Mở browser, tải file này:
https://www.nuget.org/api/v2/package/Microsoft.ML.OnnxRuntime.DirectML/1.10.0

Hoặc dùng PowerShell:
```powershell
$url = "https://www.nuget.org/api/v2/package/Microsoft.ML.OnnxRuntime.DirectML/1.10.0"
$output = "$env:USERPROFILE\Downloads\onnxruntime-dml-1.10.0.nupkg"
Invoke-WebRequest -Uri $url -OutFile $output
```

### Bước 3: Extract file .nupkg

```powershell
# File .nupkg chính là file .zip
$zipFile = "$env:USERPROFILE\Downloads\onnxruntime-dml-1.10.0.nupkg"
$extractPath = "$env:USERPROFILE\Downloads\onnxruntime-dml-1.10.0"
Expand-Archive -Path $zipFile -DestinationPath $extractPath -Force
```

### Bước 4: Copy 5 files quan trọng

```powershell
$source = "$env:USERPROFILE\Downloads\onnxruntime-dml-1.10.0\runtimes\win-x64\native"
$dest = "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib"

# Copy 5 files
Copy-Item "$source\DirectML.dll" -Destination $dest -Force
Copy-Item "$source\onnxruntime.dll" -Destination $dest -Force
Copy-Item "$source\onnxruntime.lib" -Destination $dest -Force
Copy-Item "$source\onnxruntime_providers_shared.dll" -Destination $dest -Force
Copy-Item "$source\onnxruntime_providers_shared.lib" -Destination $dest -Force
```

### Bước 5: Verify

```powershell
Get-Item "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib\DirectML.dll" | Select-Object Name, @{Name='Version';Expression={$_.VersionInfo.FileVersion}}
```

Kết quả mong đợi: Version **1.8.x** hoặc **1.9.x** (KHÔNG phải 1.15.x)

---

## Cách 2: Copy từ GimbalControl (NẾU DÙNG ONNX RUNTIME)

Nếu GimbalControl của bạn đã có ONNX Runtime 1.10.0 tương thích Win10:

```powershell
Copy-Item "C:\onnxruntime\runtimes\win-x64\native\*" -Destination "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib\" -Force
```

---

## Sau khi upgrade xong:

### 1. Rebuild project
```powershell  
cd d:\IndiaQGC\qgroundcontrol
cmake --build build --clean-first --config Release
```

### 2. Nếu có vấn đề, restore backup
```powershell
Remove-Item "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime" -Recurse -Force
Rename-Item "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime.backup.manual" "onnxruntime"
```

---

## Kiểm tra version hiện tại:

```powershell
cd d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib
Get-ChildItem DirectML.dll, onnxruntime.dll | Select-Object Name, @{Name='Version';Expression={$_.VersionInfo.FileVersion}}
```

**Hiện tại:** DirectML 1.15.4 (Win11 only)  
**Cần thay:** DirectML 1.8.x-1.9.x (Win10 compatible)
