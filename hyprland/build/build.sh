#!/bin/bash
# Builds Hyprland main and a few of its apps into ~/.local/opt/hyprland-main, next to the pacman version.
#   build.sh                  everything
#   build.sh hyprscreenshot   only that one
# Update: put newer commits below. The toolkit has to be the one Hyprland's flake.lock pins, with the packaged
# 0.8.0 Hyprland crashes on exit. Apps have to fit that toolkit too, hyprscreenshot after b878362 needs a newer one.
set -euo pipefail
declare -A REV=(
    [hyprtoolkit]=ee5b06bd
    [hyprtoolkit-lua]=71f36adb
    [Hyprland]=350939a4
    [hyprscreenshot]=b878362
    [hyprpwcenter]=e9f83fd
    [hypriv]=0d0a524
)
ALL="hyprtoolkit hyprtoolkit-lua Hyprland hyprscreenshot hyprpwcenter hypriv"
cd "$(dirname "$(readlink -f "$0")")"
PREFIX=$HOME/.local/opt/hyprland-main
export PKG_CONFIG_PATH=$PREFIX/lib/pkgconfig CMAKE_PREFIX_PATH=$PREFIX LDFLAGS="-Wl,-rpath,$PREFIX/lib"

for name in ${*:-$ALL}; do
    [ -d "$name" ] || git clone -q "https://github.com/hyprwm/$name"
    git -C "$name" fetch -q origin
    git -C "$name" checkout -qf --recurse-submodules "${REV[$name]}"
    git -C "$name" submodule update -q --init --recursive
    # Own fixes: opaque windows hide the wallpaper, no extra copy when no effect needs it.
    if [ "$name" = Hyprland ]; then
        for p in patches/*.patch; do git -C Hyprland apply "../$p"; done
    fi
    cmake --fresh -S "$name" -B "build-$name" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH="$PREFIX/lib" -DCMAKE_CXX_FLAGS=-march=native -DBUILD_TESTING=OFF
    cmake --build "build-$name" -j "${JOBS:-6}"
    cmake --install "build-$name" > /dev/null
done
