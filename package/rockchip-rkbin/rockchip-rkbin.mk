################################################################################
#
# rockchip-rkbin
#
################################################################################

ROCKCHIP_RKBIN_VERSION = 3e288fe814e059dd06833495f845cab04ac20a5c
ROCKCHIP_RKBIN_SITE = https://github.com/rockchip-linux/rkbin.git
ROCKCHIP_RKBIN_SITE_METHOD = git
ROCKCHIP_RKBIN_LICENSE = PROPRIETARY
ROCKCHIP_RKBIN_LICENSE_FILES = LICENSE

ROCKCHIP_RKBIN_INSTALL_IMAGES = YES
ROCKCHIP_RKBIN_INSTALL_TARGET = NO

ROCKCHIP_RKBIN_BL31_FILENAME = $(call qstrip,$(BR2_PACKAGE_ROCKCHIP_RKBIN_BL31_FILENAME))
ROCKCHIP_RKBIN_TPL_FILENAME = $(call qstrip,$(BR2_PACKAGE_ROCKCHIP_RKBIN_TPL_FILENAME))
ROCKCHIP_RKBIN_TEE_FILENAME = $(call qstrip,$(BR2_PACKAGE_ROCKCHIP_RKBIN_TEE_FILENAME))
ROCKCHIP_RKBIN_USB_LOADER_INI = $(call qstrip,$(BR2_PACKAGE_ROCKCHIP_RKBIN_USB_LOADER_INI))

ifeq ($(BR2_PACKAGE_ROCKCHIP_RKBIN_USB_LOADER),y)
ifeq ($(BR_BUILDING),y)
ifeq ($(ROCKCHIP_RKBIN_USB_LOADER_INI),)
$(error No USB loader configuration file, check BR2_PACKAGE_ROCKCHIP_RKBIN_USB_LOADER_INI)
endif
endif

ROCKCHIP_RKBIN_DEPENDENCIES += host-rockchip-rkdeveloptool

# rkdeveloptool pack reads config.ini in the current directory
define ROCKCHIP_RKBIN_BUILD_CMDS
	cp $(@D)/$(ROCKCHIP_RKBIN_USB_LOADER_INI) $(@D)/config.ini
	cd $(@D) && $(HOST_DIR)/bin/rkdeveloptool pack
endef

define ROCKCHIP_RKBIN_INSTALL_USB_LOADER
	$(INSTALL) -m 0644 -t $(BINARIES_DIR) $(@D)/*.bin
endef
endif

define ROCKCHIP_RKBIN_INSTALL_IMAGES_CMDS
	$(foreach f, \
		$(ROCKCHIP_RKBIN_BL31_FILENAME) \
		$(ROCKCHIP_RKBIN_TPL_FILENAME) \
		$(ROCKCHIP_RKBIN_TEE_FILENAME) \
		, \
		$(INSTALL) -D -m 0644 -t $(BINARIES_DIR) $(@D)/$(f)
	)
	$(ROCKCHIP_RKBIN_INSTALL_USB_LOADER)
endef

$(eval $(generic-package))
