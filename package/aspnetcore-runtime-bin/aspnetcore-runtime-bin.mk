################################################################################
#
# aspnetcore-runtime-bin
#
################################################################################

# Keep in sync with dotnet-runtime-bin and dotnet-runtime-src
ASPNETCORE_RUNTIME_BIN_VERSION = 11.0.0

ifeq ($(BR2_TOOLCHAIN_USES_MUSL),y)
ASPNETCORE_RUNTIME_BIN_LIBC = musl-
endif

ifeq ($(BR2_aarch64),y)
ASPNETCORE_RUNTIME_BIN_ARCH = arm64
else ifeq ($(BR2_arm),y)
ASPNETCORE_RUNTIME_BIN_ARCH = arm
else ifeq ($(BR2_x86_64),y)
ASPNETCORE_RUNTIME_BIN_ARCH = x64
endif

ASPNETCORE_RUNTIME_BIN_SITE = https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/$(ASPNETCORE_RUNTIME_BIN_VERSION)
ASPNETCORE_RUNTIME_BIN_SOURCE = aspnetcore-runtime-$(ASPNETCORE_RUNTIME_BIN_VERSION)-linux-$(ASPNETCORE_RUNTIME_BIN_LIBC)$(ASPNETCORE_RUNTIME_BIN_ARCH).tar.gz
ASPNETCORE_RUNTIME_BIN_STRIP_COMPONENTS = 0
ASPNETCORE_RUNTIME_BIN_LICENSE = MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, \
	Zlib, CC0-1.0, Unicode-DFS-2016, Public Domain
ASPNETCORE_RUNTIME_BIN_LICENSE_FILES = LICENSE.txt ThirdPartyNotices.txt
ASPNETCORE_RUNTIME_BIN_PROVIDES = aspnetcore-runtime

# The tarball also contains the .NET runtime itself, which is installed
# by dotnet-runtime: only install the ASP.NET Core shared framework.
define ASPNETCORE_RUNTIME_BIN_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/dotnet/shared
	cp -a $(@D)/shared/Microsoft.AspNetCore.App \
		$(TARGET_DIR)/usr/share/dotnet/shared/
endef

$(eval $(generic-package))
