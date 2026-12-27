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

U-Boot can boot over the network from both Ethernet ports: the
RTL8211F gigabit port on the GMAC and the RTL8125 2.5 gigabit port on
PCIe. Run 'pci enum' to find the RTL8125, then 'net list' to see both.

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

ALSA audio
----------
Use 'aplay -l' and 'arecord -l' to list playback and capture devices.
The examples use ALSA card IDs because card numbers can change at boot.

The ES8388 drives the speaker through Output 1 and the headphone jack
through Output 2. Start with low levels and use 'alsamixer -c rockchipes8388'
to adjust them.

  # amixer -c rockchipes8388 cset name='PCM Volume' 160,160
  # amixer -c rockchipes8388 cset name='Output 1 Playback Volume' 15,15
  # amixer -c rockchipes8388 cset name='Output 2 Playback Volume' 15,15
  # speaker-test -D plughw:rockchipes8388,0 -c 2 -r 48000 -t wav -l 1

To record five seconds from the onboard microphone and play it back,
select Line 2. Use Line 1 instead for the microphone jack.

  # amixer -c rockchipes8388 cset name='Left PGA Mux' 'Line 2'
  # amixer -c rockchipes8388 cset name='Right PGA Mux' 'Line 2'
  # amixer -c rockchipes8388 cset name='Capture Digital Volume' 192,192
  # arecord -D plughw:rockchipes8388,0 -f S16_LE -r 48000 -c 2 -d 5 /tmp/mic.wav
  # aplay -D plughw:rockchipes8388,0 /tmp/mic.wav

For HDMI playback, connect an audio-capable display to HDMI OUT,
enable the display and turn down its volume before running the test.

  # speaker-test -D plughw:HDMI0,0 -c 2 -r 48000 -t wav -l 1

HDMI input capture
------------------
Connect a video source to HDMI IN and select an unprotected signal,
for example 1080p at 60 Hz. The receiver loads a default EDID at boot.

  # v4l2-ctl --list-devices

Use the /dev/videoN node listed under snps_hdmirx in place of
/dev/video0 below. Wait for the receiver to detect the signal before
applying the timings. Format index 0 selects the format reported by
the receiver for the current input.

  # dev=/dev/video0
  # v4l2-ctl -d "$dev" --query-dv-timings
  # v4l2-ctl -d "$dev" --set-dv-bt-timings=query
  # v4l2-ctl -d "$dev" --set-fmt-video=pixelformat=0
  # v4l2-ctl -d "$dev" --get-fmt-video

Capture one raw video frame. Use the reported pixel format, dimensions
and bytes per line to interpret the file.

  # v4l2-ctl -d "$dev" --stream-mmap=4 --stream-count=1 --stream-to=/tmp/frame.raw

Video decoding
--------------
The two RK3588 video decoders (rockchip-vdec driver) decode H.264 and
HEVC. The GStreamer v4l2codecs plugin uses them through the stateless
V4L2 decoder interface. Copy an MP4 file to the board, then play it on
the HDMI output:

  # gst-inspect-1.0 v4l2codecs
  # gst-launch-1.0 filesrc location=/root/video.mp4 ! qtdemux ! \
      h264parse ! v4l2slh264dec ! kmssink

For HEVC, use h265parse and v4l2slh265dec instead. Replace kmssink
with 'fakesink sync=false' to measure the decoding speed alone.

NPU
---
The kernel driver of the three NPU cores (rocket driver) is built as a
module and loaded by udev. Check that it probed:

  # ls /dev/accel
  # dmesg | grep -i rocket

Mesa is built only for its rocket NPU driver and the Teflon TensorFlow
Lite delegate, /usr/lib/libteflon.so: the Mali blob still provides EGL,
OpenGL ES and GBM. Load it as an external delegate from a TensorFlow
Lite program. The image has no such program yet: with Python and the
tflite_runtime package, outside of Buildroot, it is:

  delegate = tflite_runtime.interpreter.load_delegate("libteflon.so")

Set TEFLON_DEBUG=verbose to see which operations run on the NPU.
