Rockchip PX30 EVB, H.264 hardware encoding
==========================================

Experimental configuration to test H.264 encoding with the VPU of the PX30
(VEPU2, a Hantro H1 encoder). It is the rockchip_px30_evb configuration with:

- Linux 7.4-rc7 with
  - the "Add H.264 stateless encode support" series of Paul Kocialkowski
  - the rate control and POC type 2 series of Arun Iyengar on top of it
  - an H.264 encoder backend for the VEPU2, only enabled on the PX30
- GStreamer 1.28.10 with the stateless H.264 encoder of the v4l2codecs
  plugin (v4l2slh264enc)
- FFmpeg and v4l-utils to check the result
- no GPU support

None of these patches is upstream, and the kernel user space API may change.

Build:

  $ make rockchip_px30_evb_h264enc_defconfig
  $ make

SD card (replace sdX with the SD card device):

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M conv=fsync status=progress

Test on the board
-----------------

Log in as root on the serial console (UART5, 115200 8N1) and run:

  # test-h264enc              (1280x720, 60 frames)
  # test-h264enc 1920 1080 30

It encodes a moving test pattern with constant QP (CAVLC and CABAC) and
constant bitrate, decodes the streams with FFmpeg in software and prints the
PSNR against the source. Streams and logs are in /tmp/h264enc.

Encode by hand:

  # gst-launch-1.0 videotestsrc num-buffers=300 ! \
      video/x-raw,format=NV12,width=1280,height=720,framerate=30/1 ! \
      v4l2slh264enc rate-control=cbr bitrate=4000000 ! h264parse ! \
      matroskamux ! filesink location=/root/test.mkv

Limits of the hardware and the driver
-------------------------------------

- 8-bit 4:2:0, up to 1920x1088, progressive only
- I (always IDR) and P pictures with one reference, no B pictures
- one slice and one QP per picture
