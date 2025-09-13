# Qt Creator Development Container
# Extends base container with Qt Creator and Qt development tools

FROM qt-multiplatform-dev-base

# Switch to root for installations
USER root

# Qt Creator and Qt versions
ENV QTCREATOR_VERSION=11.0.3 \
    QT_VERSION=5.15.11

# Install additional dependencies for Qt Creator
RUN apk add --no-cache \
    # Additional GUI libraries
    gtk+3.0-dev \
    libsecret-dev \
    # Font rendering
    fontconfig \
    ttf-dejavu \
    # Qt Creator dependencies
    libxkbcommon-dev \
    libxkbcommon-x11 \
    # Additional development tools
    gdb \
    valgrind

# Download and install Qt Creator
RUN cd /tmp && \
    wget https://download.qt.io/official_releases/qtcreator/11.0/11.0.3/qt-creator-opensource-linux-x86_64-11.0.3.run && \
    chmod +x qt-creator-opensource-linux-x86_64-11.0.3.run && \
    ./qt-creator-opensource-linux-x86_64-11.0.3.run --script /dev/null --platform minimal && \
    mv qt-creator-opensource-linux-x86_64-11.0.3 /opt/qtcreator && \
    ln -s /opt/qtcreator/bin/qtcreator /usr/local/bin/qtcreator && \
    rm qt-creator-opensource-linux-x86_64-11.0.3.run

# Alternative: Install Qt Creator from source (more reliable for headless install)
RUN cd /tmp && \
    wget https://download.qt.io/official_releases/qtcreator/11.0/11.0.3/qt-creator-opensource-src-11.0.3.tar.xz && \
    tar -xf qt-creator-opensource-src-11.0.3.tar.xz && \
    cd qt-creator-opensource-src-11.0.3 && \
    mkdir build && cd build && \
    cmake -DCMAKE_BUILD_TYPE=Release \
          -DCMAKE_INSTALL_PREFIX=/opt/qtcreator \
          -DCMAKE_PREFIX_PATH=/usr/local \
          .. && \
    make -j$(nproc) && \
    make install && \
    ln -sf /opt/qtcreator/bin/qtcreator /usr/local/bin/qtcreator && \
    cd /tmp && \
    rm -rf qt-creator-opensource-src-11.0.3*

# Create Qt Creator configuration directory
RUN mkdir -p /home/dev/.config/QtProject && \
    chown -R dev:dev /home/dev/.config

# Switch back to dev user
USER dev

# Create Qt Creator configuration
RUN mkdir -p /home/dev/.config/QtProject/QtCreator && \
    echo '[General] \n\
OverrideLanguage=en \n\
[CMakeProjectManager] \n\
AutorunCMake=true \n\
NinjaPath=/usr/local/bin/ninja \n\
[CppEditor] \n\
UseBuiltinCodeModel=true \n\
[Debugger] \n\
GdbPath=/usr/bin/gdb \n\
[ProjectExplorer] \n\
BuildBeforeDeploy=true \n\
SaveBeforeBuild=true \n\
[TextEditor] \n\
TabSize=4 \n\
IndentSize=4 \n\
TabPolicy=0 \n\
[Environment] \n\
CC=/usr/local/bin/zig cc \n\
CXX=/usr/local/bin/zig c++ \n\
CMAKE_GENERATOR=Ninja \n\
CONAN_USER_HOME=/cache/conan \n\
CCACHE_DIR=/cache/ccache' > /home/dev/.config/QtProject/QtCreator/QtCreator.ini

# Create CMake configuration for Qt Creator
RUN mkdir -p /home/dev/.config/QtProject/qtcreator/cmaketools && \
    echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<!DOCTYPE QtCreatorProject> \n\
<qtcreator> \n\
 <data> \n\
  <variable>ProjectExplorer.Project.ActiveTarget</variable> \n\
  <value type="int">0</value> \n\
 </data> \n\
 <data> \n\
  <variable>ProjectExplorer.Project.EditorSettings</variable> \n\
  <valuemap type="QVariantMap"> \n\
   <value type="bool" key="EditorConfiguration.AutoIndent">true</value> \n\
   <value type="bool" key="EditorConfiguration.AutoSpacesForTabs">false</value> \n\
   <value type="int" key="EditorConfiguration.TabSize">4</value> \n\
  </valuemap> \n\
 </data> \n\
</qtcreator>' > /home/dev/.config/QtProject/qtcreator/cmaketools/CMakeLists.txt.user

# Create kit configuration for Zig compiler
RUN mkdir -p /home/dev/.config/QtProject/qtcreator/profiles && \
    echo '<?xml version="1.0" encoding="UTF-8"?> \n\
<!DOCTYPE QtCreatorProfiles> \n\
<qtcreator> \n\
 <data> \n\
  <variable>Profile.Count</variable> \n\
  <value type="int">1</value> \n\
 </data> \n\
 <data> \n\
  <variable>Profile.0</variable> \n\
  <valuemap type="QVariantMap"> \n\
   <value type="QString" key="PE.Profile.Name">Zig Kit</value> \n\
   <value type="QString" key="PE.Profile.Id">{zig-kit}</value> \n\
   <valuemap type="QVariantMap" key="PE.Profile.Data"> \n\
    <value type="QString" key="CMakeProjectManager.CMakeKitInformation.CMakeTool">/usr/local/bin/cmake</value> \n\
    <value type="QString" key="CMakeProjectManager.CMakeKitInformation.Generator">Ninja</value> \n\
    <value type="QString" key="Debugger.Information">/usr/bin/gdb</value> \n\
    <value type="QString" key="ProjectExplorer.ToolChain.C">/usr/local/bin/zig cc</value> \n\
    <value type="QString" key="ProjectExplorer.ToolChain.Cxx">/usr/local/bin/zig c++</value> \n\
   </valuemap> \n\
  </valuemap> \n\
 </data> \n\
</qtcreator>' > /home/dev/.config/QtProject/qtcreator/profiles/default.xml

# Create project template for Qt/QML applications
RUN mkdir -p /home/dev/.config/QtProject/qtcreator/templates && \
    echo 'cmake_minimum_required(VERSION 3.20) \n\
project(QtMultiPlatformApp) \n\
\n\
set(CMAKE_CXX_STANDARD 17) \n\
set(CMAKE_CXX_STANDARD_REQUIRED ON) \n\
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
)' > /home/dev/.config/QtProject/qtcreator/templates/CMakeLists.txt.template

# Set up workspace settings
WORKDIR /workspace

# Create startup script for Qt Creator with proper environment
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
\n\
# Show environment info \n\
echo "Qt Creator Development Environment" \n\
echo "Zig: $(zig version)" \n\
echo "CMake: $(cmake --version | head -1)" \n\
echo "Ninja: $(ninja --version)" \n\
echo "Conan: $(conan --version)" \n\
echo "" \n\
\n\
# Launch Qt Creator \n\
exec qtcreator "$@"' > /home/dev/start-qtcreator.sh && \
    chmod +x /home/dev/start-qtcreator.sh

# Default command launches Qt Creator
CMD ["/home/dev/start-qtcreator.sh", "/workspace"]
