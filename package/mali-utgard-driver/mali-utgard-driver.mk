################################################################################
#
# mali-utgard-driver
#
################################################################################

MALI_UTGARD_DRIVER_VERSION = 363d98ba3bbd3d5151b7cb2591686345f56ca133
MALI_UTGARD_DRIVER_SITE = $(call github,Benetti-Engineering,mali-utgard-driver,$(MALI_UTGARD_DRIVER_VERSION))
MALI_UTGARD_DRIVER_LICENSE = GPL-2.0
MALI_UTGARD_DRIVER_LICENSE_FILES = LICENSE
MALI_UTGARD_DRIVER_MODULE_SUBDIRS = drivers/gpu/arm/mali400/mali

# The GPU clocks and supply are only enabled by the devfreq code
define MALI_UTGARD_DRIVER_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_SYNC_FILE)
	$(call KCONFIG_ENABLE_OPT,CONFIG_PM_DEVFREQ)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DEVFREQ_GOV_SIMPLE_ONDEMAND)
	$(call KCONFIG_DISABLE_OPT,CONFIG_DRM_LIMA)
endef

$(eval $(kernel-module))
$(eval $(generic-package))
