#!/bin/bash
# Builds zuma-switch.nro with Docker and the official devkitPro image.
# Output: build/zuma-switch.nro
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${DEVKITPRO_IMAGE:-devkitpro/devkita64:latest}"

docker run --rm \
	-u "$(id -u):$(id -g)" \
	-v "$ROOT:$ROOT" -w "$ROOT" \
	"$IMAGE" bash -c '
		set -e
		bash scripts/build-libopenmpt.sh
		/opt/devkitpro/portlibs/switch/bin/aarch64-none-elf-cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
		cmake --build build -j"$(nproc)"
	'

echo
echo "Listo: $ROOT/build/zuma-switch.nro"
