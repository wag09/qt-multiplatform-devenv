from conan import ConanFile
from conan.tools.cmake import CMakeToolchain, CMakeDeps, cmake_layout
from conan.tools.files import copy
import os


class QtMultiPlatformConan(ConanFile):
    name = "qt-multiplatform-app"
    version = "1.0.0"
    
    # Package metadata
    description = "Qt Multi-Platform Application with GStreamer, OpenCV, and GDAL"
    author = "Development Team"
    license = "MIT"
    url = "https://github.com/your-org/qt-multiplatform-dev"
    
    # Binary configuration
    settings = "os", "compiler", "build_type", "arch"
    options = {
        "shared": [True, False],
        "fPIC": [True, False],
        "with_opengl": [True, False],
        "with_gstreamer": [True, False],
        "with_opencv": [True, False],
        "with_gdal": [True, False],
    }
    default_options = {
        "shared": True,  # LGPL compliance - use shared libraries
        "fPIC": True,
        "with_opengl": True,
        "with_gstreamer": True,
        "with_opencv": True,
        "with_gdal": True,
        # Qt options for LGPL compliance
        "qt/*:shared": True,
        "qt/*:with_opengl": "desktop",
        "qt/*:with_openssl": True,
        # OpenCV options
        "opencv/*:shared": True,
        "opencv/*:with_gtk": True,
        "opencv/*:with_opengl": True,
        # GDAL options
        "gdal/*:shared": True,
        "gdal/*:with_curl": True,
        "gdal/*:with_sqlite3": True,
    }
    
    # Sources are located in the same place as this recipe, copy them to the recipe
    exports_sources = "CMakeLists.txt", "src/*", "resources/*", "cmake/*", "tests/*"
    
    def requirements(self):
        """Define package dependencies"""
        # Qt 5.15 - Core GUI framework
        self.requires("qt/5.15.11")
        
        # OpenCV - Computer vision library
        if self.options.with_opencv:
            self.requires("opencv/4.8.1")
        
        # GDAL - Geospatial data abstraction library
        if self.options.with_gdal:
            self.requires("gdal/3.7.2")
        
        # GStreamer - Multimedia framework
        # Note: GStreamer is typically installed via system packages
        # as Conan support is limited. We'll handle this in CMake.
        
        # Additional utility libraries
        self.requires("fmt/10.1.1")  # Modern C++ formatting
        self.requires("spdlog/1.12.0")  # Logging library
        
        # Testing framework
        self.requires("gtest/1.14.0")
    
    def build_requirements(self):
        """Define build-time dependencies"""
        self.tool_requires("cmake/3.27.7")
        self.tool_requires("ninja/1.11.1")
        
    def configure(self):
        """Configure package options based on settings"""
        # Platform-specific OpenGL configuration
        if self.settings.os == "Linux":
            if self.settings.arch == "armv8":
                # Use OpenGL ES on ARM
                self.options["qt"].with_opengl = "es2"
            else:
                # Use Desktop OpenGL on x86_64
                self.options["qt"].with_opengl = "desktop"
        elif self.settings.os == "Windows":
            # Use Desktop OpenGL/DirectX on Windows
            self.options["qt"].with_opengl = "desktop"
            self.options["qt"].with_directx = True
    
    def layout(self):
        """Define the layout of the package"""
        cmake_layout(self)
    
    def generate(self):
        """Generate build system files"""
        # Generate CMake toolchain and dependencies
        tc = CMakeToolchain(self)
        
        # Set Zig as the compiler
        tc.variables["CMAKE_C_COMPILER"] = "zig cc"
        tc.variables["CMAKE_CXX_COMPILER"] = "zig c++"
        
        # Cross-compilation settings
        if self.settings.os == "Windows":
            tc.variables["CMAKE_SYSTEM_NAME"] = "Windows"
            tc.variables["CMAKE_C_COMPILER_TARGET"] = "x86_64-windows-gnu"
            tc.variables["CMAKE_CXX_COMPILER_TARGET"] = "x86_64-windows-gnu"
        elif self.settings.arch == "armv8":
            tc.variables["CMAKE_SYSTEM_PROCESSOR"] = "aarch64"
            tc.variables["CMAKE_C_COMPILER_TARGET"] = "aarch64-linux-musl"
            tc.variables["CMAKE_CXX_COMPILER_TARGET"] = "aarch64-linux-musl"
        
        # Enable ccache/sccache
        if os.environ.get("CCACHE_DIR"):
            tc.variables["CMAKE_C_COMPILER_LAUNCHER"] = "ccache"
            tc.variables["CMAKE_CXX_COMPILER_LAUNCHER"] = "ccache"
        elif os.environ.get("SCCACHE_DIR"):
            tc.variables["CMAKE_C_COMPILER_LAUNCHER"] = "sccache"
            tc.variables["CMAKE_CXX_COMPILER_LAUNCHER"] = "sccache"
        
        # Platform-specific settings
        tc.variables["TARGET_PLATFORM"] = f"{self.settings.os}-{self.settings.arch}".lower()
        
        # LGPL compliance settings
        tc.variables["BUILD_SHARED_LIBS"] = True
        tc.variables["LGPL_COMPLIANCE"] = True
        
        # Generate toolchain
        tc.generate()
        
        # Generate CMake dependencies
        deps = CMakeDeps(self)
        deps.generate()
    
    def build(self):
        """Build the package"""
        cmake = CMake(self)
        cmake.configure()
        cmake.build()
        
        # Run tests if not cross-compiling
        if not self.conf.get("tools.cmake.cmaketoolchain:generator", default="").startswith("cross"):
            cmake.test()
    
    def package(self):
        """Package the built artifacts"""
        cmake = CMake(self)
        cmake.install()
        
        # Copy license files for LGPL compliance
        copy(self, "LICENSE*", src=self.source_folder, dst=os.path.join(self.package_folder, "licenses"))
        copy(self, "COPYING*", src=self.source_folder, dst=os.path.join(self.package_folder, "licenses"))
        
        # Copy shared libraries for LGPL compliance
        if self.settings.os == "Linux":
            copy(self, "*.so*", src=self.build_folder, dst=os.path.join(self.package_folder, "lib"), keep_path=False)
        elif self.settings.os == "Windows":
            copy(self, "*.dll", src=self.build_folder, dst=os.path.join(self.package_folder, "bin"), keep_path=False)
    
    def package_info(self):
        """Define package information for consumers"""
        self.cpp_info.libs = ["qt-multiplatform-app"]
        self.cpp_info.includedirs = ["include"]
        self.cpp_info.libdirs = ["lib"]
        self.cpp_info.bindirs = ["bin"]
        
        # Platform-specific library paths
        if self.settings.os == "Linux":
            self.cpp_info.system_libs = ["pthread", "dl", "m"]
        elif self.settings.os == "Windows":
            self.cpp_info.system_libs = ["ws2_32", "ole32", "oleaut32", "uuid", "advapi32"]


