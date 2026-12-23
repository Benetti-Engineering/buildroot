################################################################################
#
# x5-scanout
#
################################################################################

X5_SCANOUT_VERSION = 1
X5_SCANOUT_SOURCE =
X5_SCANOUT_LICENSE = MIT
X5_SCANOUT_DEPENDENCIES = libdrm libegl libgbm libgles

define X5_SCANOUT_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) -Wall -Wextra \
		-I$(STAGING_DIR)/usr/include/libdrm $(TARGET_LDFLAGS) \
		-o $(@D)/x5-scanout $(X5_SCANOUT_PKGDIR)/x5-scanout.c \
		-lEGL -lGLESv2 -lgbm -ldrm
endef

define X5_SCANOUT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/x5-scanout $(TARGET_DIR)/usr/bin/x5-scanout
endef

$(eval $(generic-package))
