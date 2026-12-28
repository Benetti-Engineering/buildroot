Allwinner boards with Cedrus video decoding
===========================================

These configurations are for the video engine (VPU) of the Allwinner SoCs. They
use only the Cedrus driver of Linux and the v4l2codecs plugin of GStreamer.

  https://linux-sunxi.org/Sunxi-Cedrus

  Configuration                         SoC   Decoders     Output  Display
  olimex_a10_olinuxino_lime_cedrus      A10   M2 H264 VP8  tiled   HDMI
  olimex_a13_olinuxino_cedrus           A13   M2 H264 VP8  tiled   VGA
  olimex_a20_olinuxino_lime_cedrus      A20   M2 H264 VP8  tiled   HDMI
  olimex_a20_olinuxino_lime2_cedrus     A20   M2 H264 VP8  tiled   HDMI
  olimex_a20_olinuxino_micro_cedrus     A20   M2 H264 VP8  tiled   HDMI
  olimex_a33_olinuxino_cedrus           A33   M2 H264 VP8  linear  none
  olimex_a64_olinuxino_cedrus           A64   M2 H264 VP8  linear  HDMI
                                              H265
  rongpin_pro_t507_cedrus               T507  M2 H264 VP8  linear  none
                                              H265

M2 is MPEG-2. Cedrus does not support encoding. "none" means that the device
tree of the board has no display in Linux: only decoding can be tested.

Linux and U-Boot are commits of their development branches ("master" of Linux,
"main" of U-Boot), not releases. The support of the PRO-T507 is not in mainline
yet, its patches are in board/rongpin/pro-t507-cedrus/patches.

The video engine of the A10, A13 and A20 only writes NV12 in 32x32 tiles. The
display engine can show it directly. The two GStreamer patches of this directory
make kmssink use this path, without them the CPU has to convert every frame.

Build
=====

  $ make <configuration>_defconfig
  $ make

Write the SD card
=================

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fsync status=progress

where /dev/sdX is the SD card. On the Olimex boards Linux finds the root
partition by the disk signature of genimage.cfg, because the numbers of the MMC
devices are not fixed. The serial console is ttyS0 at 115200 baud, on the debug
UART connector. Log in as root, without a password.

The eMMC variants of the A20-OLinuXino-LIME2 need
BR2_TARGET_UBOOT_BOARD_DEFCONFIG="A20-OLinuXino-Lime2-eMMC".

Test clips
==========

On a computer with FFmpeg:

  $ SRC="-f lavfi -i testsrc2=size=1280x720:rate=25 -t 10 -pix_fmt yuv420p"
  $ ffmpeg $SRC -c:v libx264 -profile:v high h264.mp4
  $ ffmpeg $SRC -c:v mpeg2video -b:v 8M mpeg2.ts
  $ ffmpeg $SRC -c:v libvpx -b:v 4M vp8.webm
  $ ffmpeg $SRC -c:v libx265 -tag:v hvc1 h265.mp4
  $ python3 -m http.server 8000

Then on the board: wget http://<computer>:8000/h264.mp4

The A13 and A33 boards have no Ethernet: copy the clips to the root partition of
the SD card from the computer.

Test the decoder
================

The driver and its formats:

  # dmesg | grep -i cedrus
  # v4l2-ctl --list-devices
  # v4l2-ctl -d /dev/videoN --list-formats-out --list-formats
  # v4l2-compliance -d /dev/videoN

where /dev/videoN is the device listed for cedrus. The number can change when the
SoC has other video devices.

The GStreamer decoders (v4l2slh264dec, v4l2slmpeg2dec, v4l2slvp8dec, and
v4l2slh265dec on the A64 and T507):

  # gst-inspect-1.0 v4l2codecs

Decoding speed, without a display:

  # gst-launch-1.0 filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! fpsdisplaysink video-sink=fakesink \
        text-overlay=false sync=false -v

Playback on the display of the A10, A13 and A20, without copies:

  # gst-launch-1.0 -v filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! \
        "video/x-raw(memory:DMABuf),drm-format=NV12:0x0900000000000001" ! \
        kmssink driver-name=sun4i-drm
  # gst-launch-1.0 -v filesrc location=mpeg2.ts ! tsdemux ! mpegvideoparse ! \
        v4l2slmpeg2dec ! kmssink driver-name=sun4i-drm
  # gst-launch-1.0 -v filesrc location=vp8.webm ! matroskademux ! \
        v4l2slvp8dec ! kmssink driver-name=sun4i-drm

On the A64 the frames are linear, so no format has to be given:

  # gst-launch-1.0 -v filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! kmssink driver-name=sun4i-drm
  # gst-launch-1.0 -v filesrc location=h265.mp4 ! qtdemux ! h265parse ! \
        v4l2slh265dec ! kmssink driver-name=sun4i-drm

To check the frames against a software decoder, compare the checksum of the
raw video. On the board:

  # gst-launch-1.0 -q filesrc location=h264.mp4 ! qtdemux ! h264parse ! \
        v4l2slh264dec ! videoconvert ! video/x-raw,format=I420 ! \
        filesink location=/dev/stdout | md5sum

On the computer:

  $ ffmpeg -v error -i h264.mp4 -pix_fmt yuv420p -f rawvideo - | md5sum
