################################################################################
#
# x5-vpu-firmware
#
################################################################################

X5_VPU_FIRMWARE_VERSION = 0f297df905511c3429567202813359acee26dbb3
X5_VPU_FIRMWARE_SITE = $(call github,D-Robotics,x5-hobot-multimedia,$(X5_VPU_FIRMWARE_VERSION))

# The repository carries an Apache-2.0 LICENSE file, but nothing in it
# states that it covers the prebuilt codec firmware. So, do not assume
# that it can be redistributed.
X5_VPU_FIRMWARE_LICENSE = PROPRIETARY
X5_VPU_FIRMWARE_LICENSE_FILES = LICENSE
X5_VPU_FIRMWARE_REDISTRIBUTE = NO

# The vendor user-space codec library loads it as chagall.bin, the
# kernel driver under the name it expects for the X5.
define X5_VPU_FIRMWARE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/debian/usr/hobot/lib/firmware/libmm/chagall.bin \
		$(TARGET_DIR)/lib/firmware/cnm/wave521cl_x5_codec_fw.bin
endef

$(eval $(generic-package))
