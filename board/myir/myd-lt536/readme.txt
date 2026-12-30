MYIR MYD-LT536
==============

Development board with the MYC-LT536 module: Allwinner T536, LPDDR4, eMMC.

Status
======

Not tested on hardware. sdcard.img does not boot on its own. There is no open
source DRAM initialization or TF-A for the T536, so these parts of the
Allwinner SDK are needed and are not included:

  - boot0, which initializes the DRAM and loads the rest
  - the boot package with TF-A (BL31), OP-TEE and U-Boot

The Linux port has clocks, pin control, interrupts and UART only. There is no
SD card, eMMC, Ethernet or USB, so the root filesystem is an initramfs built
into the kernel and changes to it are lost at reboot.

Build
=====

  $ make myir_myd_lt536_defconfig
  $ make

Files in output/images:

  sdcard.img                       SD card with kernel, device tree, boot.scr
  u-boot.bin                       U-Boot, to put in Allwinner's boot package
                                   in place of the one of the SDK
  Image                            kernel with the root filesystem
  sun55i-t536-myir-myd-lt536.dtb   device tree

Create the SD card
==================

Find the device of the SD card, everything on it is lost:

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fsync status=progress

The first 32 MiB are left empty, except for the partition table, for boot0 and
the boot package.

Boot
====

The serial console is assumed to be UART0 at 115200 8N1.

With the U-Boot of the vendor image in the eMMC, stop it at the prompt, insert
the SD card and run:

  => load mmc 0:1 0x4fc00000 boot.scr
  => source 0x4fc00000

This needs a vendor U-Boot with the load, source, fdt and booti commands and
the SD card as mmc 0.

The U-Boot built here is set up to find and run boot.scr by itself.

Log in as root, no password.
