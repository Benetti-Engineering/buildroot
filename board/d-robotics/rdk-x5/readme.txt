D-Robotics RDK X5
=================

The RDK X5 is a single board computer based on the D-Robotics X5
(Sunrise 5) SoC (8x Cortex-A55, Vivante GC8000L GPU):

  https://developer.d-robotics.cc/en/rdkx5

This configuration builds mainline based U-Boot and Linux, and the
Vivante kernel driver and libraries for the GPU:

 - U-Boot: serial console, GPIOs, microSD, I2C0, Ethernet, USB host,
   USB mass storage gadget and HDMI console
 - Linux: serial console, microSD, Ethernet, GPIOs, LED, power button,
   GPU, I2C0, USB, CAN FD, analog audio and HDMI video

These drivers still need testing on hardware. Wi-Fi, Bluetooth,
cameras and the BPU (neural network accelerator) are not supported yet.

I2C0 is configured for 3.3 V at 100 kHz. List the bus with "i2c bus"
in U-Boot or "i2cdetect -l" in Linux.

Boot chain
----------

The SPI NAND of the board contains the vendor firmware: DDR
initialization, TF-A BL31, OP-TEE and the vendor U-Boot. The first
three are only available as binaries, and are not built by Buildroot:
the ones already programmed in the SPI NAND are used, and nothing is
written there.

The vendor U-Boot checks for an extlinux menu before running boot.scr.
Keep the menu under /rdk-x5/extlinux/ so that the factory bootloader
runs /boot.scr and starts the U-Boot built by Buildroot. Its control
device tree limits the search to /rdk-x5/ to avoid running the same
script again.

Linux finds the second partition by its MBR PARTUUID (52444b35-02).
If you change the disk signature in genimage.cfg, update extlinux.conf
to match. Avoid attaching two copies of the image at boot.

HDMI and GPU
------------

Connect a 720p60 HDMI monitor before power-on. U-Boot mirrors the
serial console to the display at that fixed mode. Linux reads EDID
and sets up its own framebuffer console. The login prompt stays on
serial. The default menu entry keeps the analog ES8326 audio path.

The optional HDMI audio entry requires I2S0 MCLK, SCLK, WS and DO
wired to the SiI9022 MCLK, SCK, WS and SD0 inputs. The public RDK X5
connector drawing does not confirm this wiring. Check your board
before using this option. It replaces the analog sound card for
that boot. With a monitor advertising stereo LPCM, check the card
number with aplay and test each channel at low volume:

  # aplay -l
  # speaker-test -D plughw:0,0 -c 2 -r 48000 -t sine -l 1

Replace 0 with the card number for RDK X5 HDMI if necessary.

The GPU libraries (x5-gpu-blobs) are proprietary. They provide EGL (GBM
platform only), OpenGL ES and GBM, and optionally OpenCL and Vulkan.

RGB scanout and Vivante
-----------------------

The DC8000 Nano reads linear XRGB8888, ARGB8888, XBGR8888, ABGR8888
and RGB565 framebuffers. The BT.1120 transmitter converts the RGB
stream to limited-range BT.601 YUV in hardware. Ordinary KMS clients
can allocate dumb buffers or import contiguous DMA-BUFs. Use the
returned pitch. RGB base and pitch must be 64-byte aligned. The
display DMA range must fit below 4 GiB. Tiling is unsupported.

Packed YUYV bypasses the DC and needs an 8-byte aligned base with
pitch equal to twice the active width. Use the DTBs from this image.
Older DTBs lack the DC resources and still use CPU conversion for RGB.

Identify the BT.1120 card and galcore render node, then use the
connector ID reported by modetest to check RGB scanout.

  # modetest -M x5-bt1120 -c
  # ls -l /sys/class/drm/card*/device/driver
  # modetest -M x5-bt1120 -s <id>:1280x720-60@XR24

Exit modetest to release DRM master. Replace the device numbers in
the following examples with those for your board.

  # kmscube -D /dev/dri/card0 -R /dev/dri/renderD128 -v 1280x720-60

The board patch adds -R for a separate render node. KMS allocates
two linear XRGB8888 buffers. EGL imports each DMA-BUF as ARGB8888
and GLES renders the cube into it. The display ignores alpha. After
glFinish the legacy KMS page flip exchanges buffers at vblank.
This path requires EGL DMA-BUF import and renderable linear textures.
It uses no CPU copy, YUV shader or intermediate scanout allocation.
Check the renderer, colour, motion and flip rate on the monitor.
Profiling is needed to rule out internal Vivante driver copies.

Compare the two scanout paths with the same shaded colour bars.

  # x5-scanout /dev/dri/card0 /dev/dri/renderD128 --rgb
  # x5-scanout /dev/dri/card0 /dev/dri/renderD128

Each test displays eight bars for five seconds and restores the
previous mode. The RGB test renders a full 1280x720 frame. The
second test imports a YUYV buffer as 640x720 ARGB8888 and packs two
pixels per GLES fragment. Small rounding differences are expected.

To isolate rendering, or try standard GBM window surfaces if the
Vivante library accepts the KMS card and supplies linear buffers, use

  # kmscube -O -D /dev/dri/renderD128 -c 100
  # kmscube -D /dev/dri/card0 -f XR24 -m 0 -v 1280x720-60

How to build
------------

  $ make d_robotics_rdk_x5_defconfig
  $ make

How to write the microSD card
-----------------------------

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fsync status=progress

The serial console is on the debug connector (115200 8N1).
