#!/bin/bash
# Builds libopenmpt (static) for the Nintendo Switch into deps/libopenmpt.
# Run it inside the devkitpro/devkita64 image; scripts/build.sh does that.
set -euo pipefail

VERSION="0.8.10"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPS="$ROOT/deps"
SRC="$DEPS/libopenmpt-$VERSION+release.autotools"
PREFIX="$DEPS/libopenmpt"
TARBALL="libopenmpt-$VERSION+release.autotools.tar.gz"

if [ -f "$PREFIX/lib/libopenmpt.a" ]; then
	echo "libopenmpt $VERSION already built in $PREFIX"
	exit 0
fi

mkdir -p "$DEPS"
cd "$DEPS"
if [ ! -f "$TARBALL" ]; then
	curl -fsSLO "https://lib.openmpt.org/files/libopenmpt/src/$TARBALL"
fi
rm -rf "$SRC"
tar xzf "$TARBALL"

source /opt/devkitpro/switchvars.sh
cd "$SRC"
./configure --host=aarch64-none-elf --prefix="$PREFIX" \
	--enable-static --disable-shared \
	--disable-openmpt123 --disable-examples --disable-tests --disable-doxygen-doc \
	--without-portaudio --without-portaudiocpp --without-pulseaudio \
	--without-sndfile --without-flac --without-zlib \
	--with-vorbis --with-vorbisfile --with-ogg --with-mpg123
make -j"$(nproc)"

# Install by hand: `make install` tries to chmod, which fails on some
# Docker bind mounts.
mkdir -p "$PREFIX/lib" "$PREFIX/include/libopenmpt"
cp .libs/libopenmpt.a "$PREFIX/lib/"
cp libopenmpt/libopenmpt*.h libopenmpt/libopenmpt*.hpp "$PREFIX/include/libopenmpt/"
echo "libopenmpt $VERSION installed in $PREFIX"
