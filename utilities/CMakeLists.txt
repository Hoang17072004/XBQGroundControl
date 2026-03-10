# utilities/CMakeLists.txt

set(OPENCV_BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/opencv" CACHE INTERNAL "")
# DirectML is now bundled with ONNX Runtime (no separate folder needed)
set(DML_BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/directml" CACHE INTERNAL "")
set(ORT_BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/onnxruntime" CACHE INTERNAL "")

# CUDA path
# set(CUDA_PATH "C:/Program Files/NVIDIA GPU Computing Toolkit/CUDA/v12.0")

# ================= INCLUDE =================

target_include_directories(QGroundControl PRIVATE
    "${OPENCV_BASE_DIR}/include"
    "${CUDA_PATH}/include"
    "${DML_BASE_DIR}/include"  # DirectML headers now in ONNX Runtime
    "${ORT_BASE_DIR}/include"
)

# ================= OPENCV =================

if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(OPENCV_LIB_NAME "opencv_world4130d.lib")
    set(OPENCV_DLL_NAME "opencv_world4130d.dll")
else()
    set(OPENCV_LIB_NAME "opencv_world4130.lib")
    set(OPENCV_DLL_NAME "opencv_world4130.dll")
endif()

# ================= LINK LIBRARIES =================

target_link_libraries(QGroundControl PRIVATE

    # OpenCV
    "${OPENCV_BASE_DIR}/x64/vc16/lib/${OPENCV_LIB_NAME}"

    # CUDA
    # "${CUDA_PATH}/lib/x64/cudart.lib"
    # "${CUDA_PATH}/lib/x64/cublas.lib"

    # ONNX Runtime (DirectML bundled inside)
    "${ORT_BASE_DIR}/lib/onnxruntime.lib"
    "${ORT_BASE_DIR}/lib/onnxruntime_providers_tensorrt.lib"
    "${ORT_BASE_DIR}/lib/onnxruntime_providers_shared.lib"
    "${ORT_BASE_DIR}/lib/onnxruntime_providers_cuda.lib"

    # DirectML.lib is no longer needed - bundled with ONNX Runtime DirectML
    # "${DML_BASE_DIR}/lib/DirectML.lib"

)

# ================= COPY DLLS TO OUTPUT =================

# Copy ONNX Runtime DLL
# add_custom_command(TARGET QGroundControl POST_BUILD
#     COMMAND ${CMAKE_COMMAND} -E copy_if_different
#     "${ORT_BASE_DIR}/lib/onnxruntime.dll"
#     $<TARGET_FILE_DIR:QGroundControl>
#     COMMENT "Copying onnxruntime.dll to output directory"
# )

# # Copy DirectML DLL (bundled with ONNX Runtime DirectML package)
# add_custom_command(TARGET QGroundControl POST_BUILD
#     COMMAND ${CMAKE_COMMAND} -E copy_if_different
#     "${ORT_BASE_DIR}/lib/DirectML.dll"
#     $<TARGET_FILE_DIR:QGroundControl>
#     COMMENT "Copying DirectML.dll to output directory"
# )

# # Copy OpenCV DLL
# add_custom_command(TARGET QGroundControl POST_BUILD
#     COMMAND ${CMAKE_COMMAND} -E copy_if_different
#     "${OPENCV_BASE_DIR}/x64/vc16/bin/${OPENCV_DLL_NAME}"
#     $<TARGET_FILE_DIR:QGroundControl>
#     COMMENT "Copying ${OPENCV_DLL_NAME} to output directory"
# )

