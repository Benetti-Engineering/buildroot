Qualcomm Dragonwing IQ-9075 EVK
===============================

Intro
-----

This configuration supports the Qualcomm Dragonwing IQ-9075 EVK, built
around the QCS9075 SoC ("lemans"):

https://www.qualcomm.com/developer/hardware/iq-9075-evaluation-kit

It uses the upstream Linux kernel and Device Tree (qcom/lemans-evk.dts),
booted by GRUB from the Qualcomm UEFI firmware.

The Qualcomm boot firmware (XBL, UEFI, TrustZone, ...) is not built by
Buildroot: the board must already have it, together with the Qualcomm
Linux partition layout (with the "efi", "dtb_a" and "rootfs"
partitions), for example after flashing a Qualcomm Linux or
qcom-deb-images release once.

Cameras are not enabled: they need an extra Device Tree overlay. AI
inference on the compute DSPs is not covered either: it needs Qualcomm
user space components that are not packaged in Buildroot.

How to build
------------

  $ make qualcomm_iq_9075_evk_defconfig
  $ make

Once the build has finished, output/images/ contains:

  - efi.bin: the EFI System Partition (GRUB, grub.cfg and the kernel)
  - dtb.bin: the Device Tree image for the "dtb_a" partition
  - dtb-el2.bin: the same, with the lemans-el2 overlay applied, for
    firmware running Linux at EL2 (KVM, xbl_config_kvm.elf)
  - rootfs.ext4: the root filesystem

dtb.bin is for firmware that runs Linux at EL1 under the Gunyah
hypervisor (xbl_config.elf). Flash the image matching the firmware:
the wrong one leaves the remote processors without IOMMU setup, or
makes the kernel crash early.

How to flash
------------

The images are written to UFS with qdl (https://github.com/qualcomm/qdl)
and the Firehose programmer (prog_firehose_ddr.elf) from the QCS9100
boot binaries:

https://softwarecenter.qualcomm.com/nexus/generic/product/chip/tech-package/QCS9100_bootbinaries.1.0/qcs9100_bootbinaries.1.0-test-device-public/00154/QCS9100_bootbinaries_00154.zip

 (1) Put the board in Emergency Download (EDL) mode: power off, set the
     SW2 DIP switches 1, 2 and 4 OFF and 3 ON, connect the USB0 Type-C
     port to the host and power on. The host must see a 05c6:9008 USB
     device.

 (2) Flash the images:

  $ qdl --storage ufs prog_firehose_ddr.elf \
        write efi output/images/efi.bin \
        write dtb_a output/images/dtb.bin \
        write rootfs output/images/rootfs.ext4

 (3) Set the SW2 DIP switches back to boot from UFS and power cycle
     the board.

Boot the board
--------------

The debug console is on the micro-USB port, through the on-board FTDI
chip: use the second serial port it exposes (e.g. /dev/ttyUSB1) at
115200 8N1. Linux uses ttyMSM0.

The kernel command line is in board/qualcomm/iq-9075-evk/grub.cfg; it
mounts the partition labelled "rootfs" as root filesystem.

Multimedia
----------

The root filesystem has the firmware of the GPU, the DSPs and the video
codec, Mesa (freedreno for OpenGL ES, turnip for Vulkan), and a few test
tools:

  - display and GPU: modetest -M msm, kmscube
  - video codec: v4l2-ctl --list-devices
  - DSPs: cat /sys/class/remoteproc/remoteproc*/state
  - audio, played through the audio DSP: aplay -l

The video codec is disabled by the lemans-el2 overlay, so it is not
available with dtb-el2.bin.
