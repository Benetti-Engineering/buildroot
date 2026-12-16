Arduino VENTUNO Q
=================

Intro
-----

This configuration supports the Arduino VENTUNO Q, built around the
Qualcomm Dragonwing IQ8 (QCS8275, "monaco") SoC:

https://docs.arduino.cc/hardware/ventuno-q

It uses the upstream Linux kernel and Device Tree
(qcom/monaco-arduino-monza.dts), booted by GRUB from the Qualcomm UEFI
firmware. Only the Linux side (MPU) is covered: the STM32H5
microcontroller keeps its own firmware.

It is a small headless configuration: console, eMMC, Ethernet and USB.
AI, camera and multimedia need Qualcomm user space components that are
not packaged in Buildroot; for those, use the Yocto layer:

https://github.com/qualcomm-linux/meta-qcom-arduino

The Qualcomm boot firmware (XBL, UEFI, TrustZone, ...) is not built by
Buildroot: the eMMC must already have it, together with the Qualcomm
Linux partition layout (with the "efi", "dtb_a" and "rootfs"
partitions), for example after flashing once a Qualcomm Linux image for
this board. Images for the IQ-8275 EVK do not work: they are for UFS,
with 4096-byte sectors, while the eMMC has 512-byte sectors. The
partition layout is "qcs8275-monza" in:

https://github.com/qualcomm-linux/qcom-ptool

How to build
------------

  $ make arduino_ventuno_q_defconfig
  $ make

Once the build has finished, output/images/ contains:

  - efi.bin: the EFI System Partition (GRUB, grub.cfg and the kernel)
  - dtb.bin: the Device Tree image for the "dtb_a" partition
  - dtb-el2.bin: the same, with the monaco-el2 overlay applied, for
    firmware running Linux at EL2 (KVM, xbl_config_kvm.elf)
  - rootfs.ext4: the root filesystem

dtb.bin is for firmware that runs Linux at EL1 under the Gunyah
hypervisor (xbl_config.elf). Flash the image matching the firmware.

How to flash
------------

The images are written to eMMC with qdl (https://github.com/qualcomm/qdl)
and the Firehose programmer (prog_firehose_ddr.elf) from the QCS8300
boot binaries:

https://softwarecenter.qualcomm.com/nexus/generic/product/chip/tech-package/QCS8300_bootbinaries.1.0/qcs8300_bootbinaries.1.0-test-device-public/00154/QCS8300_bootbinaries_00154.zip

 (1) Put the board in Emergency Download (EDL) mode: remove power and
     USB, bridge pin 1 (GND) and pin 2 (FORCED_USB_BOOT_N) of the JCTL
     header, apply power (barrel jack or screw terminal), then connect
     the USB-C port to the host. The host must see a 05c6:9008 USB
     device.

 (2) Flash the images:

  $ qdl --storage emmc prog_firehose_ddr.elf \
        write efi output/images/efi.bin \
        write dtb_a output/images/dtb.bin \
        write rootfs output/images/rootfs.ext4

 (3) Remove the JCTL bridge and power cycle the board.

Boot the board
--------------

The debug console is on the JCTL header: pin 4 is TX, pin 6 RX, pin 1
GND, at 1.8V levels (use the Arduino Bughopper or another 1.8V adapter),
115200 8N1. Linux uses ttyMSM0.

The kernel command line is in board/arduino/ventuno-q/grub.cfg; it
mounts the partition labelled "rootfs" as root filesystem.
