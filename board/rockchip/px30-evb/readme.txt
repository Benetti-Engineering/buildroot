Rockchip PX30 EVB
=================

This configuration supports the Rockchip PX30 evaluation board (also
known as PX30 Mini EVB), using mainline Linux, U-Boot and Trusted
Firmware-A.

Build:

  $ make rockchip_px30_evb_defconfig
  $ make

Files created in output directory
---------------------------------

output/images

├── bl31.elf
├── idbloader.img
├── Image
├── px30-evb.dtb
├── rootfs.ext2
├── rootfs.ext4 -> rootfs.ext2
├── rootfs.tar
├── sdcard.img
├── u-boot.bin
└── u-boot.itb

Creating bootable SD card:
--------------------------
sudo dd if=output/images/sdcard.img of=/dev/sdX && sync

/dev/sdX is the path in host via which SD card is detected
Where X is your SD card device

Insert the micro SD card in the board micro SD slot and power on the
board.

Serial console
--------------
The serial console is available on the debug UART (UART5) of the board.

Launch minicom at host with 115200 8N1

Login:
------
Enter 'root' as login user, and the prompt is ready.
