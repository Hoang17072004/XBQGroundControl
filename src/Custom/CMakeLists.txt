target_sources(${CMAKE_PROJECT_NAME}
    PRIVATE
        MyAuthenticate.h
        MyAuthenticate.cpp
        LedControl.h
        LedControl.cpp
        AIServer.h
        AIServer.cpp
        YOLODetector.h
        YOLODetector.cpp


)
target_include_directories(${CMAKE_PROJECT_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

# Link DXGI for GPU enumeration (Windows only)
if(WIN32)
    target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE dxgi)
endif()

find_package(Qt6 REQUIRED COMPONENTS Core)

qt_add_library(QGroundControlCustomModule STATIC)

target_link_libraries(QGroundControlCustomModule PRIVATE Qt6::Core)
qt_add_qml_module(QGroundControlCustomModule
    URI QGroundControl.Custom
    VERSION 1.0
    RESOURCE_PREFIX /qml
    QML_FILES
        BoxLogin.qml
    NO_PLUGIN
    QML_FILES BoxItem.qml






)


#temp



#endtemp
