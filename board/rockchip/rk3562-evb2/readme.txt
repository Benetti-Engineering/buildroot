Rockchip RK3562 EVB2
====================

This configuration supports the Rockchip RK3562 evaluation board
(RK3562 EVB2 V10), using mainline Linux.

Mainline U-Boot and Trusted Firmware-A do not support the RK3562 yet,
so the Rockchip vendor U-Boot (next-dev branch) is used, together with
the DDR init, BL31 and OP-TEE binary blobs provided by Rockchip in
rkbin.

Build:

  $ make rockchip_rk3562_evb2_defconfig
  $ make

Files created in output directory
---------------------------------

output/images

├── Image
├── rk3562_bl31_v1.21.elf
├── rk3562_bl32_v1.07.bin
├── rk3562_ddr_1332MHz_v1.07.bin
├── rk3562-evb2-v10.dtb
├── rootfs.ext2
├── rootfs.ext4 -> rootfs.ext2
├── rootfs.tar
├── sdcard.img
├── u-boot.bin
└── u-boot-rockchip.bin

Creating bootable SD card:
--------------------------
sudo dd if=output/images/sdcard.img of=/dev/sdX && sync

/dev/sdX is the path in host via which SD card is detected
Where X is your SD card device

Insert the micro SD card in the board micro SD slot and power on the
board.

Serial console
--------------
The serial console is available on the debug UART (UART0) of the board.

Launch minicom at host with 1500000 8N1

Login:
------
Enter 'root' as login user, and the prompt is ready.
