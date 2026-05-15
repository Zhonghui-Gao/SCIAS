cmake_minimum_required(VERSION 3.16)

project(CLSNet VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick Widgets )

qt_standard_project_setup(REQUIRES 6.5)

# ===================
# opencv
# ===================

set(OpenCV_INCLUDE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/3rd/opencv/build/include")
set(OpenCV_LIB_DIR "${CMAKE_CURRENT_SOURCE_DIR}/3rd/opencv/build/x64/vc16/lib")
set(OpenCV_DLL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/3rd/opencv/build/x64/vc16/bin")

# 自动查找 OpenCV 的 lib 文件
file(GLOB OpenCV_LIBS "${OpenCV_LIB_DIR}/opencv_world480d.lib")
# file(GLOB OpenCV_LIBS "${OpenCV_LIB_DIR}/*.dll")

# ==================================================
# ONNX Runtime GPU
# ==================================================
# cuda 13.2
# set(ONNXRUNTIME_INCLUDE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/3rd/onnxruntime-win-x64-gpu-1.24.4/include")
# set(ONNXRUNTIME_LIB_DIR     "${CMAKE_CURRENT_SOURCE_DIR}/3rd/onnxruntime-win-x64-gpu-1.24.4/lib")

# cuda 12.x
set(ONNXRUNTIME_INCLUDE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/3rd/onnxruntime-win-x64-gpu-1.22.1/include")
set(ONNXRUNTIME_LIB_DIR     "${CMAKE_CURRENT_SOURCE_DIR}/3rd/onnxruntime-win-x64-gpu-1.22.1/lib")

set(ONNXRUNTIME_LIB "${ONNXRUNTIME_LIB_DIR}/onnxruntime.lib")

# ==================================================
# 🌟 yaml-cpp 配置 (源码级集成，自动编译)
# ==================================================
# 关闭不必要的测试和工具，加快编译速度
set(YAML_CPP_BUILD_TESTS OFF CACHE BOOL "Disable tests" FORCE)
set(YAML_CPP_BUILD_TOOLS OFF CACHE BOOL "Disable tools" FORCE)
# 强制编译为静态库，彻底告别 DLL
set(YAML_BUILD_SHARED_LIBS OFF CACHE BOOL "Build static" FORCE)

# 让 CMake 自动去读取并编译 yaml-cpp 文件夹
add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/3rd/yaml-cpp)

set(QML_FILES
    qml/App.qml
    qml/MainWindow.qml
    qml/AnotherWindow.qml
)

set(SOURCE_FILES
    src/main.cpp

)

set(RESOURCES_FILES
)

qt_add_executable(${PROJECT_NAME}
    ${SOURCE_FILES}
)

qt_add_qml_module(${PROJECT_NAME}
    URI CLSNet
    VERSION 1.0
    RESOURCE_PREFIX /qt/qml
    RESOURCES ${RESOURCE_FILES}
    QML_FILES ${QML_FILES}
    SOURCES qml/backend.h qml/backend.cpp qml/yolo_infer.h qml/yolo_infer.cpp qml/videorenderer.h qml/videorenderer.cpp
    RESOURCES res.qrc
    QML_FILES qml/LiveAnalysisPage.qml qml/LiveHomePage.qml qml/AttendancePage.qml qml/TeacherAnalysisPage.qml
    QML_FILES qml/DataHomePage.qml
    QML_FILES qml/StudentAnalysisPage.qml
    QML_FILES qml/AgentReportPage.qml
    QML_FILES qml/AgentHomePage.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(${PROJECT_NAME} PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.${PROJECT_NAME}
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${OpenCV_INCLUDE_DIR}
    ${ONNXRUNTIME_INCLUDE_DIR}
)

target_link_directories(${PROJECT_NAME} PRIVATE
    ${OpenCV_LIB_DIR}
    ${ONNXRUNTIME_LIB_DIR}
)

target_link_libraries(${PROJECT_NAME}
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::Widgets
        ${ONNXRUNTIME_LIB}
        yaml-cpp
        # optimized 代表 Release 模式，使用不带 d 的库
        optimized "E:/qtproject/class/CLSNet/3rd/opencv/build/x64/vc16/lib/opencv_world480.lib"
)

# 复制 OpenCV 的 DLL 到程序输出目录
if (WIN32)
    add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${OpenCV_DLL_DIR}"
        $<TARGET_FILE_DIR:${PROJECT_NAME}>
    )
    # 2. 🌟 新增：精准复制 ONNX Runtime 的所有 DLL 文件
    foreach(dll_file ${ONNXRUNTIME_DLLS})
        add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${dll_file}"
            $<TARGET_FILE_DIR:${PROJECT_NAME}>
        )
    endforeach()
endif()

include(GNUInstallDirs)
install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

include(GNUInstallDirs)
install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

# 强制 MSVC 编译器使用 UTF-8 编码输出，告别乱码！
if(MSVC)
    add_compile_options(/utf-8)
endif()
