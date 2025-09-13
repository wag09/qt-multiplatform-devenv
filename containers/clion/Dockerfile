# CLion Development Container
# Extends base container with CLion and advanced C++ development tools

FROM qt-multiplatform-dev-base

# Switch to root for installations
USER root

# CLion version
ENV CLION_VERSION=2023.2.2 \
    CLION_BUILD=232.10072.31

# Install additional dependencies for CLion
RUN apk add --no-cache \
    # Additional GUI libraries
    gtk+3.0-dev \
    libsecret-dev \
    # Font rendering
    fontconfig \
    ttf-dejavu \
    # CLion dependencies
    libxkbcommon-dev \
    libxkbcommon-x11 \
    # Java runtime for CLion
    openjdk17-jre \
    # Additional development tools
    gdb \
    valgrind \
    strace \
    ltrace

# Download and install CLion
RUN cd /tmp && \
    wget https://download.jetbrains.com/cpp/CLion-${CLION_VERSION}.tar.gz && \
    tar -xzf CLion-${CLION_VERSION}.tar.gz && \
    mv clion-${CLION_VERSION} /opt/clion && \
    ln -s /opt/clion/bin/clion.sh /usr/local/bin/clion && \
    rm CLion-${CLION_VERSION}.tar.gz

# Create CLion configuration directory
RUN mkdir -p /home/dev/.config/JetBrains/CLion2023.2 && \
    chown -R dev:dev /home/dev/.config

# Switch back to dev user
USER dev

# Create CLion configuration
RUN mkdir -p /home/dev/.config/JetBrains/CLion2023.2/options && \
    echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<application> \n\
  <component name="CMakeSettings"> \n\
    <configurations> \n\
      <configuration PROFILE_NAME="Debug-Zig" ENABLED="true" CONFIG_NAME="Debug" GENERATION_DIR="build/linux-x86_64" /> \n\
      <configuration PROFILE_NAME="Release-Zig" ENABLED="true" CONFIG_NAME="Release" GENERATION_DIR="build/linux-x86_64-release" /> \n\
    </configurations> \n\
  </component> \n\
</application>' > /home/dev/.config/JetBrains/CLion2023.2/options/cmake.xml

# Create toolchain configuration for Zig
RUN echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<application> \n\
  <component name="CPPToolchains" version="5"> \n\
    <toolchains> \n\
      <toolchain name="Zig" toolSetKind="SYSTEM"> \n\
        <option name="KIND" value="SYSTEM" /> \n\
        <cCompiler> \n\
          <option name="EXECUTABLE" value="/usr/local/bin/zig cc" /> \n\
        </cCompiler> \n\
        <cppCompiler> \n\
          <option name="EXECUTABLE" value="/usr/local/bin/zig c++" /> \n\
        </cppCompiler> \n\
        <debugger> \n\
          <option name="EXECUTABLE" value="/usr/bin/gdb" /> \n\
        </debugger> \n\
      </toolchain> \n\
    </toolchains> \n\
  </component> \n\
</application>' > /home/dev/.config/JetBrains/CLion2023.2/options/toolchains.xml

# Create build configuration
RUN echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<application> \n\
  <component name="CMakeWorkspace" PROJECT_DIR="$APPLICATION_HOME_DIR$"> \n\
    <contentRoot DIR="$PROJECT_DIR$" /> \n\
  </component> \n\
  <component name="CMakeSettings"> \n\
    <configurations> \n\
      <configuration PROFILE_NAME="Debug-Zig" ENABLED="true" CONFIG_NAME="Debug" TOOLCHAIN_NAME="Zig" \n\
                     GENERATION_DIR="build/linux-x86_64" \n\
                     BUILD_OPTIONS="-j $(nproc)" \n\
                     BUILD_TYPE="Debug"> \n\
        <ADDITIONAL_GENERATION_ENVIRONMENT> \n\
          <envs> \n\
            <env name="CC" value="/usr/local/bin/zig cc" /> \n\
            <env name="CXX" value="/usr/local/bin/zig c++" /> \n\
            <env name="CMAKE_GENERATOR" value="Ninja" /> \n\
            <env name="CONAN_USER_HOME" value="/cache/conan" /> \n\
            <env name="CCACHE_DIR" value="/cache/ccache" /> \n\
          </envs> \n\
        </ADDITIONAL_GENERATION_ENVIRONMENT> \n\
      </configuration> \n\
      <configuration PROFILE_NAME="Release-Zig" ENABLED="true" CONFIG_NAME="Release" TOOLCHAIN_NAME="Zig" \n\
                     GENERATION_DIR="build/linux-x86_64-release" \n\
                     BUILD_OPTIONS="-j $(nproc)" \n\
                     BUILD_TYPE="Release"> \n\
        <ADDITIONAL_GENERATION_ENVIRONMENT> \n\
          <envs> \n\
            <env name="CC" value="/usr/local/bin/zig cc" /> \n\
            <env name="CXX" value="/usr/local/bin/zig c++" /> \n\
            <env name="CMAKE_GENERATOR" value="Ninja" /> \n\
            <env name="CONAN_USER_HOME" value="/cache/conan" /> \n\
            <env name="CCACHE_DIR" value="/cache/ccache" /> \n\
          </envs> \n\
        </ADDITIONAL_GENERATION_ENVIRONMENT> \n\
      </configuration> \n\
    </configurations> \n\
  </component> \n\
</application>' > /home/dev/.config/JetBrains/CLion2023.2/options/cmake.xml

