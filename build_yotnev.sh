#!/usr/bin/env bash
set -euo pipefail

echo "=== Building yotnev6078 ==="
cd "$(dirname "$0")"
if [ -d "LinuxGUI" ] && [ -f "LinuxGUI/build.sh" ]; then
    (cd LinuxGUI && bash build.sh)
fi
if command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1 && [ -f "Ventoy2Disk/Makefile.mingw" ]; then
    (cd Ventoy2Disk && make -f Makefile.mingw)
fi
echo "yotnev6078 build step complete (output: yotnev)."
