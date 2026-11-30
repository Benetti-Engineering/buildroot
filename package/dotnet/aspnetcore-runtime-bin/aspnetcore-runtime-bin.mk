################################################################################
#
# aspnetcore-runtime-bin
#
################################################################################

ASPNETCORE_RUNTIME_BIN_VERSION = $(DOTNET_VERSION)
ASPNETCORE_RUNTIME_BIN_SITE = $(DOTNET_SITE)/aspnetcore/Runtime/$(ASPNETCORE_RUNTIME_BIN_VERSION)
ASPNETCORE_RUNTIME_BIN_SOURCE = aspnetcore-runtime-$(ASPNETCORE_RUNTIME_BIN_VERSION)-$(DOTNET_RID).tar.gz
ASPNETCORE_RUNTIME_BIN_STRIP_COMPONENTS = 0
ASPNETCORE_RUNTIME_BIN_LICENSE = MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, \
	Zlib, CC0-1.0, Unicode-DFS-2016, Public Domain
ASPNETCORE_RUNTIME_BIN_LICENSE_FILES = LICENSE.txt ThirdPartyNotices.txt
ASPNETCORE_RUNTIME_BIN_CPE_ID_VENDOR = microsoft
ASPNETCORE_RUNTIME_BIN_CPE_ID_PRODUCT = asp.net_core
ASPNETCORE_RUNTIME_BIN_PROVIDES = aspnetcore-runtime

# The tarball also contains the .NET runtime itself, which is installed
# by dotnet-runtime: only install the ASP.NET Core shared framework.
define ASPNETCORE_RUNTIME_BIN_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/dotnet/shared
	cp -a $(@D)/shared/Microsoft.AspNetCore.App \
		$(TARGET_DIR)/usr/share/dotnet/shared/
endef

$(eval $(generic-package))