# Create debugger configuration
RUN echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<application> \n\
  <component name="XDebuggerSettings"> \n\
    <data-views /> \n\
    <general /> \n\
    <debuggers> \n\
      <debugger id="GDBDriver"> \n\
        <option name="VALUES_FILTER_ENABLED" value="false" /> \n\
      </debugger> \n\
    </debuggers> \n\
  </component> \n\
</application>' > /home/dev/.config/JetBrains/CLion2023.2/options/debugger.xml

# Create code style configuration
RUN echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<application> \n\
  <component name="CodeStyleSettingsManager"> \n\
    <option name="PER_PROJECT_SETTINGS"> \n\
      <value> \n\
        <option name="OTHER_INDENT_OPTIONS"> \n\
          <value> \n\
            <option name="INDENT_SIZE" value="4" /> \n\
            <option name="TAB_SIZE" value="4" /> \n\
            <option name="USE_TAB_CHARACTER" value="false" /> \n\
          </value> \n\
        </option> \n\
        <codeStyleSettings language="C/C++"> \n\
          <option name="INDENT_SIZE" value="4" /> \n\
          <option name="TAB_SIZE" value="4" /> \n\
        </codeStyleSettings> \n\
      </value> \n\
    </option> \n\
    <option name="USE_PER_PROJECT_SETTINGS" value="true" /> \n\
  </component> \n\
</application>' > /home/dev/.config/JetBrains/CLion2023.2/options/code.style.xml

# Create run configuration template
RUN mkdir -p /home/dev/.config/JetBrains/CLion2023.2/runConfigurations && \
    echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<component name="ProjectRunConfigurationManager"> \n\
  <configuration default="false" name="Qt Application" type="CMakeRunConfiguration" factoryName="Application" REDIRECT_INPUT="false" ELEVATE="false" USE_EXTERNAL_CONSOLE="false" PASS_PARENT_ENVS_2="true" PROJECT_NAME="QtMultiPlatformApp" TARGET_NAME="QtMultiPlatformApp" CONFIG_NAME="Debug-Zig" RUN_TARGET_PROJECT_NAME="QtMultiPlatformApp" RUN_TARGET_NAME="QtMultiPlatformApp"> \n\
    <envs> \n\
      <env name="DISPLAY" value="$DISPLAY$" /> \n\
      <env name="QT_QPA_PLATFORM" value="xcb" /> \n\
      <env name="QT_X11_NO_MITSHM" value="1" /> \n\
    </envs> \n\
    <method v="2"> \n\
      <option name="com.jetbrains.cidr.execution.CidrBuildBeforeRunTaskProvider$BuildBeforeRunTask" enabled="true" /> \n\
    </method> \n\
  </configuration> \n\
</component>' > /home/dev/.config/JetBrains/CLion2023.2/runConfigurations/Qt_Application.xml

# Create project template
RUN mkdir -p /home/dev/.config/JetBrains/CLion2023.2/templates && \
    echo 'cmake_minimum_required(VERSION 3.20) \n\
project(QtMultiPlatformApp) \n\
\n\
set(CMAKE_CXX_STANDARD 17) \n\
set(CMAKE_CXX_STANDARD_REQUIRED ON) \n\
\n\
# Enable compile_commands.json for better IDE support \n\
set(CMAKE_EXPORT_COMPILE_COMMANDS ON) \n\
\n\
# Use Conan for dependency management \n\
include(${CMAKE_BINARY_DIR}/conan_toolchain.cmake OPTIONAL) \n\
\n\
find_package(Qt5 REQUIRED COMPONENTS Core Widgets Qml Quick) \n\
find_package(OpenCV REQUIRED) \n\
find_package(PkgConfig REQUIRED) \n\
pkg_check_modules(GSTREAMER REQUIRED gstreamer-1.0) \n\
find_package(GDAL REQUIRED) \n\
\n\
add_executable(${PROJECT_NAME} \n\
    src/main.cpp \n\
    src/mainwindow.cpp \n\
    src/mainwindow.h \n\
    resources/main.qml \n\
) \n\
\n\
target_link_libraries(${PROJECT_NAME} \n\
    Qt5::Core \n\
    Qt5::Widgets \n\
    Qt5::Qml \n\
    Qt5::Quick \n\
    ${OpenCV_LIBS} \n\
    ${GSTREAMER_LIBRARIES} \n\
    ${GDAL_LIBRARIES} \n\
) \n\
\n\
# Enable testing \n\
enable_testing() \n\
add_subdirectory(tests)' > /home/dev/.config/JetBrains/CLion2023.2/templates/CMakeLists.txt.template

# Set up workspace settings
WORKDIR /workspace

# Create startup script for CLion with proper environment
RUN echo '#!/bin/bash \n\
export DISPLAY=${DISPLAY:-:0} \n\
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0} \n\
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/tmp} \n\
export QT_QPA_PLATFORM=xcb \n\
export QT_X11_NO_MITSHM=1 \n\
export CC="zig cc" \n\
export CXX="zig c++" \n\
export CMAKE_GENERATOR=Ninja \n\
export CONAN_USER_HOME=/cache/conan \n\
export CCACHE_DIR=/cache/ccache \n\
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk \n\
\n\
# Show environment info \n\
echo "CLion Development Environment" \n\
echo "Zig: $(zig version)" \n\
echo "CMake: $(cmake --version | head -1)" \n\
echo "Ninja: $(ninja --version)" \n\
echo "Conan: $(conan --version)" \n\
echo "Java: $(java -version 2>&1 | head -1)" \n\
echo "" \n\
\n\
# Launch CLion \n\
exec clion "$@"' > /home/dev/start-clion.sh && \
    chmod +x /home/dev/start-clion.sh

# Default command launches CLion
CMD ["/home/dev/start-clion.sh", "/workspace"]
