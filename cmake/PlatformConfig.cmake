# Platform Configuration Module
# Detects and configures platform-specific settings
# Uses Zig compiler for all platforms, including Windows (no MSVC dependency)

# Detect target platform if not explicitly set
if(NOT DEFINED TARGET_PLATFORM)
    if(CMAKE_SYSTEM_NAME STREQUAL "Windows")
        if(CMAKE_SYSTEM_PROCESSOR MATCHES "x86_64|AMD64")
            set(TARGET_PLATFORM "windows-x86_64")
        endif()
    elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        if(CMAKE_SYSTEM_PROCESSOR MATCHES "x86_64|amd64")
            set(TARGET_PLATFORM "linux-x86_64")
        elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64")
            set(TARGET_PLATFORM "linux-armv8")
        endif()
    endif()
endif()

# Set default if still not detected
if(NOT DEFINED TARGET_PLATFORM)
    set(TARGET_PLATFORM "linux-x86_64")
    message(WARNING "Could not detect target platform, defaulting to ${TARGET_PLATFORM}")
endif()

message(STATUS "Target Platform: ${TARGET_PLATFORM}")

# Platform-specific compiler flags and definitions
if(TARGET_PLATFORM STREQUAL "linux-x86_64")
    # Linux x86_64 specific settings
    set(PLATFORM_DEFINITIONS
        -DPLATFORM_LINUX_X64=1
        -DOPENGL_DESKTOP=1
        -DQT_QPA_DEFAULT_PLATFORM="xcb"
    )
    
    set(PLATFORM_COMPILE_OPTIONS
        -march=x86-64
        -mtune=generic
    )
    
elseif(TARGET_PLATFORM STREQUAL "linux-armv8")
    # Linux ARM64 specific settings
    set(PLATFORM_DEFINITIONS
        -DPLATFORM_LINUX_ARM64=1
        -DOPENGL_ES=1
        -DQT_QPA_DEFAULT_PLATFORM="eglfs"
    )
    
    set(PLATFORM_COMPILE_OPTIONS
        -march=armv8-a
        -mtune=cortex-a72
    )
    
elseif(TARGET_PLATFORM STREQUAL "windows-x86_64")
    # Windows x86_64 specific settings - using MinGW/Zig, NO MSVC
    set(PLATFORM_DEFINITIONS
        -DPLATFORM_WINDOWS_X64=1
        -DOPENGL_DESKTOP=1
        -DDIRECTX_SUPPORT=1
        -DQT_QPA_DEFAULT_PLATFORM="windows"
        -DWIN32_LEAN_AND_MEAN
        -DNOMINMAX
        -D_WIN32_WINNT=0x0601  # Windows 7+
        -DWINVER=0x0601
    )
    
    set(PLATFORM_COMPILE_OPTIONS
        -march=x86-64
        -mtune=generic
        # MinGW/Zig specific flags
        -static-libgcc
        -static-libstdc++
    )
    
    # Windows-specific linker flags for MinGW/Zig
    set(PLATFORM_LINK_OPTIONS
        -static-libgcc
        -static-libstdc++
        -Wl,--enable-stdcall-fixup
        -Wl,--enable-auto-import
        -Wl,--enable-runtime-pseudo-reloc
    )
    
endif()

# Apply platform-specific settings
if(PLATFORM_DEFINITIONS)
    add_definitions(${PLATFORM_DEFINITIONS})
endif()

if(PLATFORM_COMPILE_OPTIONS)
    add_compile_options(${PLATFORM_COMPILE_OPTIONS})
endif()

if(PLATFORM_LINK_OPTIONS)
    add_link_options(${PLATFORM_LINK_OPTIONS})
endif()

# Platform-specific library search paths - NO MSVC PATHS
if(TARGET_PLATFORM STREQUAL "windows-x86_64")
    # Windows library paths - MinGW/Qt only, NO MSVC
    list(APPEND CMAKE_PREFIX_PATH
        "/opt/qt5-mingw"
        "/usr/x86_64-w64-mingw32"
        "/mingw64"
    )
    
    # Ensure we're using MinGW toolchain, not MSVC
    if(CMAKE_CXX_COMPILER_ID STREQUAL "MSVC")
        message(FATAL_ERROR "MSVC compiler detected! This project requires Zig/MinGW for Windows builds. Please use Zig compiler.")
    endif()
    
elseif(TARGET_PLATFORM MATCHES "linux-.*")
    # Linux library paths
    list(APPEND CMAKE_PREFIX_PATH
        "/usr/local"
        "/opt/qt5"
    )
endif()

# Clang-like compiler configuration for cross-compilation
# Works with Clang, Zig cc, or any Clang-compatible compiler
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR CMAKE_CXX_COMPILER MATCHES "clang")
    message(STATUS "Using Clang-compatible compiler for cross-compilation")
    
    # Set cross-compilation targets using standard Clang syntax
    if(TARGET_PLATFORM STREQUAL "windows-x86_64")
        set(CLANG_TARGET "x86_64-windows-gnu")
        set(CMAKE_C_COMPILER_TARGET ${CLANG_TARGET})
        set(CMAKE_CXX_COMPILER_TARGET ${CLANG_TARGET})
        
        # Use MinGW ABI, not MSVC
        set(CMAKE_SYSTEM_NAME Windows)
        set(CMAKE_SYSTEM_PROCESSOR x86_64)
        
    elseif(TARGET_PLATFORM STREQUAL "linux-armv8")
        set(CLANG_TARGET "aarch64-linux-musl")
        set(CMAKE_C_COMPILER_TARGET ${CLANG_TARGET})
        set(CMAKE_CXX_COMPILER_TARGET ${CLANG_TARGET})
        
    elseif(TARGET_PLATFORM STREQUAL "linux-x86_64")
        set(CLANG_TARGET "x86_64-linux-musl")
        set(CMAKE_C_COMPILER_TARGET ${CLANG_TARGET})
        set(CMAKE_CXX_COMPILER_TARGET ${CLANG_TARGET})
    endif()
    
    if(CLANG_TARGET)
        message(STATUS "Clang target: ${CLANG_TARGET}")
    endif()
endif()

# Export platform information
set(PLATFORM_NAME ${TARGET_PLATFORM} CACHE STRING "Target platform name")
set(PLATFORM_DEFINITIONS ${PLATFORM_DEFINITIONS} CACHE STRING "Platform-specific definitions")
set(PLATFORM_COMPILE_OPTIONS ${PLATFORM_COMPILE_OPTIONS} CACHE STRING "Platform-specific compile options")
set(PLATFORM_LINK_OPTIONS ${PLATFORM_LINK_OPTIONS} CACHE STRING "Platform-specific link options")

# Validate toolchain for Windows builds
if(TARGET_PLATFORM STREQUAL "windows-x86_64")
    message(STATUS "Windows build configuration:")
    message(STATUS "  Compiler: ${CMAKE_CXX_COMPILER}")
    message(STATUS "  Compiler ID: ${CMAKE_CXX_COMPILER_ID}")
    message(STATUS "  Target: ${CMAKE_CXX_COMPILER_TARGET}")
    message(STATUS "  System: ${CMAKE_SYSTEM_NAME}")
    message(STATUS "  NO MSVC DEPENDENCIES - Using MinGW/Zig toolchain")
endif()
