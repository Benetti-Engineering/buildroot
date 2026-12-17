################################################################################
#
# mali-midgard-driver
#
################################################################################

MALI_MIDGARD_DRIVER_VERSION = b4248fd83f339a7d49f2a0e52a7319cf9cbde408
MALI_MIDGARD_DRIVER_SITE = $(call github,Benetti-Engineering,mali-midgard-driver,$(MALI_MIDGARD_DRIVER_VERSION))
MALI_MIDGARD_DRIVER_LICENSE = GPL-2.0
MALI_MIDGARD_DRIVER_LICENSE_FILES = LICENSE
MALI_MIDGARD_DRIVER_MODULE_SUBDIRS = drivers/gpu/arm/midgard

define MALI_MIDGARD_DRIVER_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_SYNC_FILE)
	$(call KCONFIG_ENABLE_OPT,CONFIG_PM_DEVFREQ)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DEVFREQ_GOV_SIMPLE_ONDEMAND)
	$(call KCONFIG_DISABLE_OPT,CONFIG_DRM_PANFROST)
endef

$(eval $(kernel-module))
$(eval $(generic-package))