# Conan profiles for different platforms
def get_profile_content(platform):
    """Generate Conan profile content for different platforms"""
    profiles = {
        "linux-x86_64": """
[settings]
os=Linux
arch=x86_64
compiler=gcc
compiler.version=11
compiler.libcxx=libstdc++11
build_type=Release

[conf]
tools.cmake.cmaketoolchain:generator=Ninja
tools.system.package_manager:mode=install
tools.system.package_manager:sudo=True

[buildenv]
CC=zig cc
CXX=zig c++
""",
        "linux-armv8": """
[settings]
os=Linux
arch=armv8
compiler=gcc
compiler.version=11
compiler.libcxx=libstdc++11
build_type=Release

[conf]
tools.cmake.cmaketoolchain:generator=Ninja
tools.system.package_manager:mode=install
tools.system.package_manager:sudo=True

[buildenv]
CC=zig cc -target aarch64-linux-musl
CXX=zig c++ -target aarch64-linux-musl
""",
        "windows-x86_64": """
[settings]
os=Windows
arch=x86_64
compiler=gcc
compiler.version=11
compiler.libcxx=libstdc++11
build_type=Release

[conf]
tools.cmake.cmaketoolchain:generator=Ninja

[buildenv]
CC=zig cc -target x86_64-windows-gnu
CXX=zig c++ -target x86_64-windows-gnu
"""
    }
    return profiles.get(platform, profiles["linux-x86_64"])


if __name__ == "__main__":
    # Generate platform-specific profiles
    import os
    os.makedirs("conan/profiles", exist_ok=True)
    
    for platform in ["linux-x86_64", "linux-armv8", "windows-x86_64"]:
        with open(f"conan/profiles/{platform}", "w") as f:
            f.write(get_profile_content(platform))
    
    print("Generated Conan profiles for all target platforms")
