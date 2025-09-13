# Qt Multi-Platform Development Environment
# Justfile for WSL2/WSLg optimized containerized development

# Default recipe - show available commands
default:
    @just --list

# Variables
project_name := "qt-multiplatform-dev"
base_image := project_name + "-base"
vscode_image := project_name + "-vscode"
qtcreator_image := project_name + "-qtcreator"
clion_image := project_name + "-clion"

# Detect if running in WSL2
wsl2_check := `if [ -f /proc/version ] && grep -q Microsoft /proc/version; then echo "true"; else echo "false"; fi`

# Setup development environment (detects WSL2 automatically)
setup-wsl2:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🚀 Setting up WSL2-optimized development environment..."
    
    if [ "{{wsl2_check}}" = "true" ]; then
        echo "✅ WSL2 detected - configuring for WSLg support"
        export DISPLAY=${DISPLAY:-:0}
        export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
    else
        echo "⚠️  Not running in WSL2 - some features may not work as expected"
    fi
    
    echo "🔨 Building base development container..."
    just build-base
    
    echo "🔨 Building IDE containers..."
    just build-ides
    
    echo "📦 Setting up volumes and cache..."
    docker volume create {{project_name}}-cache || true
    docker volume create {{project_name}}-conan || true
    docker volume create {{project_name}}-ccache || true
    
    echo "✅ Setup complete! Use 'just dev-<ide>' to launch your preferred IDE"

# Build base development container
build-base:
    docker build -t {{base_image}} containers/base/

# Build all IDE containers
build-ides:
    docker build -t {{vscode_image}} containers/vscode/
    docker build -t {{qtcreator_image}} containers/qtcreator/
    docker build -t {{clion_image}} containers/clion/

# Launch VSCode in container
dev-vscode:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🚀 Launching VSCode in container..."
    
    # WSL2/WSLg environment setup
    if [ "{{wsl2_check}}" = "true" ]; then
        export DISPLAY=${DISPLAY:-:0}
        export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
        export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/tmp}
        export PULSE_RUNTIME_PATH=${PULSE_RUNTIME_PATH:-/mnt/wslg/runtime-dir/pulse}
    fi
    
    docker run -it --rm \
        --name {{project_name}}-vscode \
        -e DISPLAY=$DISPLAY \
        -e WAYLAND_DISPLAY=$WAYLAND_DISPLAY \
        -e XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR \
        -e PULSE_RUNTIME_PATH=$PULSE_RUNTIME_PATH \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v /mnt/wslg:/mnt/wslg:rw \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        --network host \
        --security-opt seccomp=unconfined \
        {{vscode_image}}

# Launch Qt Creator in container
dev-qtcreator:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🚀 Launching Qt Creator in container..."
    
    # WSL2/WSLg environment setup
    if [ "{{wsl2_check}}" = "true" ]; then
        export DISPLAY=${DISPLAY:-:0}
        export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
        export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/tmp}
        export PULSE_RUNTIME_PATH=${PULSE_RUNTIME_PATH:-/mnt/wslg/runtime-dir/pulse}
    fi
    
    docker run -it --rm \
        --name {{project_name}}-qtcreator \
        -e DISPLAY=$DISPLAY \
        -e WAYLAND_DISPLAY=$WAYLAND_DISPLAY \
        -e XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR \
        -e PULSE_RUNTIME_PATH=$PULSE_RUNTIME_PATH \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v /mnt/wslg:/mnt/wslg:rw \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        --network host \
        --security-opt seccomp=unconfined \
        {{qtcreator_image}}

# Launch CLion in container
dev-clion:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🚀 Launching CLion in container..."
    
    # WSL2/WSLg environment setup
    if [ "{{wsl2_check}}" = "true" ]; then
        export DISPLAY=${DISPLAY:-:0}
        export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
        export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/tmp}
        export PULSE_RUNTIME_PATH=${PULSE_RUNTIME_PATH:-/mnt/wslg/runtime-dir/pulse}
    fi
    
    docker run -it --rm \
        --name {{project_name}}-clion \
        -e DISPLAY=$DISPLAY \
        -e WAYLAND_DISPLAY=$WAYLAND_DISPLAY \
        -e XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR \
        -e PULSE_RUNTIME_PATH=$PULSE_RUNTIME_PATH \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v /mnt/wslg:/mnt/wslg:rw \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        --network host \
        --security-opt seccomp=unconfined \
        {{clion_image}}

# Build application for all platforms
build:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🔨 Building for all platforms..."
    just build-linux
    just build-windows
    just build-arm

# Build for Linux x86_64
build-linux:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🔨 Building for Linux x86_64..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "mkdir -p build/linux-x86_64 && cd build/linux-x86_64 && \
                 conan install ../.. --profile=zig --build=missing && \
                 cmake -DCMAKE_TOOLCHAIN_FILE=conan_toolchain.cmake \
                       -DCMAKE_BUILD_TYPE=Release \
                       -DTARGET_PLATFORM=linux-x86_64 \
                       ../.. && \
                 cmake --build . --parallel"

