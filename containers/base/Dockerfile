# Base Development Container for Qt Multi-Platform Development
# Optimized for WSL2/WSLg with Zig toolchain
# All tools are explicitly version-pinned for reproducible builds

FROM alpine:3.18

# Explicitly define all tool versions
ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    DISPLAY=:0 \
    WAYLAND_DISPLAY=wayland-0 \
    XDG_RUNTIME_DIR=/tmp \
    ZIG_VERSION=0.11.0 \
    CMAKE_VERSION=3.27.7 \
    NINJA_VERSION=1.11.1 \
    PYTHON_VERSION=3.11.6 \
    CONAN_VERSION=2.0.13 \
    CCACHE_VERSION=4.8.3 \
    SCCACHE_VERSION=0.7.4 \
    JUST_VERSION=1.16.0

# Install minimal system dependencies (only what we can't control versions for)
RUN apk add --no-cache \
    # Essential build tools
    build-base \
    musl-dev \
    linux-headers \
    # GUI and X11 support for WSLg
    mesa-dev \
    mesa-dri-gallium \
    libx11-dev \
    libxext-dev \
    libxrender-dev \
    libxrandr-dev \
    libxinerama-dev \
    libxcursor-dev \
    libxi-dev \
    libxss-dev \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    # Audio support
    alsa-lib-dev \
    pulseaudio-dev \
    # Networking and crypto
    openssl-dev \
    ca-certificates \
    # Basic utilities
    curl \
    wget \
    tar \
    xz \
    git \
    bash \
    # Temporary build dependencies
    zlib-dev \
    libffi-dev \
    readline-dev \
    sqlite-dev \
    bzip2-dev \
    xz-dev

# Install Python from source with exact version
RUN cd /tmp && \
    wget https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tar.xz && \
    tar -xf Python-${PYTHON_VERSION}.tar.xz && \
    cd Python-${PYTHON_VERSION} && \
    ./configure \
        --prefix=/usr/local \
        --enable-optimizations \
        --with-ensurepip=install \
        --enable-shared && \
    make -j$(nproc) && \
    make install && \
    cd /tmp && \
    rm -rf Python-${PYTHON_VERSION}*

# Update library cache for Python shared libraries
RUN ldconfig

# Install CMake from source with exact version
RUN cd /tmp && \
    wget https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}.tar.gz && \
    tar -xzf cmake-${CMAKE_VERSION}.tar.gz && \
    cd cmake-${CMAKE_VERSION} && \
    ./bootstrap --prefix=/usr/local --parallel=$(nproc) && \
    make -j$(nproc) && \
    make install && \
    cd /tmp && \
    rm -rf cmake-${CMAKE_VERSION}*

# Install Ninja from source with exact version
RUN cd /tmp && \
    wget https://github.com/ninja-build/ninja/archive/v${NINJA_VERSION}.tar.gz && \
    tar -xzf v${NINJA_VERSION}.tar.gz && \
    cd ninja-${NINJA_VERSION} && \
    python3 configure.py --bootstrap && \
    cp ninja /usr/local/bin/ && \
    cd /tmp && \
    rm -rf ninja-${NINJA_VERSION}*

# Install Zig compiler with exact version
RUN cd /tmp && \
    wget https://ziglang.org/download/${ZIG_VERSION}/zig-linux-x86_64-${ZIG_VERSION}.tar.xz && \
    tar -xf zig-linux-x86_64-${ZIG_VERSION}.tar.xz && \
    mv zig-linux-x86_64-${ZIG_VERSION} /opt/zig && \
    ln -s /opt/zig/zig /usr/local/bin/zig && \
    rm zig-linux-x86_64-${ZIG_VERSION}.tar.xz

# Create Clang aliases for Zig to make build system toolchain-agnostic
# This allows the build system to use standard Clang toolchain expectations
RUN ln -s /opt/zig/zig /usr/local/bin/clang && \
    ln -s /opt/zig/zig /usr/local/bin/clang++ && \
    echo '#!/bin/bash\nexec /opt/zig/zig cc "$@"' > /usr/local/bin/zig-cc && \
    echo '#!/bin/bash\nexec /opt/zig/zig c++ "$@"' > /usr/local/bin/zig-c++ && \
    chmod +x /usr/local/bin/zig-cc /usr/local/bin/zig-c++

# Install ccache from source with exact version
RUN cd /tmp && \
    wget https://github.com/ccache/ccache/releases/download/v${CCACHE_VERSION}/ccache-${CCACHE_VERSION}.tar.xz && \
    tar -xf ccache-${CCACHE_VERSION}.tar.xz && \
    cd ccache-${CCACHE_VERSION} && \
    mkdir build && \
    cd build && \
    cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local .. && \
    make -j$(nproc) && \
    make install && \
    cd /tmp && \
    rm -rf ccache-${CCACHE_VERSION}*

