#!/bin/bash
# QEMU 冒烟测试：启动 ISO，等一会，截图，抓串口，看 orca-aid 有没有起来。
# 用法：./qemu-smoke.sh <iso> [等待秒数]
# 没有 KVM 时自动用 TCG，很慢，等待时间要加长。
set -u

ISO=${1:?用法：qemu-smoke.sh <iso> [等待秒数]}
WAIT=${2:-180}
OUT=${OUT:-/tmp/orca-aid-qemu}
QEMU=${QEMU:-qemu-system-x86_64}
QEMU_EXTRA=${QEMU_EXTRA:-}
mkdir -p "$OUT"

ACCEL=""
if [ -w /dev/kvm ]; then
  ACCEL="-accel kvm"
fi

# 声卡用 intel-hda，音频后端设为 none，避免容器里没有声卡驱动时报错。
"$QEMU" $ACCEL $QEMU_EXTRA -m 1024 -cdrom "$ISO" -boot d \
  -display none -serial "file:$OUT/serial.log" \
  -monitor "unix:$OUT/monitor.sock,server,nowait" \
  -audiodev none,id=snd0 -device intel-hda -device hda-duplex,audiodev=snd0 \
  -nic user,model=e1000 > "$OUT/qemu.out" 2>&1 &
PID=$!

sleep "$WAIT"

python3 - "$OUT/monitor.sock" "$OUT/screen.ppm" <<'PY'
import socket
import sys
import time

try:
    s = socket.socket(socket.AF_UNIX)
    s.connect(sys.argv[1])
    s.sendall(b'screendump ' + sys.argv[2].encode() + b'\n')
    time.sleep(1)
except Exception as exc:
    print('screendump 失败：', exc)
PY

kill "$PID" 2>/dev/null
wait "$PID" 2>/dev/null

echo "串口日志：$OUT/serial.log"
echo "截图：$OUT/screen.ppm"

if grep -qi 'orca-aid' "$OUT/serial.log" 2>/dev/null; then
  echo "串口里找到 orca-aid"
  exit 0
fi

if [ -f "$OUT/screen.ppm" ] && command -v tesseract >/dev/null 2>&1; then
  if tesseract "$OUT/screen.ppm" - -l eng+chi_sim --psm 6 2>/dev/null | grep -qi 'orca-aid'; then
    echo "截图里找到 orca-aid"
    exit 0
  fi
fi

echo "没找到 orca-aid，请看截图。"
exit 1
