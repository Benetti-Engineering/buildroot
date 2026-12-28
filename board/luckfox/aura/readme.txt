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

Audio and RTC
=============

The headphone jack is the ALSA card "Luckfox Aura". To play a test tone, add
BR2_PACKAGE_ALSA_UTILS and BR2_PACKAGE_ALSA_UTILS_SPEAKER_TEST and run this with a
low volume first:

  # speaker-test -c 2 -r 48000 -t sine

To record from the microphone input, add BR2_PACKAGE_ALSA_UTILS_APLAY and
BR2_PACKAGE_ALSA_UTILS_AMIXER and run:

  # amixer -c 0 sset 'Mic' 16
  # arecord -D plughw:0,1 -f S16_LE -c 2 -r 48000 -d 5 test.wav

Only one of the two audio ADCs of the SoC is supported, so either the
microphone of the board or the MIC0 test points are recorded, not both.

The RTC keeps the time while the board is off if a battery is connected to the
2-pin connector H5. "hwclock -w" sets it from the system time.

What is not supported
=====================

Wi-Fi and Bluetooth: the SDIO and UART buses of the module are enabled, but
there is no driver for the module itself. CPU frequency scaling, the video
codec, the ISP and the NPU. The kernel patches add the MIPI DSI display path
and the MIPI CSI-2 camera capture path of the SoC, but no panel and no camera
sensor are described in the device tree.
