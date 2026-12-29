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

Camera
======

An IMX415 camera module on the CSI0 connector (H3) is described in a second
device tree. To use it, choose "Linux, IMX415 camera on CSI0" in the menu U-Boot
shows on the serial console for 3 seconds, or make it the default in
/boot/extlinux/extlinux.conf.

There is no driver for the ISP, so the capture device gives the raw Bayer data
of the sensor. With BR2_PACKAGE_LIBV4L and BR2_PACKAGE_LIBV4L_UTILS:

  # media-ctl -p
  # v4l2-ctl -d /dev/video0 --stream-mmap --stream-count=10 --stream-to=frames.raw

Video decoder
=============

The hardware video decoder is a stateless V4L2 decoder for H.264 and HEVC. It
needs a player that supports such decoders, for example GStreamer with
v4l2slh264dec and v4l2slh265dec (BR2_PACKAGE_GST1_PLUGINS_BAD_PLUGIN_V4L2CODECS)
or FFmpeg with v4l2-request.

2D graphics engine
==================

The RGA scales, rotates, flips and converts pictures of up to 4096x4096. It is
a V4L2 memory-to-memory device, "v4l2-ctl --list-devices" shows it as
rockchip-rga. GStreamer uses it as v4l2convert. To scale and convert one test
picture with BR2_PACKAGE_LIBV4L and BR2_PACKAGE_LIBV4L_UTILS, if it is
/dev/video1:

  # v4l2-ctl -d /dev/video1 \
      --set-fmt-video-out=width=1280,height=720,pixelformat=NV12 \
      --set-fmt-video=width=640,height=360,pixelformat=BGR3 \
      --stream-mmap --stream-out-mmap --stream-count=1 --stream-to=out.raw

CPU frequency
=============

The CPU cores run at 816, 1008 or 1200 MHz. The higher rates of the SoC need a
higher core voltage, and the regulator of the cores is not described yet. Above
85 degrees the kernel lowers the rate.

PWM
===

Two PWM outputs are enabled on the 40-pin header: GPIO5_D3 (20700000.pwm)
and GPIO5_D2 (20710000.pwm). "ls -l /sys/class/pwm" shows which pwmchip
belongs to which. For a 1 kHz signal with a 25 % duty cycle, if GPIO5_D3
is pwmchip0:

  cd /sys/class/pwm/pwmchip0
  echo 0 > export
  echo 1000000 > pwm0/period
  echo 250000 > pwm0/duty_cycle
  echo 1 > pwm0/enable

What is not supported
=====================

Wi-Fi and Bluetooth: the SDIO and UART buses of the module are enabled, but
there is no driver for the module itself. The regulator of the CPU cores, the
video encoder, the ISP and the NPU. The kernel patches add the MIPI DSI display
path of the SoC, but no panel is described in the device tree.
