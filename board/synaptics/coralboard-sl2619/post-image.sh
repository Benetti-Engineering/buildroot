#!/bin/sh
#
# Generate:
#
#  - bl.subimg:  U-Boot, signed with the Synaptics development keys as
#                expected by the preboot firmware
#  - sdcard.img: microSD card image holding the Linux kernel

set -e

BOARD_DIR="$(dirname "$0")"
ASTRA_DIR="${HOST_DIR}/share/synaptics-astra"
TOOLS_DIR="${ASTRA_DIR}/tools"
# The SL2619 is known as "klamath" in the Synaptics Astra SDK
KEYS_DIR="${ASTRA_DIR}/keys/klamath/A0"

# Address U-Boot is loaded at by the preboot firmware
UBOOT_LOAD_ADDR="0x600000"

WORK_DIR="$(mktemp -d -p "${BUILD_DIR}" coralboard-image.XXXXXX)"
trap 'rm -rf "${WORK_DIR}"' EXIT

(
	cd "${WORK_DIR}"
	"${TOOLS_DIR}/in_extras.py" BOOT_LOADER_GENX_V3 extras.bin \
		0x00000000 0x00000000 "${UBOOT_LOAD_ADDR}" "${UBOOT_LOAD_ADDR}"
	"${TOOLS_DIR}/gen_x_secure_image" \
		--chip-name=klamath \
		--chip-rev=A0 \
		--img_type=BOOT_LOADER \
		--key_type=ree \
		--length=0x0 \
		--extras=extras.bin \
		--workdir-security-tools="${TOOLS_DIR}" \
		--workdir-security-keys="${KEYS_DIR}" \
		--tool-version=genx_v3 \
		--in_payload="${BINARIES_DIR}/u-boot.bin" \
		--out_store=bl.subimg
	cp bl.subimg "${BINARIES_DIR}/bl.subimg"
)

install -D -m 0644 "${BOARD_DIR}/extlinux.conf" \
	"${BINARIES_DIR}/extlinux/extlinux.conf"

support/scripts/genimage.sh -c "${BOARD_DIR}/genimage.cfg"
