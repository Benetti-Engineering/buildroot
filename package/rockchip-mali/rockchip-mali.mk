################################################################################
#
# rockchip-mali
#
################################################################################

# The libraries that are no longer provided come from the last revision
# that provides them.
ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R14P0)$(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_RXP0)$(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G2P0)$(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G2P0)$(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_R25P0)$(BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610_G6P0),y)
ROCKCHIP_MALI_REV = 968a49083754f4c63ae02c4c54f866cb8c83d661
ROCKCHIP_MALI_OLD_REV = y
else
ROCKCHIP_MALI_REV = 34f626298b0e8f884545365b66bb47678266e8d7
endif

ifeq ($(BR2_aarch64),y)
ROCKCHIP_MALI_ARCH = aarch64
ROCKCHIP_MALI_ARCH_DIR = aarch64-linux-gnu
else
ROCKCHIP_MALI_ARCH = arm
ROCKCHIP_MALI_ARCH_DIR = arm-linux-gnueabihf
endif

# The repository contains all the libraries for all the GPUs, so it is
# huge: only download the selected library. As the files have the same
# name for all the architectures and revisions, the version includes the
# architecture, to get one hash file per revision and architecture, and
# they are downloaded in a directory per version.
ROCKCHIP_MALI_VERSION = $(ROCKCHIP_MALI_REV)-$(ROCKCHIP_MALI_ARCH)
ROCKCHIP_MALI_DL_SUBDIR = rockchip-mali-$(ROCKCHIP_MALI_VERSION)
ROCKCHIP_MALI_RAW_SITE = https://raw.githubusercontent.com/JeffyCN/mirrors/$(ROCKCHIP_MALI_REV)
ROCKCHIP_MALI_SITE = $(ROCKCHIP_MALI_RAW_SITE)/lib/$(ROCKCHIP_MALI_ARCH_DIR)
ROCKCHIP_MALI_SOURCE = libmali-$(ROCKCHIP_MALI_GPU)-$(ROCKCHIP_MALI_PLATFORM).so
ROCKCHIP_MALI_EXTRA_DOWNLOADS = \
	$(ROCKCHIP_MALI_RAW_SITE)/END_USER_LICENCE_AGREEMENT.txt
ROCKCHIP_MALI_LICENSE = Proprietary
ROCKCHIP_MALI_LICENSE_FILES = END_USER_LICENCE_AGREEMENT.txt
ROCKCHIP_MALI_INSTALL_STAGING = YES
ROCKCHIP_MALI_DEPENDENCIES = libdrm mesa3d-headers
ROCKCHIP_MALI_PROVIDES = libegl libgles libgbm

# Library name and GBM API version it provides
ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R14P0),y)
ROCKCHIP_MALI_MIDGARD_DDK = r14p0
else
ROCKCHIP_MALI_MIDGARD_DDK = r18p0
endif

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_400_R1P1),y)
ROCKCHIP_MALI_GPU = utgard-400-r7p0-r1p1
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_400_R3P0),y)
ROCKCHIP_MALI_GPU = utgard-400-r7p0-r3p0
ROCKCHIP_MALI_GBM_VERSION = 10.4.0
# The library is linked with libffi.so and libcrypto.so, although it
# uses none of their symbols.
ROCKCHIP_MALI_DEPENDENCIES += libffi openssl
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_450),y)
ROCKCHIP_MALI_GPU = utgard-450-r7p0
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T76X_R0P0),y)
ROCKCHIP_MALI_GPU = midgard-t76x-$(ROCKCHIP_MALI_MIDGARD_DDK)-r0p0
ROCKCHIP_MALI_GBM_VERSION = 10.4.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T76X_R1P0),y)
ROCKCHIP_MALI_GPU = midgard-t76x-$(ROCKCHIP_MALI_MIDGARD_DDK)-r1p0
ROCKCHIP_MALI_GBM_VERSION = 10.4.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T86X),y)
ROCKCHIP_MALI_GPU = midgard-t86x-$(ROCKCHIP_MALI_MIDGARD_DDK)
ROCKCHIP_MALI_GBM_VERSION = 10.4.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_RXP0),y)
ROCKCHIP_MALI_GPU = bifrost-g31-rxp0
ROCKCHIP_MALI_GBM_VERSION = 10.4.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G2P0),y)
ROCKCHIP_MALI_GPU = bifrost-g31-g2p0
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G24P0),y)
ROCKCHIP_MALI_GPU = bifrost-g31-g24p0
ROCKCHIP_MALI_GBM_VERSION = 21.3.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G24P0),y)
ROCKCHIP_MALI_GPU = bifrost-g52-g24p0
ROCKCHIP_MALI_GBM_VERSION = 21.3.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G13P0),y)
ROCKCHIP_MALI_GPU = bifrost-g52-g13p0
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G2P0),y)
ROCKCHIP_MALI_GPU = bifrost-g52-g2p0
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_R25P0),y)
ROCKCHIP_MALI_GPU = bifrost-g52-r25p0
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G310),y)
ROCKCHIP_MALI_GPU = valhall-g310-g29p1
ROCKCHIP_MALI_GBM_VERSION = 21.3.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610_G24P0),y)
ROCKCHIP_MALI_GPU = valhall-g610-g24p0
ROCKCHIP_MALI_GBM_VERSION = 21.3.0
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610_G6P0),y)
ROCKCHIP_MALI_GPU = valhall-g610-g6p0
ROCKCHIP_MALI_GBM_VERSION = 17.1.0
endif

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610),y)
ROCKCHIP_MALI_EXTRA_DOWNLOADS += \
	$(ROCKCHIP_MALI_RAW_SITE)/firmware/g610/mali_csffw.bin
