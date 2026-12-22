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
- AP6212 Wi-Fi (SDIO) and Bluetooth (UART1)
- HYM8563 RTC (rtc0), IR receiver, user LED (heartbeat)
- fan on PE10, switched on above 55 degrees C
- line out to the speaker amplifier (internal audio codec)
- Mali-G31 GPU
- HDMI output (/dev/fb0)

Wi-Fi and Bluetooth: the Wi-Fi firmware, its CLM blob and the AP6212
NVRAM file come from linux-firmware. The rootfs overlay links the NVRAM
file to brcmfmac43430-sdio.rongpin,pro-t507.txt, the board-specific
name brcmfmac looks for. linux-firmware has no Bluetooth patch file for
this chip: it comes from armbian-firmware (ap6212/bcm43438a1.hcd), linked
to brcm/BCM43430A1.hcd, the name the hci_uart driver looks for.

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

Not supported yet: the AXP853T PMIC in Linux (so CPU and GPU frequency
scaling are off), LVDS, the AC107 microphone codec, the touch panel.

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
