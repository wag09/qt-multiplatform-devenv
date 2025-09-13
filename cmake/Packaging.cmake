# Packaging Module
# Configures CPack for cross-platform package generation

# Include CPack
include(CPack)

# Basic package information
set(CPACK_PACKAGE_NAME "QtMultiPlatformApp")
set(CPACK_PACKAGE_VENDOR "Development Team")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Qt Multi-Platform Application with GStreamer, OpenCV, and GDAL")
set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
set(CPACK_PACKAGE_VERSION_MAJOR ${PROJECT_VERSION_MAJOR})
set(CPACK_PACKAGE_VERSION_MINOR ${PROJECT_VERSION_MINOR})
set(CPACK_PACKAGE_VERSION_PATCH ${PROJECT_VERSION_PATCH})

# Package file name
set(CPACK_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_VERSION}-${TARGET_PLATFORM}")

# License and readme files
set(CPACK_PACKAGE_DESCRIPTION_FILE "${CMAKE_CURRENT_SOURCE_DIR}/README.md")
set(CPACK_RESOURCE_FILE_LICENSE "${CMAKE_CURRENT_SOURCE_DIR}/LICENSE")
set(CPACK_RESOURCE_FILE_README "${CMAKE_CURRENT_SOURCE_DIR}/README.md")

# Platform-specific packaging configuration
if(TARGET_PLATFORM STREQUAL "windows-x86_64")
    # Windows packaging with NSIS or ZIP
    set(CPACK_GENERATOR "ZIP;NSIS")
    
    # NSIS specific settings
    set(CPACK_NSIS_DISPLAY_NAME "Qt Multi-Platform Application")
    set(CPACK_NSIS_PACKAGE_NAME "QtMultiPlatformApp")
    set(CPACK_NSIS_CONTACT "development@example.com")
    set(CPACK_NSIS_HELP_LINK "https://github.com/your-org/qt-multiplatform-dev")
    set(CPACK_NSIS_URL_INFO_ABOUT "https://github.com/your-org/qt-multiplatform-dev")
    set(CPACK_NSIS_MODIFY_PATH ON)
    
    # Include Visual C++ Redistributable (MinGW doesn't need this, but keep for compatibility)
    # set(CPACK_NSIS_EXTRA_INSTALL_COMMANDS "ExecWait '\\\"$INSTDIR\\\\vcredist_x64.exe\\\" /quiet'")
    
    # Windows-specific files to include
    set(CPACK_INSTALL_CMAKE_PROJECTS
        "${CMAKE_BINARY_DIR};${PROJECT_NAME};ALL;/"
    )
    
elseif(TARGET_PLATFORM MATCHES "linux-.*")
    # Linux packaging with DEB, RPM, and TGZ
    set(CPACK_GENERATOR "DEB;RPM;TGZ")
    
    # DEB specific settings
    set(CPACK_DEBIAN_PACKAGE_MAINTAINER "Development Team <development@example.com>")
    set(CPACK_DEBIAN_PACKAGE_SECTION "graphics")
    set(CPACK_DEBIAN_PACKAGE_PRIORITY "optional")
    set(CPACK_DEBIAN_PACKAGE_HOMEPAGE "https://github.com/your-org/qt-multiplatform-dev")
    
    # Debian dependencies (system packages)
    set(CPACK_DEBIAN_PACKAGE_DEPENDS 
        "libc6 (>= 2.17), libgcc-s1 (>= 3.0), libstdc++6 (>= 5.2)")
    
    # RPM specific settings
    set(CPACK_RPM_PACKAGE_SUMMARY "Qt Multi-Platform Application")
    set(CPACK_RPM_PACKAGE_DESCRIPTION "A Qt application demonstrating GStreamer, OpenCV, and GDAL integration")
    set(CPACK_RPM_PACKAGE_GROUP "Applications/Graphics")
    set(CPACK_RPM_PACKAGE_LICENSE "MIT")
    set(CPACK_RPM_PACKAGE_URL "https://github.com/your-org/qt-multiplatform-dev")
    
    # RPM dependencies
    set(CPACK_RPM_PACKAGE_REQUIRES "glibc >= 2.17")
    
    # Architecture-specific settings
    if(TARGET_PLATFORM STREQUAL "linux-armv8")
        set(CPACK_DEBIAN_PACKAGE_ARCHITECTURE "arm64")
        set(CPACK_RPM_PACKAGE_ARCHITECTURE "aarch64")
    else()
        set(CPACK_DEBIAN_PACKAGE_ARCHITECTURE "amd64")
        set(CPACK_RPM_PACKAGE_ARCHITECTURE "x86_64")
    endif()
endif()

