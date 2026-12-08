################################################################################
#
# avalonia
#
################################################################################

# The variables below are shared by the providers, and only used in
# their recipes and download lists, that are expanded after this file
# is parsed.

AVALONIA_NUGET_SITE = https://api.nuget.org/v3-flatcontainer

AVALONIA_HARFBUZZSHARP_VERSION = 8.3.1.3
AVALONIA_SKIASHARP_VERSION = 3.119.4

# Pre-built NuGet packages needed to build an application, as
# name/version, in addition to the ones of Avalonia itself, for all the
# providers. SkiaSharp and HarfBuzzSharp always need the native assets
# for macOS, Windows and WebAssembly, even if they are not used.
AVALONIA_RUNTIME_NUGET_PACKAGES = \
	avalonia.buildservices/12.0.0 \
	harfbuzzsharp/$(AVALONIA_HARFBUZZSHARP_VERSION) \
	harfbuzzsharp.nativeassets.linux/$(AVALONIA_HARFBUZZSHARP_VERSION) \
	harfbuzzsharp.nativeassets.macos/$(AVALONIA_HARFBUZZSHARP_VERSION) \
	harfbuzzsharp.nativeassets.webassembly/$(AVALONIA_HARFBUZZSHARP_VERSION) \
	harfbuzzsharp.nativeassets.win32/$(AVALONIA_HARFBUZZSHARP_VERSION) \
	microcom.runtime/0.11.7 \
	skiasharp/$(AVALONIA_SKIASHARP_VERSION) \
	skiasharp.nativeassets.linux/$(AVALONIA_SKIASHARP_VERSION) \
	skiasharp.nativeassets.macos/$(AVALONIA_SKIASHARP_VERSION) \
	skiasharp.nativeassets.webassembly/$(AVALONIA_SKIASHARP_VERSION) \
	skiasharp.nativeassets.win32/$(AVALONIA_SKIASHARP_VERSION)

# $(1): NuGet packages, as name/version
AVALONIA_NUGET_FILES = $(foreach p,$(1),$(subst /,.,$(p)).nupkg)
AVALONIA_NUGET_URLS = \
	$(foreach p,$(1),$(AVALONIA_NUGET_SITE)/$(p)/$(subst /,.,$(p)).nupkg)

# The license files of the pre-built Skia and HarfBuzz libraries, from
# the SkiaSharp package. $(1): package prefix
define AVALONIA_EXTRACT_SKIASHARP_LICENSES
	unzip -q -o -d $(@D) \
		$($(1)_DL_DIR)/skiasharp.nativeassets.linux.$(AVALONIA_SKIASHARP_VERSION).nupkg \
		LICENSE.txt THIRD-PARTY-NOTICES.txt
endef

# Environment to build the applications: the build telemetry of
# Avalonia (Avalonia.BuildServices) must not try to use the network.
AVALONIA_DOTNET_ENV = \
	$(HOST_DOTNET_SDK_BIN_ENV) \
	AVALONIA_TELEMETRY_OPTOUT=1

# The musl variants of libSkiaSharp.so are built on Alpine Linux, and
# need the C library under its Alpine name.
ifeq ($(BR2_TOOLCHAIN_USES_MUSL),y)
ifeq ($(BR2_aarch64),y)
AVALONIA_MUSL_ARCH = aarch64
else ifeq ($(BR2_arm),y)
AVALONIA_MUSL_ARCH = armv7
else ifeq ($(BR2_x86_64),y)
AVALONIA_MUSL_ARCH = x86_64
else
AVALONIA_MUSL_ARCH = $(BR2_ARCH)
endif
define AVALONIA_INSTALL_MUSL_LIBC_LINK
	ln -sf libc.so $(TARGET_DIR)/lib/libc.musl-$(AVALONIA_MUSL_ARCH).so.1
endef
endif

$(eval $(virtual-package))
