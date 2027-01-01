# live 构建说明

## 为什么手工

容器里 live-build 装不上：apt 的 php8.3-sqlite3 有坏依赖，系统里有 php 进程在跑，不动 php 包。所以不用 live-build，手工打包。

## 步骤

1. 用 debootstrap 建 Debian 13 最小系统，装 xfce4、orca。
2. 补这些包：

```
apt-get install -y --no-install-recommends \
  linux-image-amd64 live-boot live-boot-initramfs-tools live-config \
  lightdm lightdm-gtk-greeter \
  firefox-esr espeak-ng speech-dispatcher pulseaudio pulseaudio-utils \
  xclip xdotool xinput xfce4-terminal fonts-noto-cjk
```

3. 复制脚本：

```
mkdir -p /opt/orca-aid
cp orca-aid /opt/orca-aid/orca-aid
```

4. 跑 live/config/hooks/live/001-orca-aid.hook.chroot（自动登录 user，autostart orca-aid）。

5. 压 squashfs：

```
mksquashfs <rootfs> live/filesystem.squashfs -comp xz -e boot -noappend
```

6. 复制内核和 initrd：

```
cp <rootfs>/boot/vmlinuz-* live/vmlinuz
cp <rootfs>/boot/initrd.img-* live/initrd.img
```

7. isolinux 引导：isolinux.bin、ldlinux.c32、isolinux.cfg，default live，timeout 0。

8. 打包：

```
xorriso -as mkisofs -o orca-aid.iso \
  -b isolinux/isolinux.bin -c isolinux/boot.cat \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -J -R -V ORCA-AID iso-root
```

## 已知限制

- 只有 BIOS 引导（isolinux），没有 UEFI。
- 手工打包，没有 live-build 的校验和文件。
