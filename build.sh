#!/bin/sh
# Builds Neural.dll for Windows x64 from Linux/macOS/WSL with MinGW-w64 (apt install g++-mingw-w64-x86-64-posix).
# On Windows with Visual Studio, use CMake instead:  cmake -S src -B build -A x64 && cmake --build build --config Release
set -e
cd "$(dirname "$0")"
x86_64-w64-mingw32-g++ -std=c++20 -O2 -Wno-builtin-macro-redefined -shared -static -static-libgcc -static-libstdc++ \
    -Isrc -o Neural.dll src/neural_addon.cpp -ld3d11 -ldxgi -luuid -lcomdlg32
echo "Neural.dll built"
