################################################################################
#
# x5-gpu-blobs
#
################################################################################

# Vivante release 6.4.14.9.674707. Keep in sync with x5-galcore: the
# kernel driver and the user-space libraries must come from the same
# Vivante release.
X5_GPU_BLOBS_VERSION = 0f297df905511c3429567202813359acee26dbb3
X5_GPU_BLOBS_SITE = $(call github,D-Robotics,x5-hobot-multimedia,$(X5_GPU_BLOBS_VERSION))
X5_GPU_BLOBS_HEADERS_VERSION = f625c7fd28a3553f57524c2bc3721a42078af2b7
X5_GPU_BLOBS_HEADERS_SOURCE = x5-gpu-blobs-headers-$(X5_GPU_BLOBS_HEADERS_VERSION).tar.gz
X5_GPU_BLOBS_EXTRA_DOWNLOADS = \
	$(call github,D-Robotics,x5-hobot-multimedia-dev,$(X5_GPU_BLOBS_HEADERS_VERSION))/$(X5_GPU_BLOBS_HEADERS_SOURCE)

# The repository carries an Apache-2.0 LICENSE file, but nothing in it
# states that it covers the prebuilt Vivante libraries, and the Vivante
# headers published along with them are marked as confidential and
# proprietary. So, do not assume that they can be redistributed.
X5_GPU_BLOBS_LICENSE = PROPRIETARY (libraries), Apache-2.0 (EGL headers), MIT (other headers)
X5_GPU_BLOBS_LICENSE_FILES = LICENSE
X5_GPU_BLOBS_REDISTRIBUTE = NO

X5_GPU_BLOBS_INSTALL_STAGING = YES
X5_GPU_BLOBS_DEPENDENCIES = libdrm
X5_GPU_BLOBS_PROVIDES = libegl libgbm libgles

X5_GPU_BLOBS_LIBS = \
	libEGL.so.1.5.0 \
	libGAL.so \
	libGLESv1_CM.so \
	libGLESv2.so.2.0.0 \
	libGLSLC.so \
	libVSC.so \
	libdrm_vivante.so.1.0.0 \
	libgbm.so.1.0.0 \
	libgbm_viv.so

# <link name>:<target>
X5_GPU_BLOBS_SYMLINKS = \
	libEGL.so.1:libEGL.so.1.5.0 \
	libEGL.so:libEGL.so.1 \
	libGLESv2.so.2:libGLESv2.so.2.0.0 \
	libGLESv2.so:libGLESv2.so.2 \
	libgbm.so.1:libgbm.so.1.0.0 \
	libgbm.so:libgbm.so.1

X5_GPU_BLOBS_HEADERS = EGL GLES GLES2 GLES3 KHR gbm.h
X5_GPU_BLOBS_PC_FILES = egl.pc gbm.pc glesv1_cm.pc glesv2.pc

ifeq ($(BR2_PACKAGE_X5_GPU_BLOBS_OPENCL),y)
X5_GPU_BLOBS_PROVIDES += libopencl
X5_GPU_BLOBS_DEPENDENCIES += opencl-headers
X5_GPU_BLOBS_LIBS += libCLC.so libOpenCL.so.3.0.0
X5_GPU_BLOBS_SYMLINKS += \
	libOpenCL.so.1:libOpenCL.so.3.0.0 \
	libOpenCL.so:libOpenCL.so.1
endif

ifneq ($(BR2_PACKAGE_X5_GPU_BLOBS_OPENCL)$(BR2_PACKAGE_X5_GPU_BLOBS_VULKAN),)
X5_GPU_BLOBS_LIBS += libSPIRV_viv.so
endif

# Both the library and its SONAME are named after the Vulkan loader, but
# it has the ICD entry points: rename it so that the loader can use it.
ifeq ($(BR2_PACKAGE_X5_GPU_BLOBS_VULKAN),y)
X5_GPU_BLOBS_DEPENDENCIES += host-patchelf
define X5_GPU_BLOBS_INSTALL_VULKAN
	$(INSTALL) -D -m 0755 $(@D)/debian/usr/hobot/lib/libvulkan.so.1.2.1 \
		$(1)/usr/lib/libvulkan_vivante.so
	$(HOST_DIR)/bin/patchelf --set-soname libvulkan_vivante.so \
		$(1)/usr/lib/libvulkan_vivante.so
	$(INSTALL) -D -m 0644 $(X5_GPU_BLOBS_PKGDIR)/vivante_icd.aarch64.json \
		$(1)/usr/share/vulkan/icd.d/vivante_icd.aarch64.json
endef
endif

define X5_GPU_BLOBS_EXTRACT_HEADERS
	mkdir -p $(@D)/headers
	$(call suitable-extractor,$(X5_GPU_BLOBS_HEADERS_SOURCE)) \
		$(X5_GPU_BLOBS_DL_DIR)/$(X5_GPU_BLOBS_HEADERS_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/headers $(TAR_OPTIONS) -
endef
X5_GPU_BLOBS_POST_EXTRACT_HOOKS += X5_GPU_BLOBS_EXTRACT_HEADERS

define X5_GPU_BLOBS_INSTALL_LIBS
	$(foreach lib,$(X5_GPU_BLOBS_LIBS), \
		$(INSTALL) -D -m 0755 $(@D)/debian/usr/hobot/lib/$(lib) \
			$(1)/usr/lib/$(lib)$(sep))
	$(foreach link,$(X5_GPU_BLOBS_SYMLINKS), \
		ln -sf $(word 2,$(subst :, ,$(link))) \
			$(1)/usr/lib/$(firstword $(subst :, ,$(link)))$(sep))
	$(X5_GPU_BLOBS_INSTALL_VULKAN)
endef

define X5_GPU_BLOBS_INSTALL_STAGING_CMDS
	$(call X5_GPU_BLOBS_INSTALL_LIBS,$(STAGING_DIR))
	mkdir -p $(STAGING_DIR)/usr/include
	$(foreach header,$(X5_GPU_BLOBS_HEADERS), \
		cp -dpfr $(@D)/headers/usr/hobot/include/$(header) \
			$(STAGING_DIR)/usr/include/$(sep))
	$(foreach pc,$(X5_GPU_BLOBS_PC_FILES), \
		$(INSTALL) -D -m 0644 $(X5_GPU_BLOBS_PKGDIR)/$(pc) \
			$(STAGING_DIR)/usr/lib/pkgconfig/$(pc)$(sep))
endef

define X5_GPU_BLOBS_INSTALL_TARGET_CMDS
	$(call X5_GPU_BLOBS_INSTALL_LIBS,$(TARGET_DIR))
endef

$(eval $(generic-package))
