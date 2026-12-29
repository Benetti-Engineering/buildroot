FriendlyElec NanoPi NEO3 Plus
=============================

https://wiki.friendlyelec.com/wiki/index.php/NanoPi_NEO3_Plus

This configuration supports the FriendlyElec NanoPi NEO3 Plus, a small
headless board with a Rockchip RK3528A SoC, 1GB or 2GB of RAM, Gigabit
Ethernet and one USB 3.0 port.

U-Boot uses the same configuration for all the FriendlyElec NanoPi
RK3528 boards and detects the board at boot. The NanoPi NEO3 Plus
support is not in mainline U-Boot yet, so a tree that adds it is used.

Trusted Firmware-A does not support the RK3528 and there is no open
source DDR initialization for it, so the binaries provided by Rockchip
in rkbin are used for both.

How to build
============

  $ make friendlyarm_nanopi_neo3_plus_defconfig
  $ make

Files created in output directory
=================================

output/images
├── Image
├── rk3528_bl31_v1.21.elf
├── rk3528_ddr_1056MHz_v1.14.bin
├── rk3528-nanopi-neo3-plus.dtb
├── rootfs.ext2
├── rootfs.ext4 -> rootfs.ext2
├── sdcard.img
├── u-boot.bin
└── u-boot-rockchip.bin

How to write the SD card
========================

Copy the bootable "sdcard.img" onto a microSD card with "dd":

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M conv=fsync status=progress

Insert the microSD card in the board and power it up. The console is on
the debug UART, 1500000 8N1. Log in as root, without a password.

The Ethernet port is configured with DHCP at boot.
