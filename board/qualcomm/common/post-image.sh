#!/bin/sh
#
# Arguments (from BR2_ROOTFS_POST_SCRIPT_ARGS):
#  $2: board directory, containing grub.cfg
#  $3: Device Tree Blob, as installed in BINARIES_DIR
#  $4: Device Tree overlay to boot Linux at EL2 (KVM firmware)
#  $5: sector size of the storage: 4096 for UFS, 512 for eMMC

set -e

BOARD_DIR="${2}"
DTB="${3}"
DTBO_EL2="${4}"
SECTOR_SIZE="${5}"
COMMON_DIR="$(dirname "${0}")"

install -m 0644 -D "${BOARD_DIR}/grub.cfg" \
	"${BINARIES_DIR}/efi-part/EFI/BOOT/grub.cfg"

rm -rf "${BINARIES_DIR}/dtb" "${BINARIES_DIR}/dtb-el2"
install -m 0644 -D "${BINARIES_DIR}/${DTB}" \
	"${BINARIES_DIR}/dtb/combined-dtb.dtb"
mkdir -p "${BINARIES_DIR}/dtb-el2"
"${HOST_DIR}/bin/fdtoverlay" -i "${BINARIES_DIR}/${DTB}" \
	-o "${BINARIES_DIR}/dtb-el2/combined-dtb.dtb" \
	"${BINARIES_DIR}/${DTBO_EL2}"

sed "s/@SECTOR_SIZE@/${SECTOR_SIZE}/" "${COMMON_DIR}/genimage.cfg.in" \
	> "${BINARIES_DIR}/genimage.cfg"

support/scripts/genimage.sh -c "${BINARIES_DIR}/genimage.cfg"
