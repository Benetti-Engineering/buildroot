################################################################################
#
# mali-bifrost-driver
#
################################################################################

MALI_BIFROST_DRIVER_VERSION = 00291b7c423b8dd5f9681cd40a26e617e7c2152c
MALI_BIFROST_DRIVER_SITE = $(call github,Benetti-Engineering,mali-bifrost-driver,$(MALI_BIFROST_DRIVER_VERSION))
MALI_BIFROST_DRIVER_LICENSE = GPL-2.0
MALI_BIFROST_DRIVER_LICENSE_FILES = LICENSE
MALI_BIFROST_DRIVER_MODULE_SUBDIRS = drivers/gpu/arm/bifrost

define MALI_BIFROST_DRIVER_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_SYNC_FILE)
	$(call KCONFIG_ENABLE_OPT,CONFIG_PM_DEVFREQ)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DEVFREQ_GOV_SIMPLE_ONDEMAND)
	$(call KCONFIG_ENABLE_OPT,CONFIG_THERMAL)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DEVFREQ_THERMAL)
	$(call KCONFIG_DISABLE_OPT,CONFIG_DRM_PANFROST)
endef

$(eval $(kernel-module))
$(eval $(generic-package))
