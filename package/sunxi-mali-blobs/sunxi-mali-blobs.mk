################################################################################
#
# sunxi-mali-blobs
#
################################################################################

# Head of the product-aiot-stable branch
SUNXI_MALI_BLOBS_REV = 144487e873671ba9817005f08c2abd4756dd4241

SUNXI_MALI_BLOBS_GCC_10_2 = gcc-arm-10.2-2020.11-x86_64-aarch64-none-linux-gnu
SUNXI_MALI_BLOBS_GCC_10_3 = gcc-arm-10.3-2021.07-x86_64-aarch64-none-linux-gnu

# Directory of the library in the repository, library file and window
# system it supports
ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_UTGARD_400),y)
ifeq ($(BR2_ARM_EABIHF),y)
SUNXI_MALI_BLOBS_LIB = mali400-hf
SUNXI_MALI_BLOBS_LIB_DIR = mali400/fbdev/arm-linux-gnueabihf/lib
else
SUNXI_MALI_BLOBS_LIB = mali400
SUNXI_MALI_BLOBS_LIB_DIR = mali400/fbdev/arm-linux-gnueabi/lib
endif
SUNXI_MALI_BLOBS_SOURCE = libMali.so
else ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_BIFROST_G31),y)
ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_WAYLAND),y)
SUNXI_MALI_BLOBS_LIB = g31-wayland
SUNXI_MALI_BLOBS_LIB_DIR = mali-g31/$(SUNXI_MALI_BLOBS_GCC_10_3)/wayland/lib64
SUNXI_MALI_BLOBS_SOURCE = libmali.so.0.49.4
else
SUNXI_MALI_BLOBS_LIB = g31-fbdev
SUNXI_MALI_BLOBS_LIB_DIR = mali-g31/$(SUNXI_MALI_BLOBS_GCC_10_3)/fbdev/lib64
SUNXI_MALI_BLOBS_SOURCE = libmali.so.0.20.0
endif
else ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_VALHALL_G57),y)
SUNXI_MALI_BLOBS_SOURCE = libmali.so.0.32.0
ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_WAYLAND),y)
SUNXI_MALI_BLOBS_LIB = g57-wayland
SUNXI_MALI_BLOBS_LIB_DIR = mali-g57/$(SUNXI_MALI_BLOBS_GCC_10_3)/wayland/aarch64-none-linux-gnu/lib64/mali
else ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_GBM),y)
SUNXI_MALI_BLOBS_LIB = g57-gbm
SUNXI_MALI_BLOBS_LIB_DIR = mali-g57/$(SUNXI_MALI_BLOBS_GCC_10_3)/kms/aarch64-none-linux-gnu/lib64/mali
else ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_X11),y)
SUNXI_MALI_BLOBS_LIB = g57-x11
SUNXI_MALI_BLOBS_LIB_DIR = mali-g57/$(SUNXI_MALI_BLOBS_GCC_10_2)/x11/lib
else
SUNXI_MALI_BLOBS_LIB = g57-fbdev
SUNXI_MALI_BLOBS_LIB_DIR = mali-g57/$(SUNXI_MALI_BLOBS_GCC_10_3)/fbdev/aarch64-none-linux-gnu/lib64
endif
endif

# The repository contains all the libraries for all the GPUs and window
# systems, so it is huge: only download the selected library. As
# libraries for different GPUs or window systems have the same name, the
# version includes the library, to get one hash file per library, and
# they are downloaded in a directory per version.
SUNXI_MALI_BLOBS_VERSION = $(SUNXI_MALI_BLOBS_REV)-$(SUNXI_MALI_BLOBS_LIB)
SUNXI_MALI_BLOBS_DL_SUBDIR = sunxi-mali-$(SUNXI_MALI_BLOBS_VERSION)
SUNXI_MALI_BLOBS_RAW_SITE = https://gitlab.com/tina5.0_aiot/product/linux/external/libgpu/-/raw/$(SUNXI_MALI_BLOBS_REV)
SUNXI_MALI_BLOBS_SITE = $(SUNXI_MALI_BLOBS_RAW_SITE)/$(SUNXI_MALI_BLOBS_LIB_DIR)
# The repository has no license file: the libraries are the Arm Mali
# DDK binaries, distributed by Allwinner without a license.
SUNXI_MALI_BLOBS_LICENSE = Proprietary
SUNXI_MALI_BLOBS_REDISTRIBUTE = NO
SUNXI_MALI_BLOBS_INSTALL_STAGING = YES
SUNXI_MALI_BLOBS_DEPENDENCIES = mesa3d-headers
SUNXI_MALI_BLOBS_PROVIDES = libegl libgles

SUNXI_MALI_BLOBS_PKGCONFIG_FILES = egl glesv1_cm glesv2 mali
SUNXI_MALI_BLOBS_LIB_SYMLINKS = \
	libmali.so \
	libEGL.so libEGL.so.1 \
	libGLESv1_CM.so libGLESv1_CM.so.1 \
	libGLESv2.so libGLESv2.so.2

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_UTGARD),y)
# The library has no SONAME: programs are linked against the name of
# the symlink they find, libmali.so, which must also be on the target.
SUNXI_MALI_BLOBS_PC_VERSION_egl = 1.4
SUNXI_MALI_BLOBS_PC_VERSION_glesv2 = 2.0
SUNXI_MALI_BLOBS_PC_VERSION_mali = 8.1
else
# The library SONAME
SUNXI_MALI_BLOBS_LIB_SYMLINKS += libmali.so.0
SUNXI_MALI_BLOBS_PC_VERSION_egl = 7.10
SUNXI_MALI_BLOBS_PC_VERSION_glesv2 = 7.10
SUNXI_MALI_BLOBS_PC_VERSION_mali = $(patsubst libmali.so.0.%,%,$(SUNXI_MALI_BLOBS_SOURCE))
endif
SUNXI_MALI_BLOBS_PC_VERSION_glesv1_cm = $(SUNXI_MALI_BLOBS_PC_VERSION_glesv2)

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_HAS_GBM),y)
SUNXI_MALI_BLOBS_PROVIDES += libgbm
SUNXI_MALI_BLOBS_PKGCONFIG_FILES += gbm
SUNXI_MALI_BLOBS_LIB_SYMLINKS += libgbm.so libgbm.so.1
SUNXI_MALI_BLOBS_PC_VERSION_gbm = 22.2.2