# LGPL compliance packaging
if(LGPL_COMPLIANCE)
    # Include LGPL compliance documentation
    install(FILES 
        "${CMAKE_BINARY_DIR}/lgpl-compliance/LGPL_NOTICE.txt"
        DESTINATION ${CMAKE_INSTALL_DOCDIR}
        COMPONENT documentation
        OPTIONAL
    )
    
    # Include shared libraries in package
    if(TARGET_PLATFORM STREQUAL "windows-x86_64")
        # Windows: Include DLLs
        install(CODE "
            include(BundleUtilities)
            set(APPS \"\${CMAKE_INSTALL_PREFIX}/bin/qt-multiplatform-app.exe\")
            set(DIRS \"\${CMAKE_INSTALL_PREFIX}/bin\" \"\${CMAKE_INSTALL_PREFIX}/lib\")
            fixup_bundle(\"\${APPS}\" \"\" \"\${DIRS}\")
        " COMPONENT Runtime)
        
    elseif(TARGET_PLATFORM MATCHES "linux-.*")
        # Linux: Include .so files
        install(CODE "
            file(GET_RUNTIME_DEPENDENCIES
                EXECUTABLES \${CMAKE_INSTALL_PREFIX}/bin/qt-multiplatform-app
                RESOLVED_DEPENDENCIES_VAR RESOLVED_DEPS
                UNRESOLVED_DEPENDENCIES_VAR UNRESOLVED_DEPS
                DIRECTORIES \${CMAKE_INSTALL_PREFIX}/lib
            )
            foreach(DEP \${RESOLVED_DEPS})
                file(INSTALL \${DEP} DESTINATION \${CMAKE_INSTALL_PREFIX}/lib)
            endforeach()
        " COMPONENT Runtime)
    endif()
endif()

# Component-based packaging
set(CPACK_COMPONENTS_ALL Runtime Development Documentation)

# Runtime component
set(CPACK_COMPONENT_RUNTIME_DISPLAY_NAME "Application Runtime")
set(CPACK_COMPONENT_RUNTIME_DESCRIPTION "Main application executable and required libraries")
set(CPACK_COMPONENT_RUNTIME_REQUIRED TRUE)

# Development component
set(CPACK_COMPONENT_DEVELOPMENT_DISPLAY_NAME "Development Files")
set(CPACK_COMPONENT_DEVELOPMENT_DESCRIPTION "Headers and development files")
set(CPACK_COMPONENT_DEVELOPMENT_DEPENDS Runtime)

# Documentation component
set(CPACK_COMPONENT_DOCUMENTATION_DISPLAY_NAME "Documentation")
set(CPACK_COMPONENT_DOCUMENTATION_DESCRIPTION "User documentation and LGPL compliance information")

# Source packaging
set(CPACK_SOURCE_GENERATOR "TGZ;ZIP")
set(CPACK_SOURCE_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_VERSION}-src")

# Ignore files for source packaging
set(CPACK_SOURCE_IGNORE_FILES
    "/\\.git/"
    "/\\.gitignore"
    "/build/"
    "/dist/"
    "\\.DS_Store"
    "\\.vscode/"
    "\\.idea/"
    "/\\.conan/"
    "__pycache__/"
    "\\.pyc$"
    "\\.pyo$"
)

# Custom packaging targets
add_custom_target(package-all
    COMMAND ${CMAKE_CPACK_COMMAND} --config CPackConfig.cmake
    COMMAND ${CMAKE_CPACK_COMMAND} --config CPackSourceConfig.cmake
    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
    COMMENT "Creating all packages (binary and source)"
)

add_custom_target(package-runtime
    COMMAND ${CMAKE_CPACK_COMMAND} -C Runtime
    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
    COMMENT "Creating runtime package"
)

# Platform-specific package validation
if(TARGET_PLATFORM STREQUAL "windows-x86_64")
    # Validate Windows package
    add_custom_target(validate-package-windows
        COMMAND powershell -Command "
            if (Test-Path '${CMAKE_BINARY_DIR}/${CPACK_PACKAGE_FILE_NAME}.zip') {
                Write-Host 'Windows ZIP package created successfully'
                Expand-Archive -Path '${CMAKE_BINARY_DIR}/${CPACK_PACKAGE_FILE_NAME}.zip' -DestinationPath '${CMAKE_BINARY_DIR}/package-test' -Force
                if (Test-Path '${CMAKE_BINARY_DIR}/package-test/bin/qt-multiplatform-app.exe') {
                    Write-Host 'Package validation: PASSED'
                } else {
                    Write-Error 'Package validation: FAILED - executable not found'
                }
            } else {
                Write-Error 'Package not found'
            }
        "
        DEPENDS package
        COMMENT "Validating Windows package"
    )
    
elseif(TARGET_PLATFORM MATCHES "linux-.*")
    # Validate Linux package
    add_custom_target(validate-package-linux
        COMMAND bash -c "
            if [ -f '${CMAKE_BINARY_DIR}/${CPACK_PACKAGE_FILE_NAME}.tar.gz' ]; then
                echo 'Linux TGZ package created successfully'
                mkdir -p '${CMAKE_BINARY_DIR}/package-test'
                tar -xzf '${CMAKE_BINARY_DIR}/${CPACK_PACKAGE_FILE_NAME}.tar.gz' -C '${CMAKE_BINARY_DIR}/package-test'
                if [ -f '${CMAKE_BINARY_DIR}/package-test/bin/qt-multiplatform-app' ]; then
                    echo 'Package validation: PASSED'
                    # Check if executable is properly linked
                    ldd '${CMAKE_BINARY_DIR}/package-test/bin/qt-multiplatform-app' > /dev/null && echo 'Linking validation: PASSED' || echo 'Linking validation: FAILED'
                else
                    echo 'Package validation: FAILED - executable not found'
                    exit 1
                fi
            else
                echo 'Package not found'
                exit 1
            fi
        "
        DEPENDS package
        COMMENT "Validating Linux package"
    )
endif()

# Print packaging configuration summary
message(STATUS "")
message(STATUS "Packaging Configuration:")
message(STATUS "  Package Name: ${CPACK_PACKAGE_NAME}")
message(STATUS "  Version: ${CPACK_PACKAGE_VERSION}")
message(STATUS "  Target Platform: ${TARGET_PLATFORM}")
message(STATUS "  Generators: ${CPACK_GENERATOR}")
message(STATUS "  Package File: ${CPACK_PACKAGE_FILE_NAME}")
message(STATUS "  LGPL Compliance: ${LGPL_COMPLIANCE}")
message(STATUS "")
