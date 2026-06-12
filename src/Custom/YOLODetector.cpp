#include "YOLODetector.h"

#include <opencv2/opencv.hpp>
#include <opencv2/dnn.hpp>

#include <QDebug>
#include <QImage>
#include <QDir>
#include <QStandardPaths>

#ifdef QGC_ENABLE_ONNXRUNTIME
#include <onnxruntime_cxx_api.h>
#include <dml_provider_factory.h>
#endif

#include <filesystem>
#include <chrono>
#include <vector>
#include <atomic>

// COCO class names (80 classes)
static const std::vector<std::string> COCO_CLASSES = {
    "person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat", "traffic light",
    "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat", "dog", "horse", "sheep", "cow",
    "elephant", "bear", "zebra", "giraffe", "backpack", "umbrella", "handbag", "tie", "suitcase", "frisbee",
    "skis", "snowboard", "sports ball", "kite", "baseball bat", "baseball glove", "skateboard", "surfboard",
    "tennis racket", "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple",
    "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair", "couch",
    "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote", "keyboard", "cell phone",
    "microwave", "oven", "toaster", "sink", "refrigerator", "book", "clock", "vase", "scissors", "teddy bear",
    "hair drier", "toothbrush"
};

// Windows DXGI for GPU enumeration
#ifdef _WIN32
#include <windows.h>
#endif

#ifdef QGC_ENABLE_ONNXRUNTIME
#include <dxgi1_4.h>
#include <wrl/client.h>
using Microsoft::WRL::ComPtr;
#endif

#ifdef QGC_ENABLE_ONNXRUNTIME
// ========================
// ONNX Runtime + DirectML helper functions (Win11 only)
// ========================

// Helper function to enumerate powerful GPUs (skip weak iGPUs)
static std::vector<int> EnumerateGPUs()
{
    std::vector<int> gpuIds;
    const SIZE_T MIN_VRAM_MB = 1024;  // 1GB minimum (in MB)

    ComPtr<IDXGIFactory4> dxgiFactory;
    HRESULT hr = CreateDXGIFactory1(IID_PPV_ARGS(&dxgiFactory));
    if (FAILED(hr)) {
        qWarning() << "Failed to create DXGI factory, using GPU 0";
        return {0};
    }

    for (UINT i = 0; ; i++) {
        ComPtr<IDXGIAdapter1> adapter;
        if (dxgiFactory->EnumAdapters1(i, &adapter) == DXGI_ERROR_NOT_FOUND) {
            break;
        }

        DXGI_ADAPTER_DESC1 desc;
        if (SUCCEEDED(adapter->GetDesc1(&desc))) {
            // Skip software adapters
            if (desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE) {
                continue;
            }

            SIZE_T vramMB = desc.DedicatedVideoMemory / 1024 / 1024;
            qDebug() << "Found GPU" << i << ":"
                     << QString::fromWCharArray(desc.Description)
                     << "- VRAM:" << vramMB << "MB"
                     << "(bytes:" << desc.DedicatedVideoMemory << ")";

                    // Only add GPUs with >= 1GB VRAM (skip weak integrated GPUs)
            if (vramMB >= MIN_VRAM_MB) {
                gpuIds.push_back(i);
                qDebug() << "  -> GPU" << i << "qualified for inference";
            } else {
                qDebug() << "  -> GPU" << i << "skipped (insufficient VRAM, need >=" << MIN_VRAM_MB << "MB)";
            }
        }
    }

    if (gpuIds.empty()) {
        qWarning() << "No powerful GPUs found (need >=" << MIN_VRAM_MB << "MB VRAM), falling back to GPU 0";
        return {0};
    }

    qDebug() << "Qualified GPUs:" << gpuIds.size();
    return gpuIds;
}

