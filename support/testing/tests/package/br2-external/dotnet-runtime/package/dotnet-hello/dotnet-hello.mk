################################################################################
#
# dotnet hello
#
################################################################################

DOTNET_HELLO_DEPENDENCIES = host-dotnet-sdk-bin dotnet-runtime

define DOTNET_HELLO_BUILD_CMDS
	cp $(DOTNET_HELLO_PKGDIR)/dotnet-hello.csproj \
		$(DOTNET_HELLO_PKGDIR)/NuGet.config \
		$(DOTNET_HELLO_PKGDIR)/Program.cs $(@D)/
	cd $(@D) && $(HOST_DOTNET_SDK_BIN_ENV) \
		DOTNET_CLI_HOME=$(@D)/.dotnet-home \
		NUGET_PACKAGES=$(@D)/.nuget \
		$(HOST_DIR)/bin/dotnet publish -c Release -o $(@D)/publish \
		-nodeReuse:false
endef

define DOTNET_HELLO_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/opt/dotnet-hello
	cp -a $(@D)/publish/. $(TARGET_DIR)/opt/dotnet-hello/
endef

$(eval $(generic-package))
