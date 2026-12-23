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

The X5 BT.1120 driver handles scanout separately from galcore. Linear
YUYV buffers with an 8-byte aligned base and pitch equal to twice
the active width are scanned directly from contiguous DMA memory.
XRGB8888 (including the console and ordinary kmscube) still needs
CPU conversion. Tiled buffers are not supported.

Check the connector and modes, then identify the X5 KMS device:

  # modetest -M x5-bt1120 -c
  # ls -l /sys/class/drm/card*/device/driver

Try a modeset with the connector ID reported by modetest:

  # modetest -M x5-bt1120 -s <id>:1280x720-60

Exit modetest before taking DRM master with x5-scanout. Substitute
the BT.1120 card and galcore render node for the examples below:

  # x5-scanout /dev/dri/card0 /dev/dri/renderD128

Expect eight shaded bars for five seconds and then the prior display.
The program exports a 1280x720 YUYV buffer from KMS, imports that
DMA-BUF into EGL as 640x720 ARGB8888 and packs two pixels per GLES
fragment. This is a shared allocation with no CPU pixel copy or
readback. It requires the GPU driver to render to a linear imported
texture. The test fails rather than falling back to an RGB copy.
Check the renderer and the actual image. Internal driver resolves
cannot be ruled out without profiling on hardware.

To test rendering independently of scanout, select the galcore render
node (shown here as renderD128):

  # kmscube -O -D /dev/dri/renderD128 -c 100

Stop modetest before trying GLES with the X5 card number:

  # kmscube -D /dev/dri/cardN

This last test depends on Vivante GBM accepting the separate KMS
device and providing a linear buffer. Verify the reported renderer
and the image on the monitor. A successful modeset alone only tests
the display driver.

How to build
------------

  $ make d_robotics_rdk_x5_defconfig
  $ make

How to write the microSD card
-----------------------------

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fsync status=progress

The serial console is on the debug connector (115200 8N1).
