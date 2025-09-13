cmake_minimum_required(VERSION 3.20)

# Project definition
project(QtMultiPlatformApp
    VERSION 1.0.0
    DESCRIPTION "Qt Multi-Platform Application with GStreamer, OpenCV, and GDAL"
    LANGUAGES C CXX
)

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Enable compile_commands.json for IDE support
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Include custom CMake modules
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

# Platform detection and configuration
include(PlatformConfig)

# Cross-compilation support
include(CrossCompilation)

# LGPL compliance configuration
include(LGPLCompliance)

# Conan integration
include(${CMAKE_BINARY_DIR}/conan_toolchain.cmake OPTIONAL)

# Find required packages
find_package(Qt5 REQUIRED COMPONENTS 
    Core 
    Widgets 
    Qml 
    Quick 
    Network
    Multimedia
    MultimediaWidgets
)

# OpenCV for computer vision
find_package(OpenCV REQUIRED)

# GDAL for geospatial data
find_package(GDAL REQUIRED)

# GStreamer (system packages)
find_package(PkgConfig REQUIRED)
pkg_check_modules(GSTREAMER REQUIRED 
    gstreamer-1.0>=1.16
    gstreamer-app-1.0>=1.16
    gstreamer-video-1.0>=1.16
)

# Additional utility libraries from Conan
find_package(fmt REQUIRED)
find_package(spdlog REQUIRED)

# Testing framework
find_package(GTest REQUIRED)

# Compiler-specific settings
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR CMAKE_CXX_COMPILER MATCHES "zig")
    # Zig compiler settings
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -Wextra -Wpedantic")
    set(CMAKE_CXX_FLAGS_DEBUG "-g -O0 -DDEBUG")
    set(CMAKE_CXX_FLAGS_RELEASE "-O3 -DNDEBUG")
    
    # Enable LTO for release builds
    if(CMAKE_BUILD_TYPE STREQUAL "Release")
        set(CMAKE_INTERPROCEDURAL_OPTIMIZATION TRUE)
    endif()
endif()

# Platform-specific configurations
if(TARGET_PLATFORM STREQUAL "linux-x86_64")
    # Linux x86_64 - Desktop OpenGL
    add_definitions(-DPLATFORM_LINUX_X64)
    add_definitions(-DOPENGL_DESKTOP)
elseif(TARGET_PLATFORM STREQUAL "linux-armv8")
    # Linux ARM64 - OpenGL ES
    add_definitions(-DPLATFORM_LINUX_ARM64)
    add_definitions(-DOPENGL_ES)
elseif(TARGET_PLATFORM STREQUAL "windows-x86_64")
    # Windows x86_64 - Desktop OpenGL/DirectX
    add_definitions(-DPLATFORM_WINDOWS_X64)
    add_definitions(-DOPENGL_DESKTOP)
    add_definitions(-DDIRECTX_SUPPORT)
endif()

# Include directories
include_directories(
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_BINARY_DIR}
    ${GSTREAMER_INCLUDE_DIRS}
)

# Link directories
link_directories(
    ${GSTREAMER_LIBRARY_DIRS}
)

# Compile definitions
add_definitions(${GSTREAMER_CFLAGS_OTHER})

# Source files
set(SOURCES
    src/main.cpp
    src/mainwindow.cpp
    src/mainwindow.h
    src/videoprocessor.cpp
    src/videoprocessor.h
    src/geoviewer.cpp
    src/geoviewer.h
    src/streamhandler.cpp
    src/streamhandler.h
)

# QML resources
qt5_add_resources(QML_RESOURCES resources/qml.qrc)

# Create the main executable
add_executable(${PROJECT_NAME} ${SOURCES} ${QML_RESOURCES})

