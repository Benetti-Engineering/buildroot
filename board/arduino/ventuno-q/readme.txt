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

It covers the console, eMMC, Ethernet, USB, HDMI, GPU, video codec,
audio, Wi-Fi and Bluetooth. Cameras are not enabled, and AI inference on
the compute DSP needs Qualcomm user space components that are not
packaged in Buildroot; for those, use the Yocto layer:

https://github.com/qualcomm-linux/meta-qcom-arduino

The Qualcomm boot firmware (XBL, UEFI, TrustZone, ...) is not built by
Buildroot: the eMMC must already have it, together with the Qualcomm
Linux partition layout (with the "efi", "dtb_a" and "rootfs"
partitions), for example after flashing once a Qualcomm Linux image for
this board. Do not use images for the IQ-8275 EVK: by default they are
for UFS, with 4096-byte sectors, while the eMMC has 512-byte sectors, and
they carry the board data (CDT) of the EVK. The partition layout is
"qcs8275-monza" in:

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
     the USB-C port to the host, without a hub. The host must see a
     05c6:9008 USB device.

 (2) Flash the images:

  $ qdl --storage emmc prog_firehose_ddr.elf \
        write efi output/images/efi.bin \
        write dtb_a output/images/dtb.bin \
        write rootfs output/images/rootfs.ext4

     If qdl fails, repeat step (1) before trying again: the board does
     not accept a second session. The error "sector size defined in XML
     (4096) different from device sector size (512)" means that the image
     is for UFS.

 (3) Remove the JCTL bridge and power cycle the board.

Boot the board
--------------

The debug console is on the JCTL header: pin 4 is TX, pin 6 RX, pin 1
GND, at 1.8V levels, 115200 8N1. Use the Arduino Bughopper or another
1.8V adapter: a 3.3V or 5V one shows nothing and may damage the board.
There is no console on the USB-C port. Linux uses ttyMSM0.

A login prompt is also started on the HDMI output (tty1), for use with a
USB keyboard. The kernel messages appear there only once the display
driver is loaded.

The Ethernet port gets its address by DHCP. An SSH server is running, but
it refuses root until a password is set with passwd.

The kernel command line is in board/arduino/ventuno-q/grub.cfg; it
mounts the partition labelled "rootfs" as root filesystem.

Microcontroller and GPIOs
-------------------------

The GPIO lines of the SoC are named after the headers and the STM32H5
microcontroller signals: list them with gpioinfo. The microcontroller is
connected to an internal USB port, for example for firmware updates with
dfu-util. For the I2C buses, use the BusyBox commands, like i2cdetect.

Multimedia
----------

The root filesystem has the firmware of the GPU, the DSPs and the video
codec, Mesa (freedreno for OpenGL ES, turnip for Vulkan), and a few test
tools:

  - display and GPU: modetest -M msm, kmscube
  - video codec: v4l2-ctl --list-devices
  - DSPs: cat /sys/class/remoteproc/remoteproc*/state
  - audio, played through the audio DSP: aplay -l

The video codec is disabled by the monaco-el2 overlay, so it is not
available with dtb-el2.bin.

Wi-Fi and Bluetooth
-------------------

The Device Tree describes a QCA2066 Bluetooth controller on the serial
port uart10. Wi-Fi is expected to be the PCIe side of the same chip,
driven by ath11k, so the firmware for both is installed. Use iw and
wpa_supplicant for Wi-Fi, and bluetoothctl for Bluetooth.

No Wi-Fi network is configured by default: add yours to
/etc/wpa_supplicant.conf, open networks included.
