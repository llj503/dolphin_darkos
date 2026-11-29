#!/bin/bash
set -euo pipefail
R=/root/trixie-amd64
LOG=/mnt/e/darkos4rk3562/.workbuddy/dolphin_diag.log
exec >>"$LOG" 2>&1
echo "===== $(date) 诊断构建 ====="
for d in proc dev sys; do mountpoint -q "$R/$d" || mount -n --bind "/$d" "$R/$d"; done
chroot "$R" /bin/bash -c '
set -e
cd /build-src/dolphin/build
ninja -j16 dolphin-nogui > /tmp/nb-diag.log 2>&1 || { grep -m10 "error:" /tmp/nb-diag.log; exit 1; }
echo "== ninja ok"
aarch64-linux-gnu-strip Binaries/dolphin-emu-nogui
'
cp "$R/build-src/dolphin/build/Binaries/dolphin-emu-nogui" /mnt/e/darkos4rk3562/.workbuddy/out/dolphin-diag
echo "===== DONE ====="
