Youyeetoo YY3588
================

This configuration supports the Youyeetoo YY3588 development board,
based on the Rockchip RK3588:

https://www.youyeetoo.com/products/youyeetoo-yy3588-development-board

The Linux kernel is mainline Linux, which supports the board since
Linux 7.3.

U-Boot is mainline U-Boot 2026.10 with two patches: the board support,
which is not upstream yet and comes from Armbian, and an upstream fix
that makes the SPL always set the CPU clocks, without which the big
cores can be left on the 24 MHz oscillator until Linux scales them.

The DDR init and BL31 binary blobs provided by Rockchip in rkbin are
used, instead of Trusted Firmware-A.

Build:

  $ make youyeetoo_yy3588_defconfig
  $ make

Files created in output directory
---------------------------------

output/images

├── Image
├── rk3588_bl31_v1.48.elf
├── rk3588_ddr_lp4_2112MHz_lp5_2400MHz_v1.18.bin
├── rk3588-youyeetoo-yy3588.dtb
├── rootfs.ext2
├── rootfs.ext4 -> rootfs.ext2
├── rootfs.tar
├── sdcard.img
├── u-boot.bin
└── u-boot-rockchip.bin

Creating bootable SD card:
--------------------------
sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M conv=fsync status=progress

/dev/sdX is the path in host via which SD card is detected
Where X is your SD card device

Insert the micro SD card in the board micro SD slot and power on the
board. The SoC tries the eMMC before the micro SD card, so if the eMMC
contains a bootloader, that one is started instead.

Serial console
--------------
The serial console is available on the debug UART (UART2) of the board.

Launch minicom at host with 1500000 8N1

Login:
------
Enter 'root' as login user, and the prompt is ready.

GPU acceleration
----------------
The Mali-G610 GPU of the RK3588 is driven by the out-of-tree Arm kbase
kernel driver (mali-valhall-driver package, valhall_kbase.ko) together
with the proprietary Rockchip Mali g24p0 userspace libraries
(rockchip-mali package), providing OpenGL ES, EGL and GBM. The
rockchip-mali package also installs the CSF firmware of the GPU, which
the kernel driver loads from /lib/firmware. The Panthor driver of the
kernel is disabled, since it handles the same GPU.

The display drivers are built into the kernel, valhall_kbase.ko is
loaded automatically by udev.

To test it on the HDMI output of the board:

  # glmark2-es2-drm
  # kmscube

modetest, from the libdrm tests, shows the display pipeline:

  # modetest -M rockchip

Wi-Fi
-----
The optional Realtek RTL8852BE M.2 module uses PCIe for Wi-Fi.
Use 'iw dev' to check the interface name and replace wlan0 below
if needed. Enter the passphrase when prompted.

  # umask 077
  # echo ctrl_interface=/var/run/wpa_supplicant > /run/wpa_supplicant.conf
  # wpa_passphrase 'your-SSID' >> /run/wpa_supplicant.conf
  # wpa_supplicant -B -i wlan0 -c /run/wpa_supplicant.conf
  # wpa_cli -i wlan0 status

Once wpa_state is COMPLETED, request an address with DHCP.

  # udhcpc -i wlan0

Bluetooth
---------
The RTL8852BE uses USB for Bluetooth. With the module installed,
check the controller and scan for nearby devices with bluetoothctl.

  # bluetoothctl
  [bluetooth]# list
  [bluetooth]# power on
  [bluetooth]# scan on
  [bluetooth]# scan off
  [bluetooth]# quit
