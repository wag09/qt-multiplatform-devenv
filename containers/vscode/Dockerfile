# VSCode Development Container
# Extends base container with VSCode and C++/Qt development extensions

FROM qt-multiplatform-dev-base

# Switch to root for installations
USER root

# VSCode version
ENV VSCODE_VERSION=1.84.2

# Install additional dependencies for VSCode
RUN apk add --no-cache \
    # Additional GUI libraries
    gtk+3.0-dev \
    libsecret-dev \
    # Font rendering
    fontconfig \
    ttf-dejavu \
    # Additional utilities
    ripgrep \
    fd

# Download and install VSCode
RUN cd /tmp && \
    wget https://github.com/microsoft/vscode/releases/download/${VSCODE_VERSION}/code-stable-x64-1699528352.tar.gz && \
    tar -xzf code-stable-x64-1699528352.tar.gz && \
    mv VSCode-linux-x64 /opt/vscode && \
    ln -s /opt/vscode/bin/code /usr/local/bin/code && \
    rm code-stable-x64-1699528352.tar.gz

# Create VSCode extensions directory
RUN mkdir -p /home/dev/.vscode-server/extensions && \
    chown -R dev:dev /home/dev/.vscode-server

# Switch back to dev user
USER dev

# Install VSCode extensions for C++/Qt development
RUN code --install-extension ms-vscode.cpptools-extension-pack \
         --install-extension ms-vscode.cmake-tools \
         --install-extension twxs.cmake \
         --install-extension ms-vscode.makefile-tools \
         --install-extension vadimcn.vscode-lldb \
         --install-extension ms-vscode.hexeditor \
         --install-extension slevesque.vscode-multiclip \
         --install-extension formulahendry.code-runner \
         --install-extension ms-vscode.vscode-json \
         --install-extension redhat.vscode-yaml \
         --install-extension ms-vscode.vscode-typescript-next \
         --user-data-dir /home/dev/.vscode-server || true

# Create VSCode settings for the project
RUN mkdir -p /home/dev/.vscode && \
    echo '{ \
        "cmake.configureOnOpen": true, \
        "cmake.buildDirectory": "${workspaceFolder}/build/${buildKit}-${buildType}", \
        "cmake.generator": "Ninja", \
        "cmake.preferredGenerators": ["Ninja"], \
        "C_Cpp.default.configurationProvider": "ms-vscode.cmake-tools", \
        "C_Cpp.default.compilerPath": "/usr/local/bin/zig", \
        "C_Cpp.default.cStandard": "c17", \
        "C_Cpp.default.cppStandard": "c++17", \
        "C_Cpp.default.intelliSenseMode": "gcc-x64", \
        "files.associations": { \
            "*.qml": "qml", \
            "*.pro": "makefile", \
            "*.pri": "makefile", \
            "CMakeLists.txt": "cmake", \
            "*.cmake": "cmake" \
        }, \
        "editor.formatOnSave": true, \
        "editor.tabSize": 4, \
        "editor.insertSpaces": true, \
        "terminal.integrated.defaultProfile.linux": "bash", \
        "terminal.integrated.profiles.linux": { \
            "bash": { \
                "path": "/bin/bash", \
                "args": ["-l"] \
            } \
        } \
    }' > /home/dev/.vscode/settings.json

# Create launch configuration for debugging
RUN echo '{ \
        "version": "0.2.0", \
        "configurations": [ \
            { \
                "name": "Debug Qt Application", \
                "type": "lldb", \
                "request": "launch", \
                "program": "${workspaceFolder}/build/linux-x86_64/src/qt-multiplatform-app", \
                "args": [], \
                "cwd": "${workspaceFolder}", \
                "environment": [ \
                    { "name": "DISPLAY", "value": "${env:DISPLAY}" }, \
                    { "name": "QT_QPA_PLATFORM", "value": "xcb" } \
                ], \
                "preLaunchTask": "cmake: build" \
            } \
        ] \
    }' > /home/dev/.vscode/launch.json

# Create tasks configuration
RUN echo '{ \
        "version": "2.0.0", \
        "tasks": [ \
            { \
                "label": "cmake: configure", \
                "type": "shell", \
                "command": "cmake", \
                "args": [ \
                    "-DCMAKE_BUILD_TYPE=Debug", \
                    "-DCMAKE_TOOLCHAIN_FILE=conan_toolchain.cmake", \
                    "-B", "build/linux-x86_64", \
                    "-S", "." \
                ], \
                "group": "build", \
                "presentation": { \
                    "echo": true, \
                    "reveal": "always", \
                    "focus": false, \
                    "panel": "shared" \
                }, \
                "problemMatcher": [] \
            }, \
            { \
                "label": "cmake: build", \
                "type": "shell", \
                "command": "cmake", \
                "args": [ \
                    "--build", "build/linux-x86_64", \
                    "--parallel" \
                ], \
                "group": { \
                    "kind": "build", \
                    "isDefault": true \
                }, \
                "presentation": { \
                    "echo": true, \
                    "reveal": "always", \
                    "focus": false, \
                    "panel": "shared" \
                }, \
                "problemMatcher": ["$gcc"], \
                "dependsOn": "cmake: configure" \
            }, \
            { \
                "label": "conan: install", \
                "type": "shell", \
                "command": "conan", \
                "args": [ \
                    "install", ".", \
                    "--profile=zig", \
                    "--build=missing", \
                    "--output-folder=build/linux-x86_64" \
                ], \
                "group": "build", \
                "presentation": { \
                    "echo": true, \
                    "reveal": "always", \
                    "focus": false, \
                    "panel": "shared" \
                }, \
                "problemMatcher": [] \
            } \
        ] \
    }' > /home/dev/.vscode/tasks.json

# Set up workspace settings
WORKDIR /workspace

# Default command launches VSCode
CMD ["code", "--no-sandbox", "--disable-gpu-sandbox", "/workspace"]
