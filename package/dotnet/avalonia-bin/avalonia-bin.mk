################################################################################
#
# avalonia-bin
#
################################################################################

# Keep in sync with avalonia-src
AVALONIA_BIN_VERSION = 12.2.1
AVALONIA_BIN_SITE = $(AVALONIA_NUGET_SITE)/avalonia/$(AVALONIA_BIN_VERSION)
AVALONIA_BIN_SOURCE = avalonia.$(AVALONIA_BIN_VERSION).nupkg
AVALONIA_BIN_LICENSE = MIT, BSD-3-Clause (Skia), Old-MIT (HarfBuzz), \
	OFL-1.1 (Inter font), others
AVALONIA_BIN_LICENSE_FILES = licence.md LICENSE.txt THIRD-PARTY-NOTICES.txt
AVALONIA_BIN_INSTALL_STAGING = YES
AVALONIA_BIN_PROVIDES = avalonia

# The NuGet packages of Avalonia needed to build an application, in
# addition to avalonia itself, as name/version
AVALONIA_BIN_NUGET_PACKAGES = \
	avalonia.fonts.inter/$(AVALONIA_BIN_VERSION) \
	avalonia.harfbuzz/$(AVALONIA_BIN_VERSION) \
	avalonia.linuxframebuffer/$(AVALONIA_BIN_VERSION) \
	avalonia.remote.protocol/$(AVALONIA_BIN_VERSION) \
	avalonia.skia/$(AVALONIA_BIN_VERSION) \
	avalonia.themes.fluent/$(AVALONIA_BIN_VERSION) \
	$(AVALONIA_RUNTIME_NUGET_PACKAGES)

AVALONIA_BIN_EXTRA_DOWNLOADS = \
	$(call AVALONIA_NUGET_URLS,$(AVALONIA_BIN_NUGET_PACKAGES)) \
	https://raw.githubusercontent.com/AvaloniaUI/Avalonia/$(AVALONIA_BIN_VERSION)/licence.md

# The NuGet packages are used as they are, only the license files are
# extracted.
define AVALONIA_BIN_EXTRACT_CMDS
	cp $(AVALONIA_BIN_DL_DIR)/licence.md $(@D)/
	$(call AVALONIA_EXTRACT_SKIASHARP_LICENSES,AVALONIA_BIN)
endef

define AVALONIA_BIN_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/share/dotnet/nuget
	$(foreach f,$(AVALONIA_BIN_SOURCE) \
		$(call AVALONIA_NUGET_FILES,$(AVALONIA_BIN_NUGET_PACKAGES)),\
		$(INSTALL) -m 0644 $(AVALONIA_BIN_DL_DIR)/$(f) \
			$(STAGING_DIR)/usr/share/dotnet/nuget/$(f)
	)
endef

define AVALONIA_BIN_INSTALL_TARGET_CMDS
	$(AVALONIA_INSTALL_MUSL_LIBC_LINK)
endef

$(eval $(generic-package))
