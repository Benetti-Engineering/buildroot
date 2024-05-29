################################################################################
#
# dotnet-runtime-bin
#
################################################################################

DOTNET_RUNTIME_BIN_VERSION = $(DOTNET_VERSION)
DOTNET_RUNTIME_BIN_SITE = $(DOTNET_SITE)/Runtime/$(DOTNET_RUNTIME_BIN_VERSION)
DOTNET_RUNTIME_BIN_SOURCE = dotnet-runtime-$(DOTNET_RUNTIME_BIN_VERSION)-$(DOTNET_RID).tar.gz
DOTNET_RUNTIME_BIN_STRIP_COMPONENTS = 0
DOTNET_RUNTIME_BIN_LICENSE = MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, \
	Zlib, CC0-1.0, Unicode-DFS-2016, Public Domain
DOTNET_RUNTIME_BIN_LICENSE_FILES = LICENSE.txt ThirdPartyNotices.txt
DOTNET_RUNTIME_BIN_PROVIDES = dotnet-runtime

# /usr/share/dotnet is the default install location, where both the
# dotnet host and the application hosts find the runtime. The runtime
# loads its native libraries from its own directory.
#
# libcoreclrtraceptprovider.so is only used for LTTng tracing and the
# runtime doesn't need it: remove it, so that lttng-libust, that it is
# linked against, is not needed.
define DOTNET_RUNTIME_BIN_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/dotnet $(TARGET_DIR)/usr/bin
	cp -a $(@D)/dotnet $(@D)/host $(@D)/shared $(TARGET_DIR)/usr/share/dotnet/
	rm -f $(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_BIN_VERSION)/libcoreclrtraceptprovider.so
	ln -sf ../share/dotnet/dotnet $(TARGET_DIR)/usr/bin/dotnet
endef

$(eval $(generic-package))
