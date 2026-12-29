Tinker RK3288
=============

Tinker Board is a Single Board Computer (SBC) in an ultra-small form
factor that offers class-leading performance while leveraging outstanding
mechanical compatibility.

Tinker link:
https://www.asus.com/in/Single-Board-Computer/Tinker-Board/

Wiki link:
https://openedev.amarulasolutions.com/display/ODWIKI/Tinker+RK3288

How to build it
===============

  $ make asus_tinker_rk3288_defconfig

Then you can edit the build options using

  $ make menuconfig

Compile all and build rootfs image:

  $ make

Prepare your SDCard
===================

Buildroot generates a ready-to-use SD card image that you can flash directly to
the card. The image will be in output/images/sdcard.img.
You can write this image directly to an SD card device (i.e. /dev/xxx):

  $ sudo dd if=output/images/sdcard.img of=/dev/xxx
  $ sudo sync

Finally, you can insert the SD card to the Tinker RK3288 board and boot it.

Wi-Fi
=====

The RTL8723BS Wi-Fi module is supported by the r8723bs driver, that is
loaded at boot. Add your network to /etc/wpa_supplicant.conf:

  # wpa_passphrase <ssid> <passphrase> >> /etc/wpa_supplicant.conf

Then connect to it:

  # ifconfig wlan0 up
  # wpa_supplicant -B -i wlan0 -c /etc/wpa_supplicant.conf
  # udhcpc -i wlan0

Bluetooth
=========

The Bluetooth half of the RTL8723BS is on UART0, driven by hci_uart, that
is loaded at boot. To pair with a device:

  # bluetoothctl
  [bluetooth]# power on
  [bluetooth]# scan on
  [bluetooth]# pair <address>

For a keyboard or a mouse, trust it and connect to it too:

  [bluetooth]# trust <address>
  [bluetooth]# connect <address>

Video codecs
============

The image has GStreamer with the plugins for the hardware codecs. To see
the video devices and the elements for them:

  # v4l2-ctl --list-devices
  # gst-inspect-1.0 v4l2codecs
  # gst-inspect-1.0 video4linux2

To play the video of a H.264 file on HDMI:

  # gst-launch-1.0 filesrc location=video.mp4 ! qtdemux ! h264parse ! \
      v4l2slh264dec ! kmssink

For HEVC use h265parse and v4l2slh265dec instead.

Device tree overlays
====================

Four overlays are installed in /boot, but not applied:

  rk3288-tinker-header.dtbo     I2C1, I2C4 and SPI2 on the 40-pin header
  rk3288-tinker-rpi-7inch.dtbo  Raspberry Pi 7" touch display (800x480)
  rk3288-tinker-ov5647.dtbo     Raspberry Pi Camera Module 1
  rk3288-tinker-imx219.dtbo     Raspberry Pi Camera Module 2

To apply one or more of them, add this line to the entry in
/boot/extlinux/extlinux.conf and reboot:

  fdtoverlays /boot/rk3288-tinker-header.dtbo

Apply the one for the display only with the display connected: without it
the display driver keeps waiting for it and HDMI doesn't work either.

Apply only one of the two for the cameras. To see the camera and the
devices to capture from:

  # media-ctl -p

NOTE:
USB power supply requires more than the standard 500mA USB current, so
this board must be supplied from a capable port or from an external
AC/DC adapter. Otherwise it will hang forever while loading the kernel
image.
