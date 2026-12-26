A20-OLinuXino-LIME2 with Cedrus video decoding
==============================================

This configuration is for the video engine (VPU) of the Allwinner A20 on the
A20-OLinuXino-LIME2. It uses only mainline software: the Cedrus driver of Linux
and the v4l2codecs plugin of GStreamer.

  https://www.olimex.com/Products/OLinuXino/A20/A20-OLinuXino-LIME2/
  https://linux-sunxi.org/Sunxi-Cedrus

Linux and U-Boot are commits of their development branches ("master" of Linux,
"main" of U-Boot), not releases.

Cedrus decodes MPEG-2, H.264 and VP8 on the A20. The A20 has no H.265 decoder,
and Cedrus does not support encoding.

The video engine of the A20 only writes NV12 in 32x32 tiles. The display engine
can show it directly. The two GStreamer patches of this board make kmssink use
this path, without them the CPU has to convert every frame.

Build
=====

  $ make olimex_a20_olinuxino_lime2_cedrus_defconfig
  $ make

Write the SD card
=================

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fsync status=progress

where /dev/sdX is the SD card. The serial console is ttyS0 at 115200 baud, on
the debug UART connector. Log in as root, without a password.

The eMMC variants of the board need
BR2_TARGET_UBOOT_BOARD_DEFCONFIG="A20-OLinuXino-Lime2-eMMC".

Test clips
==========

On a computer with FFmpeg:

  $ SRC="-f lavfi -i testsrc2=size=1280x720:rate=25 -t 10 -pix_fmt yuv420p"
  $ ffmpeg $SRC -c:v libx264 -profile:v high h264.mp4
  $ ffmpeg $SRC -c:v mpeg2video -b:v 8M mpeg2.ts
  $ ffmpeg $SRC -c:v libvpx -b:v 4M vp8.webm
  $ python3 -m http.server 8000

Then on the board: wget http://<computer>:8000/h264.mp4

Test the decoder
================

The driver and its formats:

  # dmesg | grep -i cedrus
  # v4l2-ctl --list-devices
  # v4l2-ctl -d /dev/video0 --list-formats-out --list-formats
  # v4l2-compliance -d /dev/video0

The GStreamer decoders (v4l2slh264dec, v4l2slmpeg2dec and v4l2slvp8dec):

  # gst-inspect-1.0 v4l2codecs

Decoding speed, without a display:

  # gst-launch-1.0 filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! fpsdisplaysink video-sink=fakesink \
        text-overlay=false sync=false -v

Playback on HDMI, without copies:

  # gst-launch-1.0 -v filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! \
        "video/x-raw(memory:DMABuf),drm-format=NV12:0x0900000000000001" ! \
        kmssink driver-name=sun4i-drm
  # gst-launch-1.0 -v filesrc location=mpeg2.ts ! tsdemux ! mpegvideoparse ! \
        v4l2slmpeg2dec ! kmssink driver-name=sun4i-drm
  # gst-launch-1.0 -v filesrc location=vp8.webm ! matroskademux ! \
        v4l2slvp8dec ! kmssink driver-name=sun4i-drm

To check the frames against a software decoder, compare the checksum of the
raw video. On the board:

  # gst-launch-1.0 -q filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! videoconvert ! video/x-raw,format=I420 ! \
        filesink location=/dev/stdout | md5sum

On the computer:

  $ ffmpeg -v error -i h264.mp4 -pix_fmt yuv420p -f rawvideo - | md5sum
