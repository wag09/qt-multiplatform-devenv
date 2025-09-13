# LGPL Compliance Module
# Ensures proper handling of LGPL-licensed libraries (Qt, GStreamer, etc.)

# Enable LGPL compliance by default
if(NOT DEFINED LGPL_COMPLIANCE)
    set(LGPL_COMPLIANCE ON CACHE BOOL "Enable LGPL compliance features")
endif()

if(LGPL_COMPLIANCE)
    message(STATUS "LGPL Compliance: ENABLED")
    
    # Force shared libraries for LGPL compliance
    set(BUILD_SHARED_LIBS ON CACHE BOOL "Build shared libraries for LGPL compliance" FORCE)
    
    # Ensure Qt is built as shared libraries
    set(Qt5_SHARED ON)
    
    # Configure library linking preferences
    set(CMAKE_FIND_LIBRARY_SUFFIXES_BACKUP ${CMAKE_FIND_LIBRARY_SUFFIXES})
    if(WIN32)
        # On Windows, prefer .dll.a (import libraries) over .a (static libraries)
        set(CMAKE_FIND_LIBRARY_SUFFIXES .dll.a .lib .a)
    else()
        # On Unix, prefer .so over .a
        set(CMAKE_FIND_LIBRARY_SUFFIXES .so .dylib .a)
    endif()
    
    # Function to ensure a target uses shared libraries
    function(ensure_shared_linking target)
        # Get all linked libraries
        get_target_property(LINKED_LIBS ${target} LINK_LIBRARIES)
        if(LINKED_LIBS)
            foreach(lib ${LINKED_LIBS})
                # Check if this is a Qt library
                if(lib MATCHES "Qt5::")
                    # Ensure Qt libraries are shared
                    get_target_property(LIB_TYPE ${lib} TYPE)
                    if(LIB_TYPE STREQUAL "STATIC_LIBRARY")
                        message(WARNING "Qt library ${lib} is static - this may violate LGPL compliance")
                    endif()
                endif()
            endforeach()
        endif()
    endfunction()
    
    # Function to copy shared libraries for deployment
    function(copy_shared_libraries target destination)
        if(WIN32)
            # Copy DLLs on Windows
            add_custom_command(TARGET ${target} POST_BUILD
                COMMAND ${CMAKE_COMMAND} -E make_directory ${destination}
                COMMENT "Creating deployment directory"
            )
            
            # Copy Qt DLLs
            if(TARGET Qt5::Core)
                get_target_property(QT_CORE_LOCATION Qt5::Core LOCATION)
                get_filename_component(QT_BIN_DIR ${QT_CORE_LOCATION} DIRECTORY)
                
                add_custom_command(TARGET ${target} POST_BUILD
                    COMMAND ${CMAKE_COMMAND} -E copy_if_different
                        "${QT_BIN_DIR}/Qt5Core.dll"
                        "${QT_BIN_DIR}/Qt5Gui.dll"
                        "${QT_BIN_DIR}/Qt5Widgets.dll"
                        "${QT_BIN_DIR}/Qt5Qml.dll"
                        "${QT_BIN_DIR}/Qt5Quick.dll"
                        "${QT_BIN_DIR}/Qt5Network.dll"
                        "${QT_BIN_DIR}/Qt5Multimedia.dll"
                        "${QT_BIN_DIR}/Qt5MultimediaWidgets.dll"
                        ${destination}
                    COMMENT "Copying Qt shared libraries"
                )
            endif()
            
        else()
            # Copy .so files on Linux
            add_custom_command(TARGET ${target} POST_BUILD
                COMMAND ${CMAKE_COMMAND} -E make_directory ${destination}
                COMMENT "Creating deployment directory"
            )
            
            # Use ldd to find and copy shared library dependencies
            add_custom_command(TARGET ${target} POST_BUILD
                COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/scripts/copy_shared_libs.sh $<TARGET_FILE:${target}> ${destination}
                COMMENT "Copying shared library dependencies"
            )
        endif()
    endfunction()
    
    # Function to generate LGPL compliance documentation
    function(generate_lgpl_docs target)
        set(LGPL_DOC_DIR "${CMAKE_BINARY_DIR}/lgpl-compliance")
        file(MAKE_DIRECTORY ${LGPL_DOC_DIR})
        
        # Create LGPL compliance notice
        file(WRITE "${LGPL_DOC_DIR}/LGPL_NOTICE.txt"
"LGPL COMPLIANCE NOTICE
======================

This application uses libraries licensed under the GNU Lesser General Public License (LGPL):

- Qt ${Qt5_VERSION} - https://www.qt.io/
- GStreamer - https://gstreamer.freedesktop.org/
- Other LGPL libraries as listed below

LGPL REQUIREMENTS:
- You have the right to modify and redistribute these libraries
- Source code for LGPL libraries is available from their respective projects
- This application is dynamically linked to LGPL libraries (shared libraries)
- You may replace the LGPL libraries with modified versions

LIBRARY LOCATIONS:
")
        
        # Add library information
        if(TARGET Qt5::Core)
            get_target_property(QT_CORE_LOCATION Qt5::Core LOCATION)
            file(APPEND "${LGPL_DOC_DIR}/LGPL_NOTICE.txt"
                "- Qt libraries: ${QT_CORE_LOCATION}\n")
        endif()
        
        # Copy LGPL license text
        file(COPY "${CMAKE_CURRENT_SOURCE_DIR}/licenses/LGPL-3.0.txt"
             DESTINATION "${LGPL_DOC_DIR}/"
             OPTIONAL)
        
        # Install compliance documentation
        install(DIRECTORY "${LGPL_DOC_DIR}/"
                DESTINATION "${CMAKE_INSTALL_DOCDIR}/lgpl-compliance"
                COMPONENT documentation)
    endfunction()
    
    # Function to validate LGPL compliance
    function(validate_lgpl_compliance target)
        # Check that we're not statically linking LGPL libraries
        get_target_property(LINK_LIBRARIES ${target} LINK_LIBRARIES)
        if(LINK_LIBRARIES)
            foreach(lib ${LINK_LIBRARIES})
                if(lib MATCHES "Qt5::")
                    get_target_property(LIB_TYPE ${lib} TYPE)
                    if(LIB_TYPE STREQUAL "STATIC_LIBRARY")
                        message(SEND_ERROR "LGPL Compliance Error: ${lib} is statically linked")
                    endif()
                endif()
            endforeach()
        endif()
        
        # Verify shared library usage
        if(BUILD_SHARED_LIBS)
            message(STATUS "LGPL Compliance: Using shared libraries ✓")
        else()
            message(WARNING "LGPL Compliance: BUILD_SHARED_LIBS is OFF")
        endif()
    endfunction()
    
else()
    message(STATUS "LGPL Compliance: DISABLED")
    
    # Dummy functions when LGPL compliance is disabled
    function(ensure_shared_linking target)
        # No-op
    endfunction()
    
    function(copy_shared_libraries target destination)
        # No-op
    endfunction()
    
    function(generate_lgpl_docs target)
        # No-op
    endfunction()
    
    function(validate_lgpl_compliance target)
        # No-op
    endfunction()
endif()

# Export LGPL compliance status
set(LGPL_COMPLIANCE_ENABLED ${LGPL_COMPLIANCE} CACHE BOOL "LGPL compliance is enabled")

# Print LGPL compliance summary
if(LGPL_COMPLIANCE)
    message(STATUS "")
    message(STATUS "LGPL Compliance Configuration:")
    message(STATUS "  Shared Libraries: ${BUILD_SHARED_LIBS}")
    message(STATUS "  Qt Shared: ${Qt5_SHARED}")
    message(STATUS "  Compliance Docs: Will be generated")
    message(STATUS "  Library Copying: Enabled for deployment")
    message(STATUS "")
endif()
