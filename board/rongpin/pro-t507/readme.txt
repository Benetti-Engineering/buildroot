Rongpin PRO-T507
================

The PRO-T507 is a development board from Shenzhen Rongpin Electronic
Technology, built around the Allwinner T507 (quad Cortex-A53), the
industrial variant of the H616 die.

This configuration builds mainline TF-A, U-Boot and Linux. The board
device tree is not in mainline yet: it is added by the patches in
board/rongpin/pro-t507/patches/.

Supported: serial console on UART0 (PH0/PH1), microSD card, eMMC, Mali-G31
GPU.

GPU: the Arm kbase kernel driver (mali-bifrost-driver, bifrost_kbase.ko)
runs the Mali-G31 with the Allwinner binary user-space library
(sunxi-mali-blobs, Bifrost r20p0 for fbdev, with OpenCL). As there is no
display yet, EGL can only render off-screen (pbuffer). The binary
library needs a glibc toolchain with C++ support.

Not supported yet: the AXP853T PMIC (U-Boot and Linux leave it at its
power-on defaults, so CPU frequency scaling is off), Ethernet, USB,
display, audio.

DRAM: the core board has LPDDR4. The U-Boot defconfig uses the settings
of Rongpin's SDK (720 MHz) and DRAM PHY address map 1, the only LPDDR4
mapping in the boot0 of the factory images.

How to build
============

    $ make rongpin_pro_t507_defconfig
    $ make

How to write the microSD card
=============================

The build produces output/images/sdcard.img. Write it to a microSD card,
where sdX is the card:

    $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M status=progress conv=fsync

Insert the card and power the board up. The T507 boot ROM tries the
microSD card before the eMMC. The console is on UART0, 115200 8N1.
