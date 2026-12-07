################################################################################
#
# avalonia hello
#
################################################################################

AVALONIA_HELLO_DEPENDENCIES = host-dotnet-sdk-bin avalonia

# Published for the RID of the target, to get its libSkiaSharp.so
define AVALONIA_HELLO_BUILD_CMDS
	cp $(AVALONIA_HELLO_PKGDIR)/avalonia-hello.csproj \
		$(AVALONIA_HELLO_PKGDIR)/NuGet.config \
		$(AVALONIA_HELLO_PKGDIR)/Program.cs $(@D)/
	cd $(@D) && $(AVALONIA_DOTNET_ENV) \
		DOTNET_CLI_HOME=$(@D)/.dotnet-home \
		NUGET_PACKAGES=$(@D)/.nuget \
		$(HOST_DIR)/bin/dotnet publish -c Release -o $(@D)/publish \
		-r $(DOTNET_RID) --self-contained false \
		--source $(STAGING_DIR)/usr/share/dotnet/nuget \
		-nodeReuse:false
endef

define AVALONIA_HELLO_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/opt/avalonia-hello
	cp -a $(@D)/publish/. $(TARGET_DIR)/opt/avalonia-hello/
endef

$(eval $(generic-package))
