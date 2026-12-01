#!/bin/sh
# 2506 从 XDG 数据目录读配置，移植版配置在 /roms/dolphin-emu。
# 在 dolphin.sh 开头调用本脚本，保证两者指向同一份，否则手柄映射全部失效。
set -e

SRC=/roms/dolphin-emu
DST="$HOME/.local/share/dolphin-emu/Config"

[ -d "$SRC" ] || exit 0

mkdir -p "$(dirname "$DST")"

if [ -L "$DST" ] && [ "$(readlink "$DST")" = "$SRC" ]; then
    exit 0
fi

if [ -e "$DST" ] && [ ! -L "$DST" ]; then
    mv "$DST" "$DST.orig"
fi

ln -sfn "$SRC" "$DST"