# mali-valhall-driver looks for the firmware under a name that starts
# with its own release name.
define ROCKCHIP_MALI_INSTALL_FIRMWARE
	$(INSTALL) -D -m 0644 $(@D)/mali_csffw.bin \
		$(TARGET_DIR)/lib/firmware/mali_csffw.bin
	$(if $(BR2_PACKAGE_MALI_VALHALL_DRIVER),
		ln -sf mali_csffw.bin \
			$(TARGET_DIR)/lib/firmware/$(MALI_VALHALL_DRIVER_FIRMWARE))
endef
endif

# In the old revision, the libraries include GBM without saying so, and
# the ones without OpenCL are named differently.
ifeq ($(ROCKCHIP_MALI_OLD_REV),y)
ROCKCHIP_MALI_GBM_SUFFIX =
ROCKCHIP_MALI_NO_OPENCL_PREFIX = $(if $(BR2_PACKAGE_ROCKCHIP_MALI_NO_OPENCL),without-cl-)
else
ROCKCHIP_MALI_GBM_SUFFIX = -gbm
ROCKCHIP_MALI_NO_OPENCL_PREFIX = $(if $(BR2_PACKAGE_ROCKCHIP_MALI_NO_OPENCL),nocl-)
endif

ROCKCHIP_MALI_PKGCONFIG_FILES = egl glesv1_cm glesv2 gbm mali
ROCKCHIP_MALI_LIB_SYMLINKS = \
	libmali.so \
	libEGL.so libEGL.so.1 \
	libGLESv1_CM.so libGLESv1_CM.so.1 \
	libGLESv2.so libGLESv2.so.2 \
	libgbm.so libgbm.so.1

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_WAYLAND),y)
ROCKCHIP_MALI_PLATFORM = $(ROCKCHIP_MALI_NO_OPENCL_PREFIX)wayland$(ROCKCHIP_MALI_GBM_SUFFIX)
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_X11),y)
ROCKCHIP_MALI_PLATFORM = x11$(ROCKCHIP_MALI_GBM_SUFFIX)
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_X11_WAYLAND),y)
ROCKCHIP_MALI_PLATFORM = x11-wayland-gbm
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_DUMMY),y)
ROCKCHIP_MALI_PLATFORM = $(ROCKCHIP_MALI_NO_OPENCL_PREFIX)dummy-gbm
else ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_DUMMY_WAYLAND),y)
ROCKCHIP_MALI_PLATFORM = dummy-wayland-gbm
else
ROCKCHIP_MALI_PLATFORM = gbm
endif

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_WAYLAND)$(BR2_PACKAGE_ROCKCHIP_MALI_X11_WAYLAND)$(BR2_PACKAGE_ROCKCHIP_MALI_DUMMY_WAYLAND),y)
ROCKCHIP_MALI_DEPENDENCIES += wayland
# The library provides its own wayland-egl implementation
ROCKCHIP_MALI_PKGCONFIG_FILES += wayland-egl
ROCKCHIP_MALI_LIB_SYMLINKS += libwayland-egl.so
endif

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_X11)$(BR2_PACKAGE_ROCKCHIP_MALI_X11_WAYLAND),y)
ROCKCHIP_MALI_DEPENDENCIES += libxcb xlib_libX11
ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_UTGARD),y)
ROCKCHIP_MALI_DEPENDENCIES += \
	xlib_libXau xlib_libXdamage xlib_libXdmcp xlib_libXext xlib_libXfixes
