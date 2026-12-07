################################################################################
#
# avalonia
#
################################################################################

AVALONIA_VERSION = 12.2.1
AVALONIA_SKIASHARP_VERSION = 3.119.4
AVALONIA_HARFBUZZSHARP_VERSION = 8.3.1.3
AVALONIA_NUGET_SITE = https://api.nuget.org/v3-flatcontainer
AVALONIA_SITE = $(AVALONIA_NUGET_SITE)/avalonia/$(AVALONIA_VERSION)
AVALONIA_SOURCE = avalonia.$(AVALONIA_VERSION).nupkg
AVALONIA_LICENSE = MIT, BSD-3-Clause (Skia), Old-MIT (HarfBuzz), \
	OFL-1.1 (Inter font), others
AVALONIA_LICENSE_FILES = licence.md LICENSE.txt THIRD-PARTY-NOTICES.txt
AVALONIA_INSTALL_STAGING = YES

# NuGet packages needed to build an application, as name/version, in
# addition to avalonia itself. SkiaSharp and HarfBuzzSharp always need
# the native assets for macOS, Windows and WebAssembly, even if they are
# not used.
AVALONIA_NUGET_PACKAGES = \
	avalonia.buildservices/12.0.0 \
	avalonia.fonts.inter/$(AVALONIA_VERSION) \
	avalonia.harfbuzz/$(AVALONIA_VERSION) \
	avalonia.linuxframebuffer/$(AVALONIA_VERSION) \
	avalonia.remote.protocol/$(AVALONIA_VERSION) \
	avalonia.skia/$(AVALONIA_VERSION) \
	avalonia.themes.fluent/$(AVALONIA_VERSION) \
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

AVALONIA_NUPKGS = \
	$(AVALONIA_SOURCE) \
	$(foreach p,$(AVALONIA_NUGET_PACKAGES),$(subst /,.,$(p)).nupkg)

AVALONIA_EXTRA_DOWNLOADS = \
	$(foreach p,$(AVALONIA_NUGET_PACKAGES),\
		$(AVALONIA_NUGET_SITE)/$(p)/$(subst /,.,$(p)).nupkg) \
	https://raw.githubusercontent.com/AvaloniaUI/Avalonia/$(AVALONIA_VERSION)/licence.md

# The NuGet packages are used as they are, only the license files are
# extracted.
define AVALONIA_EXTRACT_CMDS
	cp $(AVALONIA_DL_DIR)/licence.md $(@D)/
	unzip -q -o -d $(@D) \
		$(AVALONIA_DL_DIR)/skiasharp.nativeassets.linux.$(AVALONIA_SKIASHARP_VERSION).nupkg \
		LICENSE.txt THIRD-PARTY-NOTICES.txt
endef

# Environment to build the applications: the build telemetry of
# Avalonia (Avalonia.BuildServices) must not try to use the network.
AVALONIA_DOTNET_ENV = \
	$(HOST_DOTNET_SDK_BIN_ENV) \
	AVALONIA_TELEMETRY_OPTOUT=1

define AVALONIA_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/share/dotnet/nuget
	$(foreach f,$(AVALONIA_NUPKGS),\
		$(INSTALL) -m 0644 $(AVALONIA_DL_DIR)/$(f) \
			$(STAGING_DIR)/usr/share/dotnet/nuget/$(f)
	)
endef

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
define AVALONIA_INSTALL_TARGET_CMDS
	ln -sf libc.so $(TARGET_DIR)/lib/libc.musl-$(AVALONIA_MUSL_ARCH).so.1
endef
endif

$(eval $(generic-package))
