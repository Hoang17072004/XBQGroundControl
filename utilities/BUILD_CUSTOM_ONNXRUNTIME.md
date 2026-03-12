# BUILD ONNX RUNTIME 1.17.1 WITH DIRECTML 1.14 (Win10 Compatible)

## Prerequisites
- Visual Studio 2022 with C++ workload
- CMake 3.26+
- Python 3.8+
- Git

## Steps

### 1. Clone ONNX Runtime
```powershell
cd D:\Temp
git clone --recursive https://github.com/microsoft/onnxruntime.git
cd onnxruntime
git checkout v1.17.1
git submodule update --init --recursive
```

### 2. Download DirectML 1.14 SDK
Download from: https://www.nuget.org/packages/Microsoft.AI.DirectML/1.14.2

Extract to: `D:\Temp\DirectML-1.14.2`

### 3. Modify CMake to Use DirectML 1.14
Edit `cmake\external\dml.cmake`:
```cmake
# Change DirectML version
set(DML_PACKAGE_VERSION "1.14.2")
```

### 4. Build ONNX Runtime
```powershell
cd D:\Temp\onnxruntime

# Build for Release with DirectML
python tools\ci_build\build.py `
  --config RelWithDebInfo `
  --build_shared_lib `
  --parallel `
  --use_dml `
  --cmake_generator "Visual Studio 17 2022" `
  --build_dir build/Windows
```

Build time: ~1-2 hours

### 5. Copy Built Files
```powershell
# Headers
Copy-Item -Recurse build/Windows/RelWithDebInfo/include/* `
  D:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\include\

# Libraries
Copy-Item build/Windows/RelWithDebInfo/*.dll `
  D:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib\
Copy-Item build/Windows/RelWithDebInfo/*.lib `
  D:\IndiaQGC\qgroundcontrol\utilities\onnxruntime\lib\
```

### Note
This ensures ONNX Runtime 1.17.1 API + DirectML 1.14 (Win10 compatible)

---

**Complexity:** High  
**Time:** 2-3 hours  
**Benefit:** Keeps code unchanged, Win10 compatible
