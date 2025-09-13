# Qt Multi-Platform Development Environment

A containerized development environment for building Qt applications with GStreamer, OpenCV, and GDAL support. Optimized for WSL2/WSLg on Windows with cross-platform build capabilities.

## Features

- **Containerized IDEs**: VSCode, Qt Creator, CLion running in containers with WSLg support
- **Cross-Platform Builds**: Linux (x86_64, armv8) and Windows (x86_64) targets
- **Modern Toolchain**: Zig compiler, CMake, Conan package management
- **LGPL Compliant**: Proper shared library packaging and licensing
- **Zero Host Dependencies**: Only requires Docker Desktop and WSL2
- **Reproducible Builds**: Cached dependencies and consistent environment

## Quick Start

### Prerequisites
- Windows with WSL2 and WSLg enabled
- Docker Desktop with WSL2 integration
- Git (in WSL2)

### Setup
```bash
# Clone the repository in WSL2
git clone <repository-url>
cd qt-multiplatform-dev

# One-time setup (builds development containers)
just setup-wsl2

# Launch your preferred IDE
just dev-vscode     # VSCode in container
just dev-qtcreator  # Qt Creator in container  
just dev-clion      # CLion in container
```

### Building
```bash
just build          # Build for all platforms
just build-linux    # Linux x86_64 build
just build-windows  # Windows x86_64 build
just build-arm      # Linux armv8 build
```

### Testing
```bash
just test           # Run all tests
just test-unit      # Unit tests only
just test-gui       # GUI tests
```

### Packaging
```bash
just package        # Create packages for all platforms
just deploy         # Deploy packages
```

## Project Structure

```
├── containers/          # Container definitions
│   ├── base/           # Base development container
│   ├── vscode/         # VSCode container
│   ├── qtcreator/      # Qt Creator container
│   └── clion/          # CLion container
├── src/                # Application source code
├── cmake/              # CMake modules and toolchains
├── conan/              # Conan configuration
├── ci/                 # CI/CD configurations
├── docs/               # Documentation
├── scripts/            # Build and utility scripts
├── justfile            # Build automation
├── CMakeLists.txt      # Main CMake configuration
└── conanfile.py        # Dependency management
```

## Architecture

This project uses a multi-container approach:
- **Base Container**: Alpine Linux with Zig, CMake, Conan, and all dependencies
- **IDE Containers**: Extend base with specific IDE installations
- **WSLg Integration**: Native GUI support on Windows via WSL2

## Contributing

1. Clone the repository in WSL2
2. Run `just setup-wsl2` to build development environment
3. Launch your preferred IDE with `just dev-<ide>`
4. Make changes and test with `just build && just test`
5. Submit pull request

## License

This project is licensed under MIT. Dependencies maintain their respective licenses (Qt, GStreamer, OpenCV, GDAL).