// Helper function to find best GPU
static int FindBestGPU()
{
    ComPtr<IDXGIFactory4> dxgiFactory;
    HRESULT hr = CreateDXGIFactory1(IID_PPV_ARGS(&dxgiFactory));
    if (FAILED(hr)) {
        qWarning() << "Failed to create DXGI factory, using GPU 0";
        return 0;
    }

    int bestGPU = 0;
    SIZE_T maxMemory = 0;

    for (UINT i = 0; ; i++) {
        ComPtr<IDXGIAdapter1> adapter;
        if (dxgiFactory->EnumAdapters1(i, &adapter) == DXGI_ERROR_NOT_FOUND) {
            break;
        }

        DXGI_ADAPTER_DESC1 desc;
        if (SUCCEEDED(adapter->GetDesc1(&desc))) {
            // Skip software adapters
            if (desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE) {
                continue;
            }

            if (desc.DedicatedVideoMemory > maxMemory) {
                maxMemory = desc.DedicatedVideoMemory;
                bestGPU = i;
            }
        }
    }

    qDebug() << "Selected best GPU" << bestGPU << "with" << (maxMemory / 1024 / 1024) << "MB VRAM";
    return bestGPU;
}

// Helper function to check DirectML availability
static bool IsDirectMLAvailable()
{
#ifdef _WIN32
   // Use RtlGetVersion to get TRUE Windows version (not affected by compatibility shims)
    typedef LONG (WINAPI* RtlGetVersionPtr)(PRTL_OSVERSIONINFOW);

    HMODULE hNtdll = GetModuleHandleW(L"ntdll.dll");
    if (!hNtdll) {
        qWarning() << "DirectML check: Failed to load ntdll.dll - assuming DirectML not available";
        return false;
    }

    RtlGetVersionPtr RtlGetVersion = (RtlGetVersionPtr)GetProcAddress(hNtdll, "RtlGetVersion");
    if (!RtlGetVersion) {
        qWarning() << "DirectML check: Failed to get RtlGetVersion - assuming DirectML not available";
        return false;
    }

    RTL_OSVERSIONINFOW osvi = {};
    osvi.dwOSVersionInfoSize = sizeof(osvi);

    if (RtlGetVersion(&osvi) == 0) {
        // DirectML requires Windows 10 1903 (build 18362) or later
        // But works best on Windows 11 (build 22000+)
        bool isWin10Modern = (osvi.dwMajorVersion == 10 && osvi.dwBuildNumber >= 18362);
        bool isWin11OrNewer = (osvi.dwMajorVersion > 10) ||
                              (osvi.dwMajorVersion == 10 && osvi.dwBuildNumber >= 22000);

        if (isWin11OrNewer) {
            qDebug() << "DirectML check: Windows 11+ detected (build" << osvi.dwBuildNumber << ") - DirectML supported";
            return true;
        } else if (isWin10Modern) {
            qDebug() << "DirectML check: Windows 10 modern (build" << osvi.dwBuildNumber << ") - DirectML may work";
            // Check if DirectML.dll exists
            HMODULE hDML = LoadLibraryW(L"DirectML.dll");
            if (hDML) {
                FreeLibrary(hDML);
                qDebug() << "DirectML check: DirectML.dll found - DirectML available";
                return true;
            } else {
                qWarning() << "DirectML check: DirectML.dll not found - falling back to CPU";
                return false;
            }
        } else {
            qWarning() << "DirectML check: Windows 10 too old (build" << osvi.dwBuildNumber
                       << ") - DirectML not supported, falling back to CPU";
            return false;
        }
    }

    qWarning() << "DirectML check: Failed to get Windows version - assuming DirectML not available";
    return false;
#else
   // Non-Windows platforms
    return false;
#endif
}

#endif // QGC_ENABLE_ONNXRUNTIME


struct YOLOv9Detector::Private {

    // fallback OpenCV DNN (always available)
    cv::dnn::Net net;
    std::vector<std::string> output_names;

#ifdef QGC_ENABLE_ONNXRUNTIME
                                            // ONNX Runtime - Multi-GPU Support (Win11 only)
    Ort::Env env{ORT_LOGGING_LEVEL_WARNING, "YOLO"};

            // Vector of sessions (1 per GPU)
    std::vector<std::unique_ptr<Ort::Session>> sessions;
    std::vector<int> gpuIds;

