Luckfox Aura
============

Luckfox Aura is a single board computer based on the Rockchip RV1126B SoC, that
has four Cortex-A53 cores. It has LPDDR4X memory, a microSD card slot, Gigabit
Ethernet, a USB hub, a USB Type-C port and a 40-pin header.

https://wiki.luckfox.com/Luckfox-Aura/

How to build
============

$ make luckfox_aura_defconfig
$ make

This generates output/images/sdcard.img, that contains:

- u-boot-rockchip.bin at 32 KiB: the DRAM initialization blob from Rockchip,
  U-Boot SPL, TF-A and U-Boot
- rootfs.ext4 at 16 MiB: the root filesystem, with the kernel in /boot

How to write the microSD card
=============================

$ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fdatasync status=progress

How to boot
===========

Connect a 3.3 V UART adapter that supports 1500000 baud to the 3-pin debug
header H6:

  pin 1  RX of the board
  pin 2  GND
  pin 3  TX of the board

Open it at 1500000 8N1, insert the microSD card and power the board.

The board is powered by the power-only Type-C connector. The other one is a USB
3.0 dual role port. Connected to a PC it is a USB device and shows up as a serial
port, that is /dev/ttyGS0 on the board. With a USB device plugged in it is a USB
host and supplies 5 V.

What is not supported
=====================

Wi-Fi, Bluetooth, CPU frequency scaling, camera, audio, the video codec and the
NPU. The kernel patches add the MIPI DSI display path of the SoC, but no panel is
described in the device tree.
