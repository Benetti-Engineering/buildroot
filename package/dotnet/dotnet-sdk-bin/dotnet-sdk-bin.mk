################################################################################
#
# dotnet-sdk-bin
#
################################################################################

DOTNET_SDK_BIN_VERSION = $(DOTNET_SDK_VERSION)
DOTNET_SDK_BIN_SITE = $(DOTNET_SITE)/Sdk/$(DOTNET_SDK_BIN_VERSION)
DOTNET_SDK_BIN_SOURCE = dotnet-sdk-$(DOTNET_SDK_BIN_VERSION)-linux-$(if $(filter aarch64,$(HOSTARCH)),arm64,x64).tar.gz
DOTNET_SDK_BIN_STRIP_COMPONENTS = 0
DOTNET_SDK_BIN_LICENSE = MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, \
	Zlib, CC0-1.0, Unicode-DFS-2016, Public Domain
DOTNET_SDK_BIN_LICENSE_FILES = LICENSE.txt ThirdPartyNotices.txt
DOTNET_SDK_BIN_CPE_ID_VENDOR = microsoft
DOTNET_SDK_BIN_CPE_ID_PRODUCT = .net_sdk

# Only a relative symlink is installed in $(HOST_DIR)/bin: the host
# resolves it, and finds the SDK and the runtime next to the real file.
define HOST_DOTNET_SDK_BIN_INSTALL_CMDS
	mkdir -p $(HOST_DIR)/share/dotnet-sdk $(HOST_DIR)/bin
	cp -a $(@D)/dotnet $(@D)/host $(@D)/packs $(@D)/sdk \
		$(@D)/sdk-manifests $(@D)/shared $(@D)/templates \
		$(HOST_DIR)/share/dotnet-sdk/
	ln -sf ../share/dotnet-sdk/dotnet $(HOST_DIR)/bin/dotnet
endef

# The SDK needs to write in the home directory, use NuGet packages from
# a local directory only, and must not depend on the ICU libraries nor
# leave build servers running.
HOST_DOTNET_SDK_BIN_ENV = \
	$(HOST_MAKE_ENV) \
	DOTNET_ROOT=$(HOST_DIR)/share/dotnet-sdk \
	DOTNET_CLI_TELEMETRY_OPTOUT=1 \
	DOTNET_GENERATE_ASPNET_CERTIFICATE=false \
	DOTNET_NOLOGO=1 \
	DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1 \
	MSBUILDDISABLENODEREUSE=1 \
	MSBUILDUSESERVER=0 \
	UseSharedCompilation=false

$(eval $(host-generic-package))