# The libraries allocate the buffers of their window system (GBM
# included) from a DMA-BUF heap, /dev/dma_heap/system. The heap has to
# be built in the kernel: as a module, nothing loads it.
define SUNXI_MALI_BLOBS_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_DMABUF_HEAPS)
	$(call KCONFIG_SET_OPT,CONFIG_DMABUF_HEAPS_SYSTEM,y)
endef
endif

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_FBDEV),y)
# The structure of the native fbdev windows
SUNXI_MALI_BLOBS_EXTRA_DOWNLOADS += \
	$(SUNXI_MALI_BLOBS_RAW_SITE)/mali-g57/include/EGL/fbdev_window.h
define SUNXI_MALI_BLOBS_INSTALL_FBDEV_WINDOW_H
	$(INSTALL) -D -m 0644 $(@D)/fbdev_window.h \
		$(STAGING_DIR)/usr/include/EGL/fbdev_window.h
endef
endif

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_WAYLAND),y)
SUNXI_MALI_BLOBS_DEPENDENCIES += wayland
ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_VALHALL_G57),y)
# This library provides its own wayland-egl implementation, the Mali-G31
# one uses the one of wayland.
SUNXI_MALI_BLOBS_PKGCONFIG_FILES += wayland-egl
SUNXI_MALI_BLOBS_LIB_SYMLINKS += libwayland-egl.so libwayland-egl.so.1
SUNXI_MALI_BLOBS_PC_VERSION_wayland-egl = 18.1.0
endif
endif

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_GBM),y)
SUNXI_MALI_BLOBS_DEPENDENCIES += libdrm
endif

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_X11),y)
SUNXI_MALI_BLOBS_DEPENDENCIES += libdrm libxcb xlib_libX11
else
# Without X11, the EGL headers must not include the X11 ones
SUNXI_MALI_BLOBS_PC_CFLAGS_egl = -DEGL_NO_X11
endif

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_OPENCL),y)
SUNXI_MALI_BLOBS_PROVIDES += libopencl
SUNXI_MALI_BLOBS_LIB_SYMLINKS += libOpenCL.so libOpenCL.so.1
endif

ifeq ($(BR2_PACKAGE_SUNXI_MALI_BLOBS_VULKAN),y)
define SUNXI_MALI_BLOBS_INSTALL_VULKAN_ICD
	mkdir -p $(TARGET_DIR)/usr/share/vulkan/icd.d
	printf '%s\n' \
		'{' \
		'  "file_format_version" : "1.0.0",' \
		'  "ICD" : {' \
		'    "library_path" : "libmali.so.0",' \
		'    "api_version" : "1.2.0"' \
		'  }' \
		'}' \
		> $(TARGET_DIR)/usr/share/vulkan/icd.d/mali.json
endef
endif

define SUNXI_MALI_BLOBS_EXTRACT_CMDS
	$(foreach f,$(SUNXI_MALI_BLOBS_SOURCE) $(notdir $(SUNXI_MALI_BLOBS_EXTRA_DOWNLOADS)),\
		cp $(SUNXI_MALI_BLOBS_DL_DIR)/$(f) $(@D)/$(sep))
endef

define SUNXI_MALI_BLOBS_INSTALL_LIBS
	$(INSTALL) -D -m 0755 $(@D)/$(SUNXI_MALI_BLOBS_SOURCE) \
		$(1)/usr/lib/$(SUNXI_MALI_BLOBS_SOURCE)
	$(foreach l,$(SUNXI_MALI_BLOBS_LIB_SYMLINKS),\
		ln -sf $(SUNXI_MALI_BLOBS_SOURCE) $(1)/usr/lib/$(l)$(sep))
endef

define SUNXI_MALI_BLOBS_INSTALL_STAGING_CMDS
	$(call SUNXI_MALI_BLOBS_INSTALL_LIBS,$(STAGING_DIR))
	$(SUNXI_MALI_BLOBS_INSTALL_FBDEV_WINDOW_H)
	mkdir -p $(STAGING_DIR)/usr/lib/pkgconfig
	$(foreach pc,$(SUNXI_MALI_BLOBS_PKGCONFIG_FILES),\
		sed -e 's%@NAME@%$(pc)%' \
			-e 's%@VERSION@%$(SUNXI_MALI_BLOBS_PC_VERSION_$(pc))%' \
			-e 's%@CFLAGS@%$(SUNXI_MALI_BLOBS_PC_CFLAGS_$(pc))%' \
			$(SUNXI_MALI_BLOBS_PKGDIR)/sunxi-mali-blobs.pc.in \
			> $(STAGING_DIR)/usr/lib/pkgconfig/$(pc).pc$(sep))
endef

define SUNXI_MALI_BLOBS_INSTALL_TARGET_CMDS
	$(call SUNXI_MALI_BLOBS_INSTALL_LIBS,$(TARGET_DIR))
	$(SUNXI_MALI_BLOBS_INSTALL_VULKAN_ICD)
endef

$(eval $(generic-package))