            // Round-robin counter for load balancing
    std::atomic<int> nextGpuIndex{0};

            // Legacy single session (for backward compatibility)
    std::unique_ptr<Ort::Session> session;

            // Cached input/output names from model
    std::string cachedInputName;
    std::string cachedOutputName;
    bool namesInitialized = false;
#endif

    bool useONNX = false;
    bool isLoaded = false;

#ifdef QGC_ENABLE_ONNXRUNTIME
    // Get next GPU session (round-robin)
    Ort::Session* getNextSession() {
        if (sessions.empty()) {
            return session.get();  // Fallback to single GPU
        }
        int idx = nextGpuIndex.fetch_add(1) % sessions.size();
        return sessions[idx].get();
    }
#endif
};

YOLOv9Detector::YOLOv9Detector() : m(new Private)
{
    // ⚠️ DO NOT load model in constructor!
    // This can cause SEH exceptions on Windows 10 during static initialization.
    // Call loadModel() explicitly after construction.
    qDebug() << "YOLOv9Detector: Constructor - model not loaded yet. Call loadModel() explicitly.";
}

YOLOv9Detector::~YOLOv9Detector()
{
    delete m;
}

bool YOLOv9Detector::loadModel(const std::string& modelPath)
{
    try
    {
        // Create OpenCV cache directory if it doesn't exist
        QString tempPath = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
        QString opencvCachePath = tempPath + "/opencv";
        QDir dir;
        if (!dir.exists(opencvCachePath)) {
            if (dir.mkpath(opencvCachePath)) {
                qDebug() << "YOLO: Created OpenCV cache directory:" << opencvCachePath;
            } else {
                qWarning() << "YOLO: Failed to create OpenCV cache directory:" << opencvCachePath;
            }
        }

                // Validate model path first
        if (modelPath.empty()) {
            qCritical() << "YOLO: Model path is empty! Please set model path in settings.";
            return false;
        }

        if (!std::filesystem::exists(modelPath)) {
            qCritical() << "YOLO: Model file not found:" << QString::fromStdString(modelPath);
            qCritical() << "YOLO: Please check the model path in Application Settings.";
            return false;
        }

        qDebug() << "YOLO: Loading model from:" << QString::fromStdString(modelPath);
        qDebug() << "YOLO: Checking DirectML availability...";

#ifdef QGC_ENABLE_ONNXRUNTIME
                                                                // ========================
                                                                // Check DirectML availability first (Win11 build only)
                                                                // ========================
        bool useDirectML = IsDirectMLAvailable();

        if (!useDirectML) {
            qWarning() << "YOLO: DirectML not available, using OpenCV fallback with CPU";
        } else {
            qDebug() << "YOLO: DirectML available, initializing ONNX Runtime...";
        }
#else
       // Win10 build - ONNX Runtime disabled, always use OpenCV DNN
        qWarning() << "YOLO: Win10 build - ONNX Runtime not available, using OpenCV DNN with CPU";
        bool useDirectML = false;
#endif

#ifdef QGC_ENABLE_ONNXRUNTIME
        if (useDirectML) {
            qDebug() << "YOLO: DirectML available, initializing ONNX Runtime...";
        }

        if (useDirectML) {
            // ========================
            // DirectML path (wrapped in scope for goto safety)
            // ========================

                    // ========================
                    // Auto-detect multiple GPUs
                    // ========================
            std::vector<int> availableGPUs = EnumerateGPUs();
            bool useAllGPUs = (availableGPUs.size() >= 2);

            if (useAllGPUs) {
                qDebug() << "YOLO: Detected" << availableGPUs.size() << "GPUs, enabling multi-GPU mode";
            } else {
                qDebug() << "YOLO: Single GPU detected, using best GPU only";
            }

                    // ========================
                    // Session Options
                    // ========================
            Ort::SessionOptions sessionOptions;
            sessionOptions.SetIntraOpNumThreads(0);
            sessionOptions.SetInterOpNumThreads(0);
            sessionOptions.SetGraphOptimizationLevel(GraphOptimizationLevel::ORT_ENABLE_ALL);
            sessionOptions.EnableMemPattern();
            sessionOptions.EnableCpuMemArena();
            sessionOptions.SetExecutionMode(ExecutionMode::ORT_SEQUENTIAL);

            std::wstring wmodel(modelPath.begin(), modelPath.end());

            try
            {
                if (useAllGPUs) {
                    // ========================
                    // Multi-GPU Mode: Load model on ALL GPUs
                    // ========================
                    m->gpuIds = EnumerateGPUs();
                    qDebug() << "YOLO: Multi-GPU mode enabled, using" << m->gpuIds.size() << "GPUs";

                    for (int gpuId : m->gpuIds) {
                        Ort::SessionOptions gpuSessionOptions;
                        gpuSessionOptions.SetIntraOpNumThreads(0);
                        gpuSessionOptions.SetInterOpNumThreads(0);
                        gpuSessionOptions.SetGraphOptimizationLevel(GraphOptimizationLevel::ORT_ENABLE_ALL);
                        gpuSessionOptions.EnableMemPattern();
                        gpuSessionOptions.EnableCpuMemArena();
                        gpuSessionOptions.SetExecutionMode(ExecutionMode::ORT_SEQUENTIAL);

                        qDebug() << "YOLO: Loading model on GPU" << gpuId;
                        OrtSessionOptionsAppendExecutionProvider_DML(gpuSessionOptions, gpuId);

                        auto session = std::make_unique<Ort::Session>(
                            m->env,
                            wmodel.c_str(),
                            gpuSessionOptions);

                        m->sessions.push_back(std::move(session));
                    }

                            // Get I/O names from first session
                    Ort::AllocatorWithDefaultOptions allocator;
                    auto inputNameAllocated = m->sessions[0]->GetInputNameAllocated(0, allocator);
                    auto outputNameAllocated = m->sessions[0]->GetOutputNameAllocated(0, allocator);
                    m->cachedInputName = inputNameAllocated.get();
                    m->cachedOutputName = outputNameAllocated.get();
                    m->namesInitialized = true;

                    qDebug() << "YOLO: Input name:" << m->cachedInputName.c_str();
                    qDebug() << "YOLO: Output name:" << m->cachedOutputName.c_str();

                    m->useONNX = true;
                    m->isLoaded = true;

                    qDebug() << "YOLO: Multi-GPU initialization complete!";

                            // GPU warmup for all GPUs
                    qDebug() << "YOLO: Warming up" << m->sessions.size() << "GPUs with 3 dummy inferences each...";
                    std::vector<float> warmupBuffer(3 * 640 * 640);
                    std::fill(warmupBuffer.begin(), warmupBuffer.end(), 0.5f);

                    std::array<int64_t, 4> warmupShape = {1, 3, 640, 640};
                    Ort::MemoryInfo warmupMemInfo = Ort::MemoryInfo::CreateCpu(
                        OrtArenaAllocator, OrtMemTypeDefault);

                    for (size_t gpuIdx = 0; gpuIdx < m->sessions.size(); ++gpuIdx) {
                        qDebug() << "YOLO: Warming up GPU" << m->gpuIds[gpuIdx];
                        for (int warmup = 0; warmup < 3; ++warmup) {
                            auto t0 = std::chrono::high_resolution_clock::now();

                            Ort::Value warmupTensor = Ort::Value::CreateTensor<float>(
                                warmupMemInfo, warmupBuffer.data(), warmupBuffer.size(),
                                warmupShape.data(), warmupShape.size());

                            const char* inNames[] = {m->cachedInputName.c_str()};
                            const char* outNames[] = {m->cachedOutputName.c_str()};

                            auto outputs = m->sessions[gpuIdx]->Run(Ort::RunOptions{nullptr},
                                                                    inNames, &warmupTensor, 1,
                                                                    outNames, 1);

                            auto t1 = std::chrono::high_resolution_clock::now();
                            auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(t1 - t0).count();
                            qDebug() << "  GPU" << m->gpuIds[gpuIdx] << "Warmup" << (warmup + 1) << ":" << ms << "ms";
                        }
                    }

                    qDebug() << "YOLO: All GPUs warmed up!";
                    return true;

                } else {
                    // ========================
                    // Single-GPU Mode: Use best GPU only
                    // ========================
                    int deviceId = FindBestGPU();

                    qDebug() << "YOLO: Using DirectML GPU" << deviceId;

                    OrtSessionOptionsAppendExecutionProvider_DML(
                        sessionOptions,
                        deviceId);

                    std::wstring wmodel(modelPath.begin(),modelPath.end());

                    qDebug() << "YOLO: Creating ONNX session...";
                    m->session = std::make_unique<Ort::Session>(
                        m->env,
                        wmodel.c_str(),
                        sessionOptions);

                            // Auto-detect input/output names from model (like AITracker.cpp)
                    Ort::AllocatorWithDefaultOptions allocator;
                    auto inputNameAllocated = m->session->GetInputNameAllocated(0, allocator);
                    auto outputNameAllocated = m->session->GetOutputNameAllocated(0, allocator);
                    m->cachedInputName = inputNameAllocated.get();
                    m->cachedOutputName = outputNameAllocated.get();
                    m->namesInitialized = true;

                    qDebug() << "YOLO: Input name:" << m->cachedInputName.c_str();
                    qDebug() << "YOLO: Output name:" << m->cachedOutputName.c_str();

                    m->useONNX = true;
                    m->isLoaded = true;

                    qDebug() << "YOLO: Running DirectML single GPU";

                            // ====================================================================
                            // GPU WARMUP: 3 dummy inferences (CRITICAL FOR DirectML!)
                            // ====================================================================
                    qDebug() << "YOLO: Warming up GPU with 3 dummy inferences...";

                    std::vector<float> warmupBuffer(3 * 640 * 640);
                    std::fill(warmupBuffer.begin(), warmupBuffer.end(), 0.5f);

                    std::array<int64_t, 4> warmupShape = {1, 3, 640, 640};
                    Ort::MemoryInfo warmupMemInfo = Ort::MemoryInfo::CreateCpu(
                        OrtArenaAllocator, OrtMemTypeDefault);

                    for (int warmup = 0; warmup < 3; ++warmup) {
                        auto t0 = std::chrono::high_resolution_clock::now();

                        Ort::Value warmupTensor = Ort::Value::CreateTensor<float>(
                            warmupMemInfo, warmupBuffer.data(), warmupBuffer.size(),
                            warmupShape.data(), warmupShape.size());

                        const char* inNames[] = {m->cachedInputName.c_str()};
                        const char* outNames[] = {m->cachedOutputName.c_str()};

                        auto outputs = m->session->Run(Ort::RunOptions{nullptr},
                                                       inNames, &warmupTensor, 1,
                                                       outNames, 1);

                        auto t1 = std::chrono::high_resolution_clock::now();
                        auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(t1 - t0).count();
                        qDebug() << "YOLO: Warmup" << (warmup + 1) << ":" << ms << "ms";
                    }

                    qDebug() << "YOLO: GPU warmup complete!";

                    return true;
                }  // End of if-else (useAllGPUs)
            }
            catch(const std::exception& e)
            {
                qWarning() << "DirectML failed:" << e.what() << "- falling back to OpenCV";
            }
            catch(...)
            {
                qWarning() << "DirectML failed (unknown exception) - falling back to OpenCV";
            }

        }  // End of if (useDirectML)
#endif // QGC_ENABLE_ONNXRUNTIME

                // ========================
                // OpenCV fallback (used if DirectML not available or failed)
                // ========================

        m->net = cv::dnn::readNetFromONNX(modelPath);

        m->net.setPreferableBackend(
            cv::dnn::DNN_BACKEND_DEFAULT);

        m->net.setPreferableTarget(
            cv::dnn::DNN_TARGET_OPENCL);

        m->output_names =
            m->net.getUnconnectedOutLayersNames();

        m->useONNX = false;
        m->isLoaded = true;

        qDebug() << "YOLO: Running OpenCV OpenCL";

        return true;
    }
    catch(const std::exception& e)
    {
        qDebug() << "Load model error:" << e.what();
        return false;
    }
}

