Pine64 Ox64
===========

Ox64 is a small board based on the Bouffalo Lab BL808 SoC, that has a 64-bit
T-Head C906 core and 64 MiB of embedded PSRAM. It has 16 MiB of SPI NOR flash
and a microSD card slot.

U-Boot and OpenSBI are in the flash. The kernel and the root filesystem are on
the microSD card.

https://wiki.pine64.org/wiki/Ox64

How to build
============

$ make pine64_ox64_defconfig
$ make

This generates in output/images/:

- u-boot-with-spl.bin, for the flash
- sdcard.img, for the microSD card

How to write the flash
======================

This overwrites the vendor firmware.

1. Connect a 3.3 V UART adapter to pin 1 (GPIO14, TX of the board), pin 2
   (GPIO15, RX of the board) and GND.

2. Hold the BOOT button while powering the board, then release it.

3. Write u-boot-with-spl.bin at offset 0 with the tool of Bouffalo Lab, that
   can be installed with "pip install bflb-iot-tool":

   $ bflb-iot-tool --chipname=bl808 --port=/dev/ttyUSB0 --baudrate=230400 \
       --addr=0x0 --firmware=output/images/u-boot-with-spl.bin --single

How to write the microSD card
=============================

$ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M conv=fdatasync status=progress

How to boot
===========

Connect a 3.3 V UART adapter that supports 2000000 baud to pin 32 (GPIO16, TX of
the board), pin 31 (GPIO17, RX of the board) and GND, and open it at 2000000
8N1. Insert the microSD card and power the board.
