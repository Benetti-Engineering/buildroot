################################################################################
#
# aspnetcore hello
#
################################################################################

ASPNETCORE_HELLO_DEPENDENCIES = host-dotnet-sdk-bin aspnetcore-runtime

define ASPNETCORE_HELLO_BUILD_CMDS
	cp $(ASPNETCORE_HELLO_PKGDIR)/aspnetcore-hello.csproj \
		$(ASPNETCORE_HELLO_PKGDIR)/NuGet.config \
		$(ASPNETCORE_HELLO_PKGDIR)/Program.cs $(@D)/
	cd $(@D) && $(HOST_DOTNET_SDK_BIN_ENV) \
		DOTNET_CLI_HOME=$(@D)/.dotnet-home \
		NUGET_PACKAGES=$(@D)/.nuget \
		$(HOST_DIR)/bin/dotnet publish -c Release -o $(@D)/publish \
		-nodeReuse:false
endef

define ASPNETCORE_HELLO_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/opt/aspnetcore-hello
	cp -a $(@D)/publish/. $(TARGET_DIR)/opt/aspnetcore-hello/
endef

$(eval $(generic-package))
