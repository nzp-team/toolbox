#!/bin/bash
# @name build-vril
# @button Build Vril
# @desc Builds Vril executables for specified platforms.
# @usage nzp build-vril --target linux-x86_64 [--clean] [-- make_args...]
set -e

show_help() {
    echo "Usage: nzp build-vril --target <target> [--clean] [-- make_args...]"
    echo "Supported targets:"
    echo "  web"
    echo "  linux-x86_64"
    echo "  linux-x86"
    echo "  linux-arm64"
    echo "  linux-armhf"
    echo "  xbox"
    echo "  xbox360"
    echo "  ps2"
    echo "  ps3"
    echo "  ps4"
    echo "  psp"
    echo "  3ds"
    echo "  switch"
    echo "  vita"
    echo "  nspire"
    echo "  windows-x86"
    echo "  windows-x86_64"
}

TARGET=""
CLEAN=0
MAKE_ARGS=()
TARGET_ARGS=()
BUILD_GOALS=()

while [ "$#" -gt 0 ]; do
    case "$1" in
        --target)
            if [ "$#" -lt 2 ] || [ -n "$TARGET" ]; then
                show_help >&2
                exit 2
            fi
            TARGET="$2"
            shift 2
            ;;
        --clean)
            CLEAN=1
            shift
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        --)
            shift
            MAKE_ARGS=("$@")
            break
            ;;
        *)
            show_help >&2
            exit 2
            ;;
    esac
done

case "$TARGET" in
    web)
        MAKEFILE="Makefile.web"
        ;;
    linux-x86_64)
        MAKEFILE="Makefile.sdl"
        ;;
    linux-x86)
        MAKEFILE="Makefile.sdl"
        TARGET_ARGS=(BUILD=build/sdl/x86 CROSS_COMPILE=i686-linux-gnu-)
        export PKG_CONFIG_LIBDIR=/usr/lib/i386-linux-gnu/pkgconfig:/usr/share/pkgconfig
        ;;
    linux-arm64)
        MAKEFILE="Makefile.sdl"
        TARGET_ARGS=(BUILD=build/sdl/arm64)
        if [ "$(uname -m)" != "aarch64" ]; then
            TARGET_ARGS+=(CROSS_COMPILE=aarch64-linux-gnu-)
            export PKG_CONFIG_LIBDIR=/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig
        fi
        ;;
    linux-armhf)
        MAKEFILE="Makefile.sdl"
        TARGET_ARGS=(BUILD=build/sdl/armhf CROSS_COMPILE=arm-linux-gnueabihf-)
        export PKG_CONFIG_LIBDIR=/usr/lib/arm-linux-gnueabihf/pkgconfig:/usr/share/pkgconfig
        ;;
    xbox)
        MAKEFILE="Makefile.xbox"
        ;;
    xbox360)
        if [ "$(uname -m)" != "x86_64" ]; then
            echo "Xbox 360 builds require an amd64 Toolbox container." >&2
            exit 1
        fi
        MAKEFILE="Makefile.xbox360"
        ;;
    ps2)
        MAKEFILE="Makefile.ps2"
        TARGET_ARGS=(MAKEFLAGS=)
        ;;
    ps3)
        if [ "$(uname -m)" != "x86_64" ]; then
            echo "PS3 builds require an amd64 Toolbox container." >&2
            exit 1
        fi
        MAKEFILE="Makefile.ps3"
        BUILD_GOALS=(pkg)
        ;;
    ps4)
        MAKEFILE="Makefile.ps4"
        TARGET_ARGS=(CC=clang LD=ld.lld)
        BUILD_GOALS=(pkg)
        ;;
    psp)
        MAKEFILE="Makefile.psp"
        ;;
    3ds)
        MAKEFILE="Makefile.ctr"
        ;;
    switch)
        MAKEFILE="Makefile.nx"
        ;;
    vita)
        MAKEFILE="Makefile.psp2"
        ;;
    nspire)
        MAKEFILE="Makefile.nspire"
        ;;
    windows-x86)
        MAKEFILE="Makefile.sdl"
        TARGET_ARGS=(BUILD=build/sdl/windows-x86 TARGET=build/sdl/windows-x86/nzportable.exe CROSS_COMPILE=i686-w64-mingw32-)
        export PKG_CONFIG_LIBDIR=/opt/mingw-deps/i686-w64-mingw32/lib/pkgconfig
        ;;
    windows-x86_64)
        MAKEFILE="Makefile.sdl"
        TARGET_ARGS=(BUILD=build/sdl/windows-x86_64 TARGET=build/sdl/windows-x86_64/nzportable.exe CROSS_COMPILE=x86_64-w64-mingw32-)
        export PKG_CONFIG_LIBDIR=/opt/mingw-deps/x86_64-w64-mingw32/lib/pkgconfig
        ;;
    *)
        show_help >&2
        exit 2
        ;;
esac

cd /workspace/repos/vril-engine

if [ "$CLEAN" -eq 1 ]; then
    make -f "$MAKEFILE" "${TARGET_ARGS[@]}" clean
fi

make -f "$MAKEFILE" -j"$(nproc)" "${TARGET_ARGS[@]}" "${BUILD_GOALS[@]}" "${MAKE_ARGS[@]}"