# Link libraries
target_link_libraries(${PROJECT_NAME}
    # Qt libraries
    Qt5::Core
    Qt5::Widgets
    Qt5::Qml
    Qt5::Quick
    Qt5::Network
    Qt5::Multimedia
    Qt5::MultimediaWidgets
    
    # OpenCV
    ${OpenCV_LIBS}
    
    # GDAL
    ${GDAL_LIBRARIES}
    
    # GStreamer
    ${GSTREAMER_LIBRARIES}
    
    # Utility libraries
    fmt::fmt
    spdlog::spdlog
)

# Platform-specific linking
if(WIN32)
    target_link_libraries(${PROJECT_NAME}
        ws2_32
        ole32
        oleaut32
        uuid
        advapi32
    )
elseif(UNIX)
    target_link_libraries(${PROJECT_NAME}
        pthread
        dl
        m
    )
endif()

# Set target properties
set_target_properties(${PROJECT_NAME} PROPERTIES
    OUTPUT_NAME "qt-multiplatform-app"
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
)

# LGPL compliance - ensure shared libraries are used
if(LGPL_COMPLIANCE)
    set_target_properties(${PROJECT_NAME} PROPERTIES
        LINK_WHAT_YOU_USE ON
    )
endif()

# Install configuration
include(GNUInstallDirs)

install(TARGETS ${PROJECT_NAME}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

# Install Qt plugins and libraries for deployment
if(LGPL_COMPLIANCE)
    # Install Qt shared libraries
    install(CODE "
        include(BundleUtilities)
        fixup_bundle(\"\${CMAKE_INSTALL_PREFIX}/${CMAKE_INSTALL_BINDIR}/${PROJECT_NAME}\" \"\" \"\")
    ")
endif()

# Install resources
install(DIRECTORY resources/
    DESTINATION ${CMAKE_INSTALL_DATADIR}/${PROJECT_NAME}
    FILES_MATCHING PATTERN "*.qml" PATTERN "*.js" PATTERN "*.png" PATTERN "*.jpg"
)

# Install license files for LGPL compliance
install(FILES 
    LICENSE
    COPYING
    DESTINATION ${CMAKE_INSTALL_DOCDIR}
    OPTIONAL
)

# Testing
enable_testing()

# Unit tests
add_subdirectory(tests)

# Packaging
include(Packaging)

# Development tools integration
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    # Enable additional debug information
    target_compile_definitions(${PROJECT_NAME} PRIVATE DEBUG_BUILD)
    
    # Add development-specific targets
    add_custom_target(run
        COMMAND ${PROJECT_NAME}
        DEPENDS ${PROJECT_NAME}
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
        COMMENT "Running ${PROJECT_NAME}"
    )
    
    add_custom_target(debug
        COMMAND gdb ${PROJECT_NAME}
        DEPENDS ${PROJECT_NAME}
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
        COMMENT "Debugging ${PROJECT_NAME} with GDB"
    )
endif()

# Print configuration summary
message(STATUS "")
message(STATUS "Qt Multi-Platform Application Configuration Summary:")
message(STATUS "  Version: ${PROJECT_VERSION}")
message(STATUS "  Build Type: ${CMAKE_BUILD_TYPE}")
message(STATUS "  Target Platform: ${TARGET_PLATFORM}")
message(STATUS "  C++ Compiler: ${CMAKE_CXX_COMPILER}")
message(STATUS "  C Compiler: ${CMAKE_C_COMPILER}")
message(STATUS "  Install Prefix: ${CMAKE_INSTALL_PREFIX}")
message(STATUS "  Qt Version: ${Qt5_VERSION}")
message(STATUS "  OpenCV Version: ${OpenCV_VERSION}")
message(STATUS "  GDAL Version: ${GDAL_VERSION}")
message(STATUS "  LGPL Compliance: ${LGPL_COMPLIANCE}")
if(CMAKE_CROSSCOMPILING)
    message(STATUS "  Cross Compiling: YES")
    message(STATUS "  Target System: ${CMAKE_SYSTEM_NAME}")
    message(STATUS "  Target Processor: ${CMAKE_SYSTEM_PROCESSOR}")
else()
    message(STATUS "  Cross Compiling: NO")
endif()
message(STATUS "")
