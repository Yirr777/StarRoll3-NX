#!/bin/bash
# Builds the Nintendo Switch .nro of Star Roll 3 (Mario Party 3: Recompiled for Switch).
#
# Needs MSYS2 with devkitPro (switch-dev, switch-sdl2, switch-freetype), the UCRT64 toolchain (gcc, cmake, ninja,
# clang, lld) and the NVK driver from mp4-switch (extern/nvk-switch). Run it from a path without characters outside
# ASCII (dxc.exe, ld and CMake's git calls break on them):
#   C:\msys64\usr\bin\bash.exe -l <checkout>/switch/build.sh
#
# 1. Applies N64Recomp-browser's patches to lib/ (once) and the Switch patches (switch/patches/).
# 2. Builds the host tools: N64Recomp, RSPRecomp and file_to_c.
# 3. Generates the game code from roms/marioparty3.us.z64: RecompiledFuncs/ and RecompiledPatches/. ROM-derived code is
#    ignored by git and must never be committed or distributed.
# 4. Configures and builds build-switch/starroll3.nro with devkitPro.
set -eo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$ROOT"

UCRT=/c/msys64/ucrt64/bin
host() { env MSYSTEM=UCRT64 PATH="$UCRT:/usr/bin:$PATH" "$@"; }

# 1. Patches, each applied once: build/patch-stamps/ keeps the hash of each one applied (the Switch patches change files
# the web's do, so git apply --reverse --check can't tell). A changed patch needs a fresh checkout of its submodule.
mkdir -p build/patch-stamps
apply_patch() { # <patch> <dir>
    local stamp="build/patch-stamps/$(echo "$2" | tr '/' '_')-$(basename "$1")"
    local hash; hash="$(sha1sum "$1" | cut -d' ' -f1)"
    if [ -f "$stamp" ]; then
        [ "$(cat "$stamp")" = "$hash" ] && return
        echo "$1 changed since it was applied to $2: check that submodule out again and remove $stamp"; exit 1
    fi
    git -C "$2" apply --whitespace=nowarn "$1"
    echo "$hash" > "$stamp"
    echo "patched $2 with $(basename "$1")"
}
WEB=lib/N64Recomp-browser/patches
apply_patch "$ROOT/$WEB/rt64.patch" lib/rt64
apply_patch "$ROOT/$WEB/plume.patch" lib/rt64/src/contrib/plume
apply_patch "$ROOT/$WEB/hlslpp.patch" lib/rt64/src/contrib/hlslpp
apply_patch "$ROOT/$WEB/N64ModernRuntime.patch" lib/N64ModernRuntime
apply_patch "$ROOT/$WEB/N64Recomp.patch" lib/N64ModernRuntime/N64Recomp
apply_patch "$ROOT/$WEB/RecompFrontend.patch" lib/RecompFrontend
for p in "$HERE"/patches/*.patch; do
    [ -f "$p" ] || continue
    name="$(basename "$p" .patch)"; name="${name#switch-}"
    case "$name" in
        rt64) dir=lib/rt64 ;;
        plume) dir=lib/rt64/src/contrib/plume ;;
        N64ModernRuntime) dir=lib/N64ModernRuntime ;;
        N64Recomp) dir=lib/N64ModernRuntime/N64Recomp ;;
        RmlUi) dir=lib/RecompFrontend/recompui/lib/RmlUi ;;
        RecompFrontend) dir=lib/RecompFrontend ;;
        mario-party-engine) dir=lib/mario-party-engine ;;
        *) echo "unknown patch $p"; exit 1 ;;
    esac
    apply_patch "$p" "$dir"
done

# 2. Host tools.
mkdir -p build
if [ ! -f build/n64recomp/build.ninja ]; then
    host cmake -S lib/N64ModernRuntime/N64Recomp -B build/n64recomp -G Ninja -DCMAKE_BUILD_TYPE=Release > build/n64recomp.log
fi
host ninja -C build/n64recomp N64RecompCLI RSPRecomp >> build/n64recomp.log
FILE_TO_C="$ROOT/build/host/file_to_c.exe"
if [ ! -f "$FILE_TO_C" ]; then
    mkdir -p build/host
    host "$UCRT/g++" -O2 -std=c++17 -static -o "$FILE_TO_C" lib/rt64/src/tools/file_to_c/file_to_c.cpp
fi

# 3. Game code from the ROM.
if [ ! -f roms/marioparty3.us.z64 ]; then
    echo "Put your Mario Party 3 (USA) ROM at roms/marioparty3.us.z64 (SHA-1 6beb80ff822b96bcf85dcdb512e8b2b7969d8259)."
    exit 1
fi
if [ ! -f RecompiledFuncs/funcs.h ] || [ us.toml -nt RecompiledFuncs/funcs.h ] || [ syms/marioparty3.us.syms.toml -nt RecompiledFuncs/funcs.h ]; then
    rm -rf RecompiledFuncs && mkdir RecompiledFuncs
    host build/n64recomp/N64Recomp.exe us.toml > build/recomp.log 2>&1 || { tail -20 build/recomp.log; exit 1; }
    host build/n64recomp/RSPRecomp.exe n_aspMain.us.toml >> build/recomp.log 2>&1 || { tail -20 build/recomp.log; exit 1; }
fi
# msys2's ld.lld drives MinGW's linker unless told the emulation.
host make -C patches CC=clang LD="ld.lld -m elf32btsmip" -s
if [ ! -f RecompiledPatches/patches.c ] || [ patches/patches.elf -nt RecompiledPatches/patches.c ] || [ patches.toml -nt RecompiledPatches/patches.c ]; then
    mkdir -p RecompiledPatches
    host build/n64recomp/N64Recomp.exe patches.toml > build/patches-recomp.log 2>&1 || { tail -20 build/patches-recomp.log; exit 1; }
    "$FILE_TO_C" patches/patches.bin marioparty_patches_bin RecompiledPatches/patches_bin.c RecompiledPatches/patches_bin.h
fi

# 4. The Switch build.
export DEVKITPRO=/opt/devkitpro
export PATH="/opt/devkitpro/tools/bin:/opt/devkitpro/devkitA64/bin:/usr/bin:$PATH"
# MSYS turns a lone "/Fo" (dxc's output flag, as lib/rt64's shader rules pass it) into a path under C:/msys64, and dxc
# then fails to find its input: leave it alone.
export MSYS2_ARG_CONV_EXCL="/Fo"
BUILD="$ROOT/build-switch"
mkdir -p "$BUILD"
# NVK's libvulkan.a defines every vk* entry point, as volk (plume's loader) does with its function pointers: plume reaches
# the driver through vk_icdGetInstanceProcAddr only, so NVK's own vk* are renamed to nvk_vk* in a private copy.
NVK_LIB="$ROOT/../../mp4-switch/extern/nvk-switch/lib/libvulkan.a"
if [ ! -f "$BUILD/libvulkan_nvk.a" ] || [ "$NVK_LIB" -nt "$BUILD/libvulkan_nvk.a" ]; then
    aarch64-none-elf-nm -g --defined-only "$NVK_LIB" 2>/dev/null \
        | awk '$3 ~ /^vk[A-Z]/ {print $3" nvk_"$3}' | sort -u > "$BUILD/nvk_rename.txt"
    aarch64-none-elf-objcopy --redefine-syms="$BUILD/nvk_rename.txt" "$NVK_LIB" "$BUILD/libvulkan_nvk.a"
fi
if [ ! -f "$BUILD/build.ninja" ]; then
    cmake -S "$ROOT" -B "$BUILD" -G Ninja \
        -DCMAKE_TOOLCHAIN_FILE="$ROOT/../../mp4-switch/platforms/switch/toolchain-switch.cmake" \
        -DCMAKE_BUILD_TYPE=Release \
        -DMP_FILE_TO_C="$FILE_TO_C" \
        -DMP_NVK_LIB="$BUILD/libvulkan_nvk.a"
fi
cmake --build "$BUILD" ${TARGET:+--target $TARGET} -- -k 0
ls -la "$BUILD"/*.nro
