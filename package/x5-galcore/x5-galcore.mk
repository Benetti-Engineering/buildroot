################################################################################
#
# x5-galcore
#
################################################################################

# Vivante release 6.4.14.9.674707. Keep in sync with x5-gpu-blobs: the
# kernel driver and the user-space libraries must come from the same
# Vivante release.
X5_GALCORE_VERSION = b2edb450c6eaef1c7277885d49f74efb6088b634
X5_GALCORE_SITE = $(call github,D-Robotics,x5-kernel,$(X5_GALCORE_VERSION))
X5_GALCORE_LICENSE = MIT or GPL-2.0+, GPL-2.0 (X5 platform code)
X5_GALCORE_LICENSE_FILES = hal/kernel/inc/gc_hal.h

# The driver is only available as part of the vendor kernel tree, so
# extract nothing but its directory.
X5_GALCORE_SUBDIR_IN_KERNEL = drivers/misc/verisilicon/gc8000l

define X5_GALCORE_EXTRACT_CMDS
	$(call suitable-extractor,$(X5_GALCORE_SOURCE)) \
		$(X5_GALCORE_DL_DIR)/$(X5_GALCORE_SOURCE) | \
		$(TAR) --strip-components=5 -C $(@D) $(TAR_OPTIONS) - \
			x5-kernel-$(X5_GALCORE_VERSION)/$(X5_GALCORE_SUBDIR_IN_KERNEL)
endef

X5_GALCORE_MODULE_MAKE_OPTS = \
	AQROOT=$(@D) \
	HOST=buildroot

# etnaviv matches the same device tree node
define X5_GALCORE_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_CMA)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DMA_CMA)
	$(call KCONFIG_ENABLE_OPT,CONFIG_DRM)
	$(call KCONFIG_DISABLE_OPT,CONFIG_DRM_ETNAVIV)
endef

# The GBM and EGL libraries allocate their buffers through the DRM
# render node, which the driver only creates on request.
define X5_GALCORE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(X5_GALCORE_PKGDIR)/galcore.conf \
		$(TARGET_DIR)/etc/modprobe.d/galcore.conf
endef

$(eval $(kernel-module))
$(eval $(generic-package))
