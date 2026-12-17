#!/bin/sh
#
# Pack the Rockchip DDR init blob and U-Boot into the image the RK3128
# boot ROM loads from sector 64: the boot ROM runs the DDR blob from SRAM,
# which returns to it, and then loads U-Boot into DRAM.

set -e

"${HOST_DIR}/bin/mkimage" -n rk3128 -T rksd \
	-d "${BINARIES_DIR}/rk3128_ddr_300MHz_v2.12.bin:${BINARIES_DIR}/u-boot-dtb.bin" \
	"${BINARIES_DIR}/idbloader.img"
