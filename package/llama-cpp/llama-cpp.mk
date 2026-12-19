################################################################################
#
# llama.cpp
#
################################################################################

LLAMA_CPP_VERSION = b10702
LLAMA_CPP_SOURCE = $(LLAMA_CPP_VERSION).tar.gz
LLAMA_CPP_SITE = https://github.com/ggml-org/llama.cpp/archive/refs/tags
LLAMA_CPP_LICENSE = MIT
LLAMA_CPP_LICENSE_FILES = LICENSE
LLAMA_CPP_CPE_ID_VENDOR = ggml
LLAMA_CPP_CPE_ID_PRODUCT = llama.cpp
LLAMA_CPP_INSTALL_STAGING = YES
LLAMA_CPP_CONF_OPTS = \
	-DLLAMA_BUILD_TESTS=OFF \
	-DLLAMA_BUILD_EXAMPLES=OFF \
	-DLLAMA_FATAL_WARNINGS=OFF \
	-DLLAMA_USE_PREBUILT_UI=OFF

ifeq ($(BR2_PACKAGE_LIBEXECINFO),y)
LLAMA_CPP_DEPENDENCIES += libexecinfo
LLAMA_CPP_LDFLAGS += -lexecinfo
endif

ifeq ($(BR2_TOOLCHAIN_HAS_LIBATOMIC),y)
LLAMA_CPP_LDFLAGS += -latomic
endif

LLAMA_CPP_CONF_OPTS += \
	-DCMAKE_EXE_LINKER_FLAGS="$(LLAMA_CPP_LDFLAGS)"

ifeq ($(BR2_STATIC_LIBS),y)
LLAMA_CPP_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF \
		       -DCMAKE_POSITION_INDEPENDENT_CODE=ON
endif

ifeq ($(BR2_PACKAGE_LIBCURL),y)
LLAMA_CPP_CONF_OPTS += -DLLAMA_CURL=ON
LLAMA_CPP_DEPENDENCIES += libcurl
else
LLAMA_CPP_CONF_OPTS += -DLLAMA_CURL=OFF
endif

ifeq ($(BR2_PACKAGE_LLAMA_CPP_TOOLS),y)
LLAMA_CPP_CONF_OPTS += \
	-DLLAMA_BUILD_APP=ON \
	-DLLAMA_BUILD_SERVER=ON \
	-DLLAMA_BUILD_TOOLS=ON

# Web UI of llama-server, prebuilt by upstream for each release. When it's
# in tools/ui/dist, the build system embeds it in llama-server.
LLAMA_CPP_LICENSE += , Apache-2.0, BSD-3-Clause, ISC, MIT, Unlicense (web UI)
LLAMA_CPP_UI_SOURCE = llama-$(LLAMA_CPP_VERSION)-ui.tar.gz
LLAMA_CPP_EXTRA_DOWNLOADS = \
	https://github.com/ggml-org/llama.cpp/releases/download/$(LLAMA_CPP_VERSION)/$(LLAMA_CPP_UI_SOURCE)

define LLAMA_CPP_EXTRACT_UI
	mkdir -p $(@D)/tools/ui/dist
	$(call suitable-extractor,$(LLAMA_CPP_UI_SOURCE)) \
		$(LLAMA_CPP_DL_DIR)/$(LLAMA_CPP_UI_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/tools/ui/dist $(TAR_OPTIONS) -
endef
LLAMA_CPP_POST_EXTRACT_HOOKS += LLAMA_CPP_EXTRACT_UI
else
LLAMA_CPP_CONF_OPTS += \
	-DLLAMA_BUILD_APP=OFF \
	-DLLAMA_BUILD_SERVER=OFF \
	-DLLAMA_BUILD_TOOLS=OFF
endif

ifeq ($(BR2_PACKAGE_LLAMA_CPP_VULKAN),y)
LLAMA_CPP_DEPENDENCIES += vulkan-loader
LLAMA_CPP_CONF_OPTS += -DGGML_VULKAN=ON
else
LLAMA_CPP_CONF_OPTS += -DGGML_VULKAN=OFF
endif

ifeq ($(BR2_PACKAGE_OPENBLAS),y)
LLAMA_CPP_DEPENDENCIES += openblas
LLAMA_CPP_CONF_OPTS += -DGGML_BLAS=ON -DGGML_BLAS_VENDOR=OpenBLAS
else
LLAMA_CPP_CONF_OPTS += -DGGML_BLAS=OFF
endif

$(eval $(cmake-package))
