#!/bin/sh
# build-mbedtls.sh -- build the static mbedTLS that debeos-cloudwatch links, on a
# DeBeOS/Haiku arm64 box with gcc. Output: $PREFIX/{include,lib}.
#
# The tarball is checked against a pinned sha256, so the library is the same
# source every time. A different mbedTLS gives a different binary.
set -eu

VERSION=3.6.2
SHA256=8b54fb9bcf4d5a7078028e0520acddefb7900b3e66fec7f7175bb5b7d85ccdca
PREFIX=${PREFIX:-/boot/home/mbedtls-prefix}
WORK=${WORK:-${TMPDIR:-/tmp}/mbedtls-build.$$}
JOBS=${JOBS:-4}

mkdir -p "$WORK" "$PREFIX/lib" "$PREFIX/include"
cd "$WORK"
curl -fsSLo mbedtls.tar.bz2 \
	"https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-$VERSION/mbedtls-$VERSION.tar.bz2"
GOT=$(sha256sum mbedtls.tar.bz2 | sed 's/ .*//')
[ "$GOT" = "$SHA256" ] || { echo "build-mbedtls.sh: tarball sha256 $GOT, expected $SHA256" >&2; exit 1; }
tar xf mbedtls.tar.bz2
cd "mbedtls-$VERSION"
make -j"$JOBS" lib CC=gcc AR=ar CFLAGS="-O2 -fPIC -D_GNU_SOURCE" SHARED=
cp library/libmbedtls.a library/libmbedx509.a library/libmbedcrypto.a "$PREFIX/lib/"
cp -r include/mbedtls include/psa "$PREFIX/include/"
cd /
rm -rf "$WORK"
echo "mbedTLS $VERSION ready: $PREFIX"
