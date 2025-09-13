# Cross-Compilation Support Module
# Configures cross-compilation settings for Clang-like compilers (Clang, Zig cc)
# Build system is toolchain-agnostic - works with any Clang-compatible compiler

# Only configure cross-compilation if we're actually cross-compiling
if(CMAKE_CROSSCOMPILING OR DEFINED CMAKE_C_COMPILER_TARGET)
    message(STATUS "Configuring cross-compilation support")
    
    # Set cross-compilation flags based on target platform
    if(TARGET_PLATFORM STREQUAL "windows-x86_64")
        # Cross-compile to Windows using MinGW ABI (NO MSVC)
        set(CMAKE_SYSTEM_NAME Windows)
        set(CMAKE_SYSTEM_PROCESSOR x86_64)
        
        # Clang-style cross-compilation target
        set(CMAKE_C_COMPILER_TARGET "x86_64-windows-gnu")
        set(CMAKE_CXX_COMPILER_TARGET "x86_64-windows-gnu")
        
        # Windows-specific cross-compilation settings
        set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
        set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
        set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
        set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
        
        # Windows system libraries (MinGW compatible)
        set(CMAKE_SYSTEM_LIBRARIES
            kernel32
            user32
            gdi32
            winspool
            shell32
            ole32
            oleaut32
            uuid
            comdlg32
            advapi32
            ws2_32
            winmm
            imm32
            version
        )
        
    elseif(TARGET_PLATFORM STREQUAL "linux-armv8")
        # Cross-compile to ARM64 Linux
        set(CMAKE_SYSTEM_NAME Linux)
        set(CMAKE_SYSTEM_PROCESSOR aarch64)
        
        # Clang-style cross-compilation target
        set(CMAKE_C_COMPILER_TARGET "aarch64-linux-musl")
        set(CMAKE_CXX_COMPILER_TARGET "aarch64-linux-musl")
        
        # ARM64-specific cross-compilation settings
        set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
        set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
        set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
        set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
        
    elseif(TARGET_PLATFORM STREQUAL "linux-x86_64")
        # Native or cross-compile to x86_64 Linux with musl
        set(CMAKE_SYSTEM_NAME Linux)
        set(CMAKE_SYSTEM_PROCESSOR x86_64)
        
        # Clang-style target for musl libc
        set(CMAKE_C_COMPILER_TARGET "x86_64-linux-musl")
        set(CMAKE_CXX_COMPILER_TARGET "x86_64-linux-musl")
    endif()
    
    # Common cross-compilation settings
    set(CMAKE_CROSSCOMPILING TRUE)
    
    # Disable tests when cross-compiling (unless explicitly enabled)
    if(NOT DEFINED ENABLE_TESTING_CROSS_COMPILE)
        set(ENABLE_TESTING_CROSS_COMPILE OFF)
    endif()
    
    if(NOT ENABLE_TESTING_CROSS_COMPILE)
        set(CMAKE_DISABLE_TESTING ON)
    endif()
    
    message(STATUS "Cross-compilation configuration:")
    message(STATUS "  Target System: ${CMAKE_SYSTEM_NAME}")
    message(STATUS "  Target Processor: ${CMAKE_SYSTEM_PROCESSOR}")
    message(STATUS "  C Compiler Target: ${CMAKE_C_COMPILER_TARGET}")
    message(STATUS "  CXX Compiler Target: ${CMAKE_CXX_COMPILER_TARGET}")
    
else()
    message(STATUS "Native compilation detected")
endif()

# Clang-like compiler cross-compilation helpers
# Works with Clang, Zig cc, or any Clang-compatible compiler
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR CMAKE_CXX_COMPILER MATCHES "clang")
    # Function to add Clang-style cross-compilation flags
    function(add_clang_cross_compile_flags target)
        if(CMAKE_CROSSCOMPILING)
            # Add target-specific flags using standard Clang syntax
            if(CMAKE_C_COMPILER_TARGET)
                target_compile_options(${target} PRIVATE
                    $<$<COMPILE_LANGUAGE:C>:--target=${CMAKE_C_COMPILER_TARGET}>
                )
            endif()
            
            if(CMAKE_CXX_COMPILER_TARGET)
                target_compile_options(${target} PRIVATE
                    $<$<COMPILE_LANGUAGE:CXX>:--target=${CMAKE_CXX_COMPILER_TARGET}>
                )
            endif()
            
            # Add target-specific linker flags
            if(CMAKE_CXX_COMPILER_TARGET)
                target_link_options(${target} PRIVATE
                    --target=${CMAKE_CXX_COMPILER_TARGET}
                )
            endif()
        endif()
    endfunction()
    
    # Function to configure static linking (musl)
    function(configure_static_linking target)
        if(CMAKE_C_COMPILER_TARGET MATCHES "musl" OR CMAKE_CXX_COMPILER_TARGET MATCHES "musl")
            target_compile_options(${target} PRIVATE
                -static
            )
            target_link_options(${target} PRIVATE
                -static
            )
            message(STATUS "Configured ${target} for static linking with musl")
        endif()
    endfunction()
    
else()
    # Fallback functions for non-Clang compilers
    function(add_clang_cross_compile_flags target)
        message(WARNING "Cross-compilation flags not supported for compiler: ${CMAKE_CXX_COMPILER_ID}")
    endfunction()
    
    function(configure_static_linking target)
        # No-op for non-Clang compilers
    endfunction()
endif()

# Generic cross-compilation validation
if(CMAKE_CROSSCOMPILING)
    # Verify that we have the necessary tools
    if(NOT CMAKE_C_COMPILER_TARGET AND NOT CMAKE_CXX_COMPILER_TARGET)
        message(WARNING "Cross-compiling but no compiler targets set. This may cause issues.")
    endif()
    
    # Warn about potential issues
    if(TARGET_PLATFORM STREQUAL "windows-x86_64")
        message(STATUS "Cross-compiling to Windows - ensure Qt5 is built with MinGW, not MSVC")
        message(STATUS "MSVC-built Qt libraries are NOT compatible with this build system")
    endif()
    
    # Verify compiler is Clang-compatible for cross-compilation
    if(NOT (CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR CMAKE_CXX_COMPILER MATCHES "clang"))
        message(WARNING "Cross-compilation works best with Clang-compatible compilers")
        message(STATUS "Current compiler: ${CMAKE_CXX_COMPILER} (${CMAKE_CXX_COMPILER_ID})")
    endif()
endif()

# Export cross-compilation helper functions
set(CROSS_COMPILE_HELPERS_AVAILABLE TRUE CACHE BOOL "Cross-compilation helper functions available")
