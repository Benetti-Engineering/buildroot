Rongpin RP-RK3128
=================

The RP-RK3128 is a development board from Shenzhen Rongpin Electronic
Technology: the RP3128-C core board (Rockchip RK3128 quad Cortex-A7, RK816
PMIC, DDR3, eMMC) on the RP3128-B carrier board.

This configuration builds mainline U-Boot and Linux. The board device
tree is not in mainline yet: it is added by the patches in
board/rongpin/rp-rk3128/patches/.

Supported: serial console on UART2, eMMC, Gigabit Ethernet (RTL8211E),
USB host (GL850G hub) and OTG, HDMI, Mali-400 MP2 GPU, Hantro video
decoder, AP6212 WiFi (SDIO) and Bluetooth (UART0), audio (headphones,
speaker, microphone, HDMI, headphone detection), HYM8563 RTC, RK816
PMIC and power key, watchdog, power LED, recovery button.

Not supported yet: the MIPI-DSI and LVDS display connectors, the DVP
camera connector.

The debug UART (UART2) shares its pins with the microSD card slot, so the
microSD card slot is not used: the board boots from the eMMC.

Boot flow
=========

Mainline U-Boot has no DDR init for the RK3128. The boot ROM loads
idbloader.img from sector 64 of the eMMC. It holds two stages:
- the Rockchip DDR init blob (rk3128_ddr_300MHz_v2.12.bin, from the
  rockchip-rkbin package), which runs from SRAM and returns to the boot
  ROM;
- U-Boot (u-boot-dtb.bin), which the boot ROM then loads into DRAM.

U-Boot then boots Linux from /boot/extlinux/extlinux.conf on the first
partition.

GPU
===

The Mali-400 MP2 GPU uses the Rockchip Utgard userspace libraries of the
rockchip-mali package with the mali-utgard-driver kernel module, which
replaces the mainline lima driver. Test it on the HDMI output with:

    # glmark2-es2-drm

Audio
=====

The audio codec of the RK3128 and the audio of its HDMI transmitter
have no driver in mainline Linux: they are added by the patches in
board/rongpin/rp-rk3128/patches/linux/. The same I2S controller feeds
both, so the sound card has two devices and plays on one at a time:

    hw:0,0    headphone jack, speaker connector, microphone
    hw:0,1    HDMI

The headphone jack and the speaker connector play at the same time.
Switch each one with:

    # amixer set Headphones off
    # amixer set Speaker off

The headphone jack reports whether something is plugged in:

    # amixer cget name='Headphones Jack'

Test the playback, the microphone and HDMI with:

    # speaker-test -D hw:0,0 -c 2 -t wav
    # arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 5 /tmp/test.wav
    # aplay -D hw:0,0 /tmp/test.wav
    # speaker-test -D hw:0,1 -c 2 -r 48000 -t wav

How to build
============

    $ make rongpin_rp_rk3128_defconfig
    $ make

The build produces output/images/emmc.img.

How to write the eMMC
=====================

The eMMC is written over USB with rkdeveloptool, with the board in
maskrom mode. rkdeveloptool needs a loader for the RK3128, built from
the rockchip-rkbin sources:

    $ cd output/build/rockchip-rkbin-*/
    $ ./tools/boot_merger RKBOOT/RK3128MINIALL.ini

This creates rk3128_loader_v2.12.263.bin.

Connect the micro-USB OTG port to the host, hold the MASKROM button and
power the board up (or press RST). Then:

    $ rkdeveloptool ld
    $ rkdeveloptool db rk3128_loader_v2.12.263.bin
    $ rkdeveloptool wl 0 output/images/emmc.img
    $ rkdeveloptool rd

The board reboots from the eMMC. The console is on the UART2 header
(J21), 115200 8N1.
