Olimex A33-OLinuXino with Cedrus video decoding
===============================================

See board/olimex/allwinner_cedrus/readme.txt for the build, the SD card and the
video decoding tests. This file is about the rest of the board.

Network over USB
================

The board has no Ethernet. Connect its USB-OTG connector to a computer: a USB
network interface appears there and gets the address 192.168.7.1 by DHCP. The
address of the board is 192.168.7.2.

  $ ssh root@192.168.7.2
  $ scp h264.mp4 root@192.168.7.2:

root has no password, so the SSH server only listens on this interface. Use this
configuration for tests, not for a product.

LCD
===

The LCD-OLinuXino panels of Olimex go on the LCD connector, which is not
soldered by default. Select "OLinuXino with LCD-OLinuXino" in the boot menu on
the serial console, within 3 seconds. The panel is recognized by its EEPROM. The
touch controller is not supported yet.

  # modetest -M sun4i-drm -c
  # gst-launch-1.0 -v filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! kmssink driver-name=sun4i-drm

Without the panel this choice only gives errors about it, the board still works.

Sound
=====

  # aplay -l
  # amixer scontrols
  # speaker-test -c 2 -t sine -l 1

The outputs are muted at boot, enable them with amixer.

CPU frequency and temperature
=============================

  # cat /sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq
  # grep . /sys/class/regulator/regulator.*/name | grep vdd-cpu
  # cat /sys/class/thermal/thermal_zone0/temp

The voltage of vdd-cpu follows the frequency.

U-Boot button
=============

  # evtest

It is KEY_SETUP of "1c22800.lradc".
