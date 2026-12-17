################################################################################
#
# mali-driver
#
################################################################################

MALI_DRIVER_VERSION = ecf838f4e6a6047ab4c3df1d67d67c3f2a4a79aa
MALI_DRIVER_SITE = $(call github,bootlin,mali-driver,$(MALI_DRIVER_VERSION))
MALI_DRIVER_DEPENDENCIES = linux
MALI_DRIVER_LICENSE = GPL-2.0
MALI_DRIVER_LICENSE_FILES = LICENSE
MALI_DRIVER_MODULE_SUBDIRS = r8p0/drivers/gpu/arm/midgard

# Panfrost drives the same GPUs
define MALI_DRIVER_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_DISABLE_OPT,CONFIG_DRM_PANFROST)
endef

$(eval $(kernel-module))
$(eval $(generic-package))
