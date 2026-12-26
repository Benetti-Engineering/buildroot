Rockchip RK3562 EVB2
====================

This configuration supports the Rockchip RK3562 evaluation board
(RK3562 EVB2 V10).

The Linux kernel is mainline Linux plus the patches adding the RK3562
display (VOP2, MIPI DSI), Ethernet (GMAC), USB, audio and temperature
sensor support, fixing PCIe and enabling the 5.5" 1080x1920 MIPI DSI
panel, the GPU, Ethernet, USB, audio and Bluetooth of the board, which
are not upstream yet.

Mainline U-Boot does not support the RK3562 yet, so a U-Boot tree
based on the work in progress RK3562 support by Jonas Karlman is used.
There is no Trusted Firmware-A support and no open DDR init for this
SoC either, so the DDR init and BL31 binary blobs provided by Rockchip
in rkbin are used.

Build:

  $ make rockchip_rk3562_evb2_defconfig
  $ make

Files created in output directory
---------------------------------

output/images

├── Image
├── rk3562_bl31_v1.21.elf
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
sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M conv=fsync status=progress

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

GPU acceleration
----------------
The Mali-G52 GPU of the RK3562 is driven by the out-of-tree Arm kbase
kernel driver (mali-bifrost-driver package, bifrost_kbase.ko) together
with the proprietary Rockchip Mali g24p0 userspace libraries
(rockchip-mali package), providing OpenGL ES, EGL and GBM. The Panfrost
driver of the kernel is disabled, since it handles the same GPU.

The display, panel and backlight drivers are built into the kernel,
bifrost_kbase.ko is loaded automatically by udev.

To test it on the MIPI-DSI panel of the board:

  # glmark2-es2-drm
  # kmscube

modetest, from the libdrm tests, shows the display pipeline:

  # modetest -M rockchip

Ethernet
--------
The Gigabit Ethernet port (GMAC0 with a Motorcomm YT8531 PHY) is eth0:

  # ifconfig eth0 up
  # udhcpc -i eth0

WiFi
----
The board has an AMPAK AP6275S WiFi/Bluetooth module (BCM43752) on SDIO,
driven by brcmfmac with the firmware of the armbian-firmware package.
udev names the interface after its MAC address (wlx...), "iw dev" shows
it. To connect to a WPA2 network:

  # iw dev
  # wpa_passphrase <ssid> <passphrase> > /etc/wpa_supplicant.conf
  # wpa_supplicant -B -i <interface> -c /etc/wpa_supplicant.conf
  # udhcpc -i <interface>

Bluetooth
---------
The Bluetooth part of the module is on UART1. bluetoothd is started at
boot:

  # bluetoothctl power on
  # bluetoothctl --timeout 15 scan on

USB
---
The USB 2.0 host port works out of the box. The OTG port follows its ID
pin: with a host cable it is a second host port, otherwise it is a USB
device. The slot next to it is PCIe, so the OTG port is USB 2.0 only.

Temperature
-----------
The SoC temperature, in millidegrees Celsius:

  # cat /sys/class/thermal/thermal_zone0/temp

Audio
-----
The codec in the RK809 PMIC drives the headphone jack and the speaker,
one at a time. Select the output (HP or SPK) and play a test tone:

  # aplay -l
  # amixer -c RK809 sset 'Playback Mux' HP
  # amixer -c RK809 sset Master 80%
  # speaker-test -D plughw:RK809 -c 2 -t sine -l 1

To record from the microphone:

  # arecord -D plughw:RK809 -f S16_LE -r 48000 -c 2 -d 5 /tmp/test.wav

The SPDIF output is the SPDIF card:

  # speaker-test -D plughw:SPDIF -c 2 -t sine -l 1