std::optional<std::vector<BoundingBox>>
YOLOv9Detector::inference(const QImage& image)
{
    if(!m->isLoaded || image.isNull())
        return std::nullopt;

    QImage swapped =
        image.convertToFormat(
            QImage::Format_RGB888);

    cv::Mat frame(
        swapped.height(),
        swapped.width(),
        CV_8UC3,
        const_cast<uchar*>(swapped.bits()),
        swapped.bytesPerLine());

    cv::Mat bgrFrame;

    cv::cvtColor(
        frame,
        bgrFrame,
        cv::COLOR_RGB2BGR);

    std::vector<cv::Mat> outputs;

        // =================================
        // ONNX Runtime (DirectML)
        // =================================

#ifdef QGC_ENABLE_ONNXRUNTIME
    if(m->useONNX)
    {
        // Preprocess - match AITracker.cpp format
        cv::Mat resized;

        cv::resize(
            bgrFrame,
            resized,
            cv::Size(640,640),
            0, 0, cv::INTER_LINEAR);

                // Convert BGR to RGB (match AITracker)
        cv::cvtColor(resized, resized, cv::COLOR_BGR2RGB);

        resized.convertTo(
            resized,
            CV_32FC3,
            1.0/255.0);

        std::vector<float> inputTensor(3 * 640 * 640);

        int channelSize = 640 * 640;

                // HWC → CHW conversion (match AITracker)
        for(int y = 0; y < 640; y++)
        {
            const float* rowPtr = resized.ptr<float>(y);
            for(int x = 0; x < 640; x++)
            {
                const int idx = y * 640 + x;
                inputTensor[0 * channelSize + idx] = rowPtr[x * 3 + 0]; // R
                inputTensor[1 * channelSize + idx] = rowPtr[x * 3 + 1]; // G
                inputTensor[2 * channelSize + idx] = rowPtr[x * 3 + 2]; // B
            }
        }

        std::array<int64_t,4> shape{1,3,640,640};

                // Use static MemoryInfo (like AITracker.cpp)
        static Ort::MemoryInfo memoryInfo =
            Ort::MemoryInfo::CreateCpu(
                OrtArenaAllocator,
                OrtMemTypeDefault);

        Ort::Value inputTensorOrt =
            Ort::Value::CreateTensor<float>(
                memoryInfo,
                inputTensor.data(),
                inputTensor.size(),
                shape.data(),
                shape.size());

        const char* inputNames[] = {m->cachedInputName.c_str()};
        const char* outputNames[] = {m->cachedOutputName.c_str()};

                // Get next GPU session (round-robin for multi-GPU)
        Ort::Session* activeSession = m->getNextSession();

                // Run inference
        auto output =
            activeSession->Run(
                Ort::RunOptions{nullptr},
                inputNames,
                &inputTensorOrt,
                1,
                outputNames,
                1);

        qDebug()<<"Inference completed successfully";

                // Get output tensor data directly (no cv::Mat wrapper)
        float* outputData = output[0].GetTensorMutableData<float>();

        auto shapeInfo = output[0].GetTensorTypeAndShapeInfo().GetShape();

                // Debug: print full shape
        qDebug() << "Output shape size:" << shapeInfo.size();
        for(size_t i = 0; i < shapeInfo.size(); i++) {
            qDebug() << "  dim[" << i << "]:" << shapeInfo[i];
        }

                // YOLOv8/v9 output: [batch=1, dimensions=(4+numClasses), anchors]
        const int dimensions = static_cast<int>(shapeInfo[1]);  // 84
        const int numAnchors = static_cast<int>(shapeInfo[2]);  // 8400
        const int numClasses = dimensions - 4;                   // 80

        qDebug() << "dimensions=" << dimensions << ", numAnchors=" << numAnchors << ", numClasses=" << numClasses;

                // Get original image dimensions for scaling
        const float scaleX = static_cast<float>(bgrFrame.cols) / 640.0f;
        const float scaleY = static_cast<float>(bgrFrame.rows) / 640.0f;

        qDebug() << "Original image size:" << bgrFrame.cols << "x" << bgrFrame.rows;
        qDebug() << "Scale factors: scaleX=" << scaleX << ", scaleY=" << scaleY;

        std::vector<int> class_ids;
        std::vector<float> confidences;
        std::vector<cv::Rect> boxes;

        const float score_threshold = 0.35f;

                // Iterate over all anchors (match AITracker.cpp exactly)
        for(int i = 0; i < numAnchors; i++)
        {
            // Find best class score for this anchor
            float max_score = 0;
            int class_id = 0;

            if(numClasses == 1) {
                max_score = outputData[4 * numAnchors + i];
                class_id = 0;
            } else {
                for(int c = 0; c < numClasses; c++)
                {
                    // Access pattern from AITracker: outputData[(4 + c) * numAnchors + i]
                    const float score = outputData[(4 + c) * numAnchors + i];

                    if(score > max_score)
                    {
                        max_score = score;
                        class_id = c;
                    }
                }
            }

            if(max_score > score_threshold)
            {
                // Get bounding box coordinates
                const float cx = outputData[0 * numAnchors + i] * scaleX;
                const float cy = outputData[1 * numAnchors + i] * scaleY;
                const float w  = outputData[2 * numAnchors + i] * scaleX;
                const float h  = outputData[3 * numAnchors + i] * scaleY;

                        // Convert center format to corner format
                const int left   = static_cast<int>(cx - w / 2.0f);
                const int top    = static_cast<int>(cy - h / 2.0f);
                const int width  = static_cast<int>(w);
                const int height = static_cast<int>(h);

                boxes.push_back(cv::Rect(left, top, width, height));
                confidences.push_back(max_score);
                class_ids.push_back(class_id);
            }
        }

        qDebug() << "Found" << boxes.size() << "detections before NMS";

        std::vector<int> indices;

        const float nms_threshold = 0.50f;
        cv::dnn::NMSBoxes(
            boxes,
            confidences,
            score_threshold,
            nms_threshold,
            indices);

        qDebug() << "After NMS:" << indices.size() << "detections";

        std::vector<BoundingBox> results;

                // Normalize coordinates to 0-1 range
        const float imgWidth = static_cast<float>(bgrFrame.cols);
        const float imgHeight = static_cast<float>(bgrFrame.rows);

        for(int idx : indices)
        {
            int classId = class_ids[idx];
            QString label = (classId >= 0 && classId < COCO_CLASSES.size())
                                ? QString::fromStdString(COCO_CLASSES[classId])
                                : QString("class_%1").arg(classId);

            results.push_back({
                QRectF(
                    boxes[idx].x / imgWidth,        // normalized x
                    boxes[idx].y / imgHeight,       // normalized y
                    boxes[idx].width / imgWidth,    // normalized width
                    boxes[idx].height / imgHeight), // normalized height
                classId,
                confidences[idx],
                label
            });
        }

        qDebug() << "Returning" << results.size() << "final detections (normalized)";

        return results;
    }
#endif // QGC_ENABLE_ONNXRUNTIME

        // =================================
        // OpenCV fallback
        // =================================

#ifdef QGC_ENABLE_ONNXRUNTIME
    else
#endif
    {
        std::vector<cv::Mat> outputs;

        cv::Mat blob;

        cv::dnn::blobFromImage(
            bgrFrame,
            blob,
            1.0/255.0,
            cv::Size(640,640),
            cv::Scalar(),
            true,
            false);

        m->net.setInput(blob);

        try
        {
            m->net.forward(
                outputs,
                m->output_names);
        }
        catch(...)
        {
            return std::nullopt;
        }

                // =================================
                // POSTPROCESS for OpenCV
                // =================================

                // Debug output shape
        qDebug() << "OpenCV outputs.size() =" << outputs.size();
        qDebug() << "OpenCV outputs[0].dims =" << outputs[0].dims;
        for(int d = 0; d < outputs[0].dims; d++) {
            qDebug() << "  outputs[0].size[" << d << "] =" << outputs[0].size[d];
        }

        float* data = (float*)outputs[0].data;

                // YOLOv8/v9 output is [1, 84, 8400] → need to handle 3D tensor
        int batch = 1;
        int dimensions = 84;  // 4 bbox + 80 classes
        int numAnchors = 8400;

        if(outputs[0].dims == 3) {
            batch = outputs[0].size[0];
            dimensions = outputs[0].size[1];
            numAnchors = outputs[0].size[2];
        } else if(outputs[0].dims == 2) {
            dimensions = outputs[0].size[0];
            numAnchors = outputs[0].size[1];
        } else {
            qWarning() << "Unexpected output dims:" << outputs[0].dims;
            return std::nullopt;
        }

        qDebug() << "OpenCV Postprocessing: batch=" << batch << ", dimensions=" << dimensions << ", numAnchors=" << numAnchors;

        // Sample first anchor values
        qDebug() << "Sample anchor[0]: cx=" << data[0] << ", cy=" << data[numAnchors]
                 << ", w=" << data[2*numAnchors] << ", h=" << data[3*numAnchors]
                 << ", class0_score=" << data[4*numAnchors];

        const int numClasses = dimensions - 4;  // 80 classes for COCO

        const float scaleX = static_cast<float>(bgrFrame.cols) / 640.0f;
        const float scaleY = static_cast<float>(bgrFrame.rows) / 640.0f;

        std::vector<int> class_ids;
        std::vector<float> confidences;
        std::vector<cv::Rect> boxes;

        const float score_threshold = 0.35f;

        for(int i = 0; i < numAnchors; i++)
        {
            float max_score = 0;
            int class_id = 0;

            for(int c = 0; c < numClasses; c++)
            {
                float score = data[(4 + c) * numAnchors + i];

                if(score > max_score)
                {
                    max_score = score;
                    class_id = c;
                }
            }

            if(max_score > score_threshold)
            {
                const float cx = data[0 * numAnchors + i] * scaleX;
                const float cy = data[1 * numAnchors + i] * scaleY;
                const float w  = data[2 * numAnchors + i] * scaleX;
                const float h  = data[3 * numAnchors + i] * scaleY;

                const int left   = static_cast<int>(cx - w / 2.0f);
                const int top    = static_cast<int>(cy - h / 2.0f);
                const int width  = static_cast<int>(w);
                const int height = static_cast<int>(h);

                boxes.push_back(cv::Rect(left, top, width, height));
                confidences.push_back(max_score);
                class_ids.push_back(class_id);
            }
        }

        qDebug() << "Found" << boxes.size() << "detections before NMS";

        std::vector<int> indices;

        const float nms_threshold = 0.50f;
        cv::dnn::NMSBoxes(
            boxes,
            confidences,
            score_threshold,
            nms_threshold,
            indices);

        qDebug() << "After NMS:" << indices.size() << "detections";

        std::vector<BoundingBox> results;

                // Normalize coordinates to 0-1 range
        const float imgWidth = static_cast<float>(bgrFrame.cols);
        const float imgHeight = static_cast<float>(bgrFrame.rows);

        for(int idx : indices)
        {
            int classId = class_ids[idx];
            QString label = (classId >= 0 && classId < COCO_CLASSES.size())
                                ? QString::fromStdString(COCO_CLASSES[classId])
                                : QString("class_%1").arg(classId);

            results.push_back({
                QRectF(
                    boxes[idx].x / imgWidth,        // normalized x
                    boxes[idx].y / imgHeight,       // normalized y
                    boxes[idx].width / imgWidth,    // normalized width
                    boxes[idx].height / imgHeight), // normalized height
                classId,
                confidences[idx],
                label
            });
        }

        qDebug() << "Returning" << results.size() << "final detections (normalized)";

        return results;
    }

    return std::nullopt;
}
