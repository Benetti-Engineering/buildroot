################################################################################
#
# mali-valhall-driver
#
################################################################################

MALI_VALHALL_DRIVER_VERSION = afe88cd6c809f30e7ee1be3e510a318c5b0e5e7b
MALI_VALHALL_DRIVER_SITE = $(call github,Benetti-Engineering,mali-valhall-driver,$(MALI_VALHALL_DRIVER_VERSION))
MALI_VALHALL_DRIVER_LICENSE = GPL-2.0
MALI_VALHALL_DRIVER_LICENSE_FILES = LICENSE
MALI_VALHALL_DRIVER_MODULE_SUBDIRS = drivers/gpu/arm/valhall

# Name of the CSF firmware file the driver loads from /lib/firmware,
# which another package provides
MALI_VALHALL_DRIVER_FIRMWARE = g29p1-11eac0.mali_csffw.bin

define MALI_VALHALL_DRIVER_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_SYNC_FILE)
	$(call KCONFIG_ENABLE_OPT,CONFIG_PM_DEVFREQ)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DEVFREQ_GOV_SIMPLE_ONDEMAND)
	$(call KCONFIG_ENABLE_OPT,CONFIG_THERMAL)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DEVFREQ_THERMAL)
	$(call KCONFIG_DISABLE_OPT,CONFIG_DRM_PANTHOR)
endef

$(eval $(kernel-module))
$(eval $(generic-package))
