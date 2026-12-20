Synaptics Coralboard SL2619
===========================

The Coralboard is a single board computer based on the Synaptics
Astra SL2619 SoC (2x Cortex-A55):

  https://developer.synaptics.com/docs/developer-kits/coralboard

This configuration builds mainline based U-Boot and Linux. Mainline
support of the SL2610 SoC family is at an early stage:

 - U-Boot: serial console, microSD, USB host (mass storage and USB
   Ethernet adapters), USB device (ums), the SPI NOR flash (sf), and
   the SPI and I3C buses of the expansion header
 - Linux: serial console, I2C, GPIO, LEDs, user button, microSD, SDIO
   of the M.2 connector, USB, the SPI NOR flash, the M.2 Bluetooth
   UART, the UARTs, SPI and I3C buses of the expansion header, the
   Mali-G31 GPU (panfrost), the peripheral DMA controller (DMA-250,
   memory-to-memory only for now), the mailbox and hardware spinlocks
   shared with the MCU, and the SoC temperature sensor. The ADC and PWM
   drivers are built in, but not enabled in the device tree of the
   board. The root filesystem is an initramfs embedded in the kernel
   image.

The board has no eMMC.

Boot chain
----------

The boot ROM loads a preboot firmware and a TEE that are only
available as binaries in the Synaptics Astra SDK. They are not built
by Buildroot: the ones already programmed in the SPI NOR flash of the
board (or the ones shipped with the Synaptics usb-tool for USB boot)
are used.

The preboot firmware authenticates U-Boot, which therefore has to be
signed. This is done in post-image.sh with the signing tool and the
development keys of the Synaptics Astra SDK
(host-synaptics-astra-tools).

U-Boot then looks for an extlinux.conf file on the microSD card and
boots the Linux kernel found there.

How to build
------------

  $ make synaptics_coralboard_sl2619_defconfig
  $ make

The following files are generated in output/images/:

  bl.subimg     signed U-Boot
  sdcard.img    microSD card image with the Linux kernel, its device
                tree and extlinux.conf

How to run
----------

Write the microSD card image and insert the card in the board:

  $ sudo dd if=output/images/sdcard.img of=/dev/sdX bs=1M status=progress

The serial console is on the debug UART (115200 8N1).

U-Boot can be loaded over USB with the astra-boot tool, without
modifying the content of the SPI NOR flash:

  $ git clone https://github.com/synaptics-astra/usb-tool.git
  $ cp output/images/bl.subimg usb-tool/astra-usbboot-images/sl2619/
  $ sudo usb-tool/bin/linux/x86_64/astra-boot -b bootloader \
        usb-tool/astra-usbboot-images/sl2619

after resetting the board while holding the USB_BOOT button.
