################################################################################
#
# mali-driver
#
################################################################################

MALI_DRIVER_VERSION = 168c4d1078ceabc27d7663b10a63cd83ffdd2ee8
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
