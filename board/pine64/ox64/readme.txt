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

How to use USB
==============

The Type-C port is a USB device: once connected to a PC it shows up as a serial
port, that is /dev/ttyGS0 on the board.

To use it as a host, add this line to /boot/extlinux/extlinux.conf:

  fdtoverlays /boot/bl808-pine64-ox64-usb-host.dtbo

The board can't switch the 5 V of the port, that is shared with the micro-USB
port and with pin 40. Power the board from one of them, and don't connect
another host to the Type-C port.

How to use Ethernet
===================

The board has no Ethernet PHY. An RMII one, that also gives the 50 MHz reference
clock, can be connected to the header:

  REF_CLK pin 17    TXD0  pin 16    RXD0   pin 19    MDC  pin 10
  TX_EN   pin 25    TXD1  pin 20    RXD1   pin 22    MDIO pin 9
                    RX_ER pin 21    CRS_DV pin 24

Then add this line to /boot/extlinux/extlinux.conf:

  fdtoverlays /boot/bl808-pine64-ox64-ethernet.dtbo

and get an address with:

  # udhcpc -i eth0

To use both, put the two overlays on the same line, separated by a space.

How to use UART, I2C, SPI, PWM, I2S, PDM, IR and DAC
====================================================

UART0-2, I2C0-3, SPI0-1, PWM, I2S, PDM, the IR receiver and the DAC are
supported but disabled, as their pins depend on what is connected to the header.
Enable them with a device tree overlay that sets the pins too, and add it to the
fdtoverlays line above. The chip selects of SPI must be GPIOs.

For I2S the overlay needs a sound card too, for example a simple-audio-card, and
the driver of the external codec must be enabled in the kernel. The signal of
each pin depends on its number: GPIO0 is the bit clock, GPIO1 the frame clock,
GPIO2 the data input, GPIO3 the data output, and so on every four pins.

PDM records from digital microphones, up to two on the first data line and one
on the second. The overlay needs a simple-audio-card here too, with a
"dmic-codec" as codec. The pins with the PDM function are GPIO0-5, 10, 16-21,
25-27 and 34-39.

The IR receiver needs a demodulator on one of the pins from GPIO9 to GPIO23,
with the "ir-rx" function. NEC and RC5 are enabled in the kernel, and choosing
one in /sys/class/rc/rc0/protocols makes it decode the keys. The raw pulses are
in /dev/lirc0.

The DAC has output A on GPIO11 and output B on GPIO4, that is a pin of the SD
card. They need the "analog" function. The files are in the directory of
/sys/bus/iio/devices whose name file is bl808-dac: write 0 to
out_voltage0_powerdown to enable output A, and a value from 0 to 1023 to
out_voltage0_raw for a voltage from 0.2 V to 1.8 V.

The SPI NOR flash is /dev/mtd0. U-Boot and OpenSBI are at its start.

How to power off
================

The board has no power switch, so "poweroff" puts the chip in hibernation, where
only the RTC keeps running. To wake it up remove and apply the power again, or
set an alarm before powering off, here after one minute:

  # echo +60 > /sys/class/rtc/rtc0/wakealarm
  # poweroff

How to use the ADC
==================

The files are in the directory of /sys/bus/iio/devices whose name file is
bl808-adc. The temperature of the chip in thousandths of degree is (in_temp_raw
+ in_temp_offset) * in_temp_scale, the supply voltage in mV is in_voltage12_raw
* in_voltage12_scale. The external inputs need the "analog" function on their
pins, set by an overlay as above.