endif
else
# Without X11, the EGL headers must not include the X11 ones
ROCKCHIP_MALI_EGL_CFLAGS = -DEGL_NO_X11
endif

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_UTGARD),y)
# The Utgard libraries look for libMali.so
ROCKCHIP_MALI_LIB_SYMLINKS += libMali.so
endif

ROCKCHIP_MALI_PC_VERSION_egl = 7.10
ROCKCHIP_MALI_PC_VERSION_glesv1_cm = 7.10
ROCKCHIP_MALI_PC_VERSION_glesv2 = 7.10
ROCKCHIP_MALI_PC_VERSION_gbm = $(ROCKCHIP_MALI_GBM_VERSION)
ROCKCHIP_MALI_PC_VERSION_wayland-egl = 18.1.0
ROCKCHIP_MALI_PC_VERSION_mali = 1.9.0
ROCKCHIP_MALI_PC_CFLAGS_egl = $(ROCKCHIP_MALI_EGL_CFLAGS)

define ROCKCHIP_MALI_EXTRACT_CMDS
	$(foreach f,$(ROCKCHIP_MALI_SOURCE) $(notdir $(ROCKCHIP_MALI_EXTRA_DOWNLOADS)),\
		cp $(ROCKCHIP_MALI_DL_DIR)/$(f) $(@D)/$(sep))
endef

define ROCKCHIP_MALI_INSTALL_LIBS
	$(INSTALL) -D -m 0755 $(@D)/$(ROCKCHIP_MALI_SOURCE) \
		$(1)/usr/lib/$(ROCKCHIP_MALI_SOURCE)
	$(foreach l,libmali.so.1 $(ROCKCHIP_MALI_LIB_SYMLINKS),\
		ln -sf $(ROCKCHIP_MALI_SOURCE) $(1)/usr/lib/$(l)$(sep))
endef

define ROCKCHIP_MALI_INSTALL_STAGING_CMDS
	$(call ROCKCHIP_MALI_INSTALL_LIBS,$(STAGING_DIR))
	mkdir -p $(STAGING_DIR)/usr/lib/pkgconfig
	$(foreach pc,$(ROCKCHIP_MALI_PKGCONFIG_FILES),\
		sed -e 's%@NAME@%$(pc)%' \
			-e 's%@VERSION@%$(ROCKCHIP_MALI_PC_VERSION_$(pc))%' \
			-e 's%@CFLAGS@%$(ROCKCHIP_MALI_PC_CFLAGS_$(pc))%' \
			$(ROCKCHIP_MALI_PKGDIR)/rockchip-mali.pc.in \
			> $(STAGING_DIR)/usr/lib/pkgconfig/$(pc).pc$(sep))
endef

ifeq ($(BR2_PACKAGE_ROCKCHIP_MALI_VULKAN),y)
define ROCKCHIP_MALI_INSTALL_VULKAN_ICD
	mkdir -p $(TARGET_DIR)/usr/share/vulkan/icd.d
	printf '%s\n' \
		'{' \
		'  "file_format_version" : "1.0.0",' \
		'  "ICD" : {' \
		'    "library_path" : "libmali.so.1",' \
		'    "api_version" : "1.3.276"' \
		'  }' \
		'}' \
		> $(TARGET_DIR)/usr/share/vulkan/icd.d/mali.json
endef
endif

# The libraries allocate the buffers of their window system (GBM
# included) from a DMA-BUF heap, /dev/dma_heap/system-uncached by
# default. This heap only exists in the Rockchip vendor kernel, so with
# other kernels a udev rule makes it a link to the system heap. Without
# udev, set MALI_WSIALLOC_MEMORY_HEAP_NAME=system in the environment.
# The heap has to be built in the kernel: as a module, nothing loads it.
define ROCKCHIP_MALI_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_DMABUF_HEAPS)
	$(call KCONFIG_SET_OPT,CONFIG_DMABUF_HEAPS_SYSTEM,y)
endef

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
define ROCKCHIP_MALI_INSTALL_UDEV_RULES
	$(INSTALL) -D -m 0644 $(ROCKCHIP_MALI_PKGDIR)/50-rockchip-mali.rules \
		$(TARGET_DIR)/usr/lib/udev/rules.d/50-rockchip-mali.rules
endef
endif

define ROCKCHIP_MALI_INSTALL_TARGET_CMDS
	$(call ROCKCHIP_MALI_INSTALL_LIBS,$(TARGET_DIR))
	$(ROCKCHIP_MALI_INSTALL_FIRMWARE)
	$(ROCKCHIP_MALI_INSTALL_VULKAN_ICD)
	$(ROCKCHIP_MALI_INSTALL_UDEV_RULES)
endef

$(eval $(generic-package))