# Install sccache with exact version
RUN cd /tmp && \
    wget https://github.com/mozilla/sccache/releases/download/v${SCCACHE_VERSION}/sccache-v${SCCACHE_VERSION}-x86_64-unknown-linux-musl.tar.gz && \
    tar -xzf sccache-v${SCCACHE_VERSION}-x86_64-unknown-linux-musl.tar.gz && \
    mv sccache-v${SCCACHE_VERSION}-x86_64-unknown-linux-musl/sccache /usr/local/bin/ && \
    rm -rf sccache-v${SCCACHE_VERSION}-x86_64-unknown-linux-musl*

# Install Just command runner with exact version
RUN cd /tmp && \
    wget https://github.com/casey/just/releases/download/${JUST_VERSION}/just-${JUST_VERSION}-x86_64-unknown-linux-musl.tar.gz && \
    tar -xzf just-${JUST_VERSION}-x86_64-unknown-linux-musl.tar.gz && \
    mv just /usr/local/bin/ && \
    rm just-${JUST_VERSION}-x86_64-unknown-linux-musl.tar.gz

# Install Conan with exact version using pip
RUN python3 -m pip install --no-cache-dir conan==${CONAN_VERSION}

# Create development user
RUN addgroup -g 1000 dev && \
    adduser -D -s /bin/bash -G dev -u 1000 dev && \
    echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch to development user
USER dev
WORKDIR /home/dev

# Initialize Conan with version-locked configuration
RUN conan profile detect --force

# Configure Zig as C/C++ compiler in Conan
RUN mkdir -p ~/.conan2/profiles && \
    echo "[settings]" > ~/.conan2/profiles/zig && \
    echo "os=Linux" >> ~/.conan2/profiles/zig && \
    echo "arch=x86_64" >> ~/.conan2/profiles/zig && \
    echo "compiler=gcc" >> ~/.conan2/profiles/zig && \
    echo "compiler.version=11" >> ~/.conan2/profiles/zig && \
    echo "compiler.libcxx=libstdc++11" >> ~/.conan2/profiles/zig && \
    echo "build_type=Release" >> ~/.conan2/profiles/zig && \
    echo "" >> ~/.conan2/profiles/zig && \
    echo "[conf]" >> ~/.conan2/profiles/zig && \
    echo "tools.cmake.cmaketoolchain:generator=Ninja" >> ~/.conan2/profiles/zig && \
    echo "tools.system.package_manager:mode=install" >> ~/.conan2/profiles/zig && \
    echo "tools.system.package_manager:sudo=True" >> ~/.conan2/profiles/zig

# Set up environment for caching
ENV CCACHE_DIR=/cache/ccache \
    SCCACHE_DIR=/cache/sccache \
    CONAN_USER_HOME=/cache/conan

# Create cache directories
RUN sudo mkdir -p /cache/ccache /cache/sccache /cache/conan && \
    sudo chown -R dev:dev /cache

# Set up shell environment with version-locked tools
RUN echo 'export PATH="/usr/local/bin:$PATH"' >> ~/.bashrc && \
    echo 'export CC="zig cc"' >> ~/.bashrc && \
    echo 'export CXX="zig c++"' >> ~/.bashrc && \
    echo 'export CCACHE_DIR=/cache/ccache' >> ~/.bashrc && \
    echo 'export SCCACHE_DIR=/cache/sccache' >> ~/.bashrc && \
    echo 'export CONAN_USER_HOME=/cache/conan' >> ~/.bashrc && \
    echo '# Tool versions' >> ~/.bashrc && \
    echo 'echo "Development Environment Versions:"' >> ~/.bashrc && \
    echo 'echo "  Zig: $(zig version)"' >> ~/.bashrc && \
    echo 'echo "  CMake: $(cmake --version | head -1)"' >> ~/.bashrc && \
    echo 'echo "  Ninja: $(ninja --version)"' >> ~/.bashrc && \
    echo 'echo "  Python: $(python3 --version)"' >> ~/.bashrc && \
    echo 'echo "  Conan: $(conan --version)"' >> ~/.bashrc && \
    echo 'echo "  ccache: $(ccache --version | head -1)"' >> ~/.bashrc && \
    echo 'echo "  sccache: $(sccache --version)"' >> ~/.bashrc && \
    echo 'echo "  Just: $(just --version)"' >> ~/.bashrc

# Verify all installations with exact versions
RUN echo "Verifying tool versions:" && \
    zig version && \
    cmake --version && \
    ninja --version && \
    python3 --version && \
    conan --version && \
    ccache --version && \
    sccache --version && \
    just --version

WORKDIR /workspace
CMD ["/bin/bash"]