# Build for Windows x86_64 (cross-compile)
build-windows:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🔨 Building for Windows x86_64..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "mkdir -p build/windows-x86_64 && cd build/windows-x86_64 && \
                 conan install ../.. --profile=zig --build=missing -s os=Windows && \
                 cmake -DCMAKE_TOOLCHAIN_FILE=conan_toolchain.cmake \
                       -DCMAKE_BUILD_TYPE=Release \
                       -DTARGET_PLATFORM=windows-x86_64 \
                       -DCMAKE_SYSTEM_NAME=Windows \
                       ../.. && \
                 cmake --build . --parallel"

# Build for Linux armv8 (cross-compile)
build-arm:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🔨 Building for Linux armv8..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "mkdir -p build/linux-armv8 && cd build/linux-armv8 && \
                 conan install ../.. --profile=zig --build=missing -s arch=armv8 && \
                 cmake -DCMAKE_TOOLCHAIN_FILE=conan_toolchain.cmake \
                       -DCMAKE_BUILD_TYPE=Release \
                       -DTARGET_PLATFORM=linux-armv8 \
                       -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
                       ../.. && \
                 cmake --build . --parallel"

# Run tests
test:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🧪 Running tests..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "cd build/linux-x86_64 && ctest --output-on-failure"

# Run unit tests only
test-unit:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🧪 Running unit tests..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "cd build/linux-x86_64 && ctest -L unit --output-on-failure"

# Run GUI tests with X11 forwarding
test-gui:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🧪 Running GUI tests..."
    
    # WSL2/WSLg environment setup
    if [ "{{wsl2_check}}" = "true" ]; then
        export DISPLAY=${DISPLAY:-:0}
        export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
        export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/tmp}
    fi
    
    docker run --rm \
        -e DISPLAY=$DISPLAY \
        -e WAYLAND_DISPLAY=$WAYLAND_DISPLAY \
        -e XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v /mnt/wslg:/mnt/wslg:rw \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "cd build/linux-x86_64 && ctest -L gui --output-on-failure"

# Package applications for all platforms
package:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "📦 Packaging for all platforms..."
    just package-linux
    just package-windows
    just package-arm

# Package Linux x86_64 application
package-linux:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "📦 Packaging Linux x86_64..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "cd build/linux-x86_64 && \
                 cmake --build . --target package && \
                 mkdir -p ../../dist && \
                 cp *.tar.gz ../../dist/ || true && \
                 cp *.deb ../../dist/ || true"

# Package Windows x86_64 application
package-windows:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "📦 Packaging Windows x86_64..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "cd build/windows-x86_64 && \
                 cmake --build . --target package && \
                 mkdir -p ../../dist && \
                 cp *.zip ../../dist/ || true && \
                 cp *.exe ../../dist/ || true"

# Package Linux armv8 application
package-arm:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "📦 Packaging Linux armv8..."
    docker run --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        bash -c "cd build/linux-armv8 && \
                 cmake --build . --target package && \
                 mkdir -p ../../dist && \
                 cp *.tar.gz ../../dist/ || true"

# Clean build artifacts
clean:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🧹 Cleaning build artifacts..."
    rm -rf build/
    rm -rf dist/
    docker system prune -f

# Clean everything including Docker volumes
clean-all:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🧹 Cleaning everything..."
    just clean
    docker volume rm {{project_name}}-cache {{project_name}}-conan {{project_name}}-ccache || true
    docker rmi {{base_image}} {{vscode_image}} {{qtcreator_image}} {{clion_image}} || true

# Show system information
info:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "📊 System Information:"
    echo "WSL2 detected: {{wsl2_check}}"
    echo "Docker version: $(docker --version)"
    echo "Available images:"
    docker images | grep {{project_name}} || echo "  No project images found"
    echo "Available volumes:"
    docker volume ls | grep {{project_name}} || echo "  No project volumes found"
    echo "Environment variables:"
    echo "  DISPLAY: ${DISPLAY:-not set}"
    echo "  WAYLAND_DISPLAY: ${WAYLAND_DISPLAY:-not set}"
    echo "  XDG_RUNTIME_DIR: ${XDG_RUNTIME_DIR:-not set}"

# Run a shell in the base container for debugging
shell:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "🐚 Opening shell in base container..."
    docker run -it --rm \
        -v $(pwd):/workspace:rw \
        -v {{project_name}}-cache:/cache \
        -v {{project_name}}-conan:/home/dev/.conan2 \
        -v {{project_name}}-ccache:/home/dev/.ccache \
        -w /workspace \
        {{base_image}} \
        /bin/bash
