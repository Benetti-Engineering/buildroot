D-Robotics RDK X5
=================

The RDK X5 is a single board computer based on the D-Robotics X5
(Sunrise 5) SoC (8x Cortex-A55, Vivante GC8000L GPU):

  https://developer.d-robotics.cc/en/rdkx5

This configuration builds mainline based U-Boot and Linux, and the
Vivante kernel driver and libraries for the GPU:

 - U-Boot: serial console, GPIOs, microSD
 - Linux: serial console, microSD, Ethernet, GPIOs, LED, power button,
   GPU

USB, HDMI, Wi-Fi, Bluetooth, CAN, audio, cameras and the BPU (neural
network accelerator) are not supported yet.

Boot chain
----------

The SPI NAND of the board contains the vendor firmware: DDR
initialization, TF-A BL31, OP-TEE and the vendor U-Boot. The first
three are only available as binaries, and are not built by Buildroot:
the ones already programmed in the SPI NAND are used, and nothing is
written there.

The vendor U-Boot runs boot.scr from the microSD card, which starts the
U-Boot built by Buildroot. This one boots Linux with extlinux.conf.

GPU
---

The GPU libraries (x5-gpu-blobs) are proprietary. They provide EGL (GBM
platform only), OpenGL ES and GBM, and optionally OpenCL and Vulkan. As
there is no display support yet, they can only be used for offscreen
rendering and compute.

How to build
------------

  $ make d_robotics_rdk_x5_defconfig
  $ make

How to write the microSD card
-----------------------------

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fsync status=progress

The serial console is on the debug connector (115200 8N1).
