# GIẢI PHÁP: Dùng ONNX Runtime 1.15.1 với DirectML 1.11

## Vấn đề hiện tại:
- ONNX Runtime 1.14 KHÔNG CÓ C++ API: SetIntraOpNumThreads, GetInputNameAllocated, etc.
- ONNX Runtime 1.17 CÓ API nhưng DirectML 1.15 CHỈ CHO WIN11

## Giải pháp: ONNX Runtime 1.15.1 (DirectML 1.11)

### Bước 1: Download package
```powershell
$url = "https://www.nuget.org/api/v2/package/Microsoft.ML.OnnxRuntime.DirectML/1.15.1"
Invoke-WebRequest $url -OutFile "$env:USERPROFILE\Downloads\onnxruntime-dml-1.15.1.nupkg"
```

### Bước 2: Extract
```powershell
Expand-Archive "$env:USERPROFILE\Downloads\onnxruntime-dml-1.15.1.nupkg" -Destination "$env:USERPROFILE\Downloads\onnxruntime-dml-1.15.1" -Force
```

### Bước 3: Copy DLLs + Headers
```powershell
$src = "$env:USERPROFILE\Downloads\onnxruntime-dml-1.15.1\runtimes\win-x64\native"
$dest = "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib"
Copy-Item "$src\*" -Destination $dest -Force

$headerSrc = "$env:USERPROFILE\Downloads\onnxruntime-dml-1.15.1\build\native\include"
$headerDest = "d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\include"
Remove-Item $headerDest -Recurse -Force
Copy-Item $headerSrc -Destination $headerDest -Recurse -Force
```

### Bước 4: Kiểm tra version
```powershell
cd d:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib
Get-Item DirectML.dll, onnxruntime.dll | Select-Object Name, @{Name='Version';Expression={$_.VersionInfo.FileVersion}}
```

**Kỳ vọng:**
- DirectML: 1.11.x (Có thể support Win10)
- ONNX Runtime: 1.15.1 (Có C++ API mới)

---

## Giải pháp 2: FALLBACK TO OPENCV (KHÔNG DÙNG ONNX RUNTIME)

Nếu không có version nào tương thích Win10, đơn giản hóa bằng cách BỎ DirectML và chỉ dùng OpenCV DNN như GimbalControl.

Sửa YOLODetector.cpp để chỉ dùng OpenCV fallback path, bỏ hết ONNX Runtime code.

