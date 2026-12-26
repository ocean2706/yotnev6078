#!/usr/bin/env bash
set -euo pipefail

echo "=== Building yotnev6078 ==="
cd "$(dirname "$0")"
if [ -d "LinuxGUI" ] && [ -f "LinuxGUI/build.sh" ]; then
    (cd LinuxGUI && bash build.sh)
fi
echo "yotnev6078 build step complete (output: yotnev)."
