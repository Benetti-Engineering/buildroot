Rongpin PRO-T507
================

The PRO-T507 is a development board from Shenzhen Rongpin Electronic
Technology, built around the Allwinner T507 (quad Cortex-A53), the
industrial variant of the H616 die.

This configuration builds mainline TF-A, U-Boot and Linux. The board
device tree is not in mainline yet: it is added by the patches in
board/rongpin/pro-t507/patches/. Linux is a snapshot of the master branch
(7.4-rc7 plus later fixes), because the EMAC1 and video engine support is
newer than the last stable release.

HDMI needs the H616 display pipeline, which is not in mainline yet: the
Linux patches 0002 to 0017 are Jernej Skrabec's series for it, taken
from the sun4i-drm-refactor branch of github.com/jernejsk/linux-1 (the
SRAM part of that branch is already in mainline), except 0008, which
fixes its build as a module. 0018 puts the display mixers behind the
IOMMU, without which the display faults as soon as the video engine
enables the IOMMU.

The board is a PRO-T507-C core board (T507, LPDDR4, eMMC, AXP853T
PMIC) on a PRO-T507-B base board. The device tree follows the base
board schematic (PRO-T507-B, 2020-09-10).

Supported:
- serial console on UART0 (PH0/PH1), TTL serial port on UART5 (J412)
- microSD card, eMMC
- gigabit Ethernet (RTL8211F on EMAC0)
- 10/100 Ethernet (IP101GR on EMAC1)
- ADC inputs on J415 and the ADC key SW3
- video decoding engine (cedrus, V4L2 stateless API)
- USB: OTG port, the four ports of the GL850G hub, mini-PCIe modem slot
- AP6236 Wi-Fi (SDIO) and Bluetooth (UART1)
- HYM8563 RTC (rtc0), IR receiver, user LED (heartbeat)
- fan on PE10, switched on above 55 degrees C
- line out to the speaker amplifier (internal audio codec)
- Mali-G31 GPU
- HDMI output (/dev/fb0)

Wi-Fi and Bluetooth: the board has an AMPAK AP6236 module (BCM43436B0,
which brcmfmac and btbcm call 43430b0). Its Wi-Fi firmware, NVRAM and
Bluetooth patch file are AMPAK's AP6236 files from armbian-firmware.
The Raspberry Pi firmware for the same chip doesn't fit this module:
it receives but can't transmit.

GPU: the Arm kbase kernel driver (mali-bifrost-driver, bifrost_kbase.ko)
runs the Mali-G31 with the Allwinner binary user-space library
(sunxi-mali, Bifrost r20p0 for fbdev). It is tested rendering
off-screen (pbuffer); rendering to the HDMI framebuffer (/dev/fb0) is
not tested yet. The binary library needs a glibc toolchain with C++
support.

PMIC: several AXP853T outputs that the board needs are off at power-up.
The U-Boot SPL switches them on, as Rongpin's SDK does: DCDC4 at 0.9V
(VDD-GPU), BLDO1 at 1.8V (VCC-HDMI), BLDO4 at 1.8V (VCC-PE: 5V/3.3V
enable, USB VBUS switches, USB hub reset, I2C2 of the RTC), CLDO2 at 1.8V
(VCC-PG: Wi-Fi and Bluetooth) and CLDO3 at 3.3V (VCC-PI: gigabit
Ethernet). The other outputs keep their power-up settings.

Linux patches 0020 to 0023 add regulator support for the AXP853T at
address 0x36 on R_I2C. Linux keeps the four I/O supplies above on and
uses DCDC2 for the CPUs and DCDC4 for the GPU. Other rails retain their
firmware settings.

The AXP853T interrupt is active low on NMI input 0. The axp20x-pek
input device reports KEY_POWER on press and release. Run evtest, select
axp20x-pek and briefly press the power key. Expect KEY_POWER value 1
followed by value 0. Check /proc/interrupts for the parent interrupt
and the axp20x-pek-dbf and axp20x-pek-dbr counters. The shared IRQ
driver uses the name axp15060. The image leaves short-press policy to
userspace and preserves the PMIC long-press settings.

The H616 CPU frequency driver selects the shared Cortex-A53 operating
points from the SoC speed bin. The Mali devfreq driver starts at 600 MHz
and 900 mV. Its table uses the 420 to 648 MHz points from Rongpin's
T507 Linux SDK (demo2.0 and evb), above the 400 MHz bypass clock used
when changing the GPU PLL. The fan trip remains at 55 degrees C. The CPU
and GPU have passive cooling maps at 70 degrees C.

Check frequency scaling on the serial console after boot:

    dmesg | grep -Ei 'axp853t|speed bin|cpufreq|mali|devfreq'
    cd /sys/devices/system/cpu/cpufreq/policy0
    cat scaling_governor scaling_available_frequencies scaling_cur_freq
    cd /sys/class/devfreq/*1800000.gpu*
    cat governor available_frequencies cur_freq

CPU frequencies are in kHz and GPU frequencies in Hz. Compare idle and
loaded readings and check the regulator voltages in the debugfs
regulator_summary during CPU and GPU load tests.

Not supported yet: LVDS, the AC107 microphone codec, the touch panel.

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
