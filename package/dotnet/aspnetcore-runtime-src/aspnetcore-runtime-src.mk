################################################################################
#
# aspnetcore-runtime-src
#
################################################################################

ASPNETCORE_RUNTIME_SRC_VERSION = $(DOTNET_VERSION)
ASPNETCORE_RUNTIME_SRC_SITE = $(call github,dotnet,aspnetcore,v$(ASPNETCORE_RUNTIME_SRC_VERSION))
ASPNETCORE_RUNTIME_SRC_LICENSE = MIT, Apache-2.0, BSD-2-Clause, \
	BSD-3-Clause, others
ASPNETCORE_RUNTIME_SRC_LICENSE_FILES = LICENSE.txt THIRD-PARTY-NOTICES.txt
ASPNETCORE_RUNTIME_SRC_CPE_ID_VENDOR = microsoft
ASPNETCORE_RUNTIME_SRC_CPE_ID_PRODUCT = asp.net_core
ASPNETCORE_RUNTIME_SRC_PROVIDES = aspnetcore-runtime
ASPNETCORE_RUNTIME_SRC_DEPENDENCIES = host-dotnet-sdk-bin

# Git submodule, not part of the source archive
ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_VERSION = be938cda59c823ee4a672d45d1d7d642a3f34396
ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_SOURCE = MessagePack-CSharp-$(ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_VERSION).tar.gz
ASPNETCORE_RUNTIME_SRC_EXTRA_DOWNLOADS = \
	$(call github,aspnet,MessagePack-CSharp,$(ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_VERSION))/$(ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_SOURCE)

# NuGet packages needed by the build, as name/version. They are all
# downloaded (and checked) by Buildroot, so that the build doesn't need
# the network. To update the lists, build without NuGet.config override
# and look at the packages and the sources in the .nupkg.metadata files
# of the NUGET_PACKAGES directory.
ASPNETCORE_RUNTIME_SRC_NUGET_PACKAGES = \
	microsoft.bcl.asyncinterfaces/11.0.1 \
	microsoft.bcl.cryptography/11.0.1 \
	microsoft.bcl.hashcode/6.0.0 \
	microsoft.build.framework/17.12.50 \
	microsoft.build.utilities.core/17.12.50 \
	microsoft.codeanalysis.publicapianalyzers/3.3.3 \
	microsoft.extensions.caching.abstractions/11.0.1 \
	microsoft.extensions.caching.memory/11.0.1 \
	microsoft.extensions.configuration/11.0.1 \
	microsoft.extensions.configuration.abstractions/11.0.1 \
	microsoft.extensions.configuration.binder/11.0.1 \
	microsoft.extensions.configuration.commandline/11.0.1 \
	microsoft.extensions.configuration.environmentvariables/11.0.1 \
	microsoft.extensions.configuration.fileextensions/11.0.1 \
	microsoft.extensions.configuration.ini/11.0.1 \
	microsoft.extensions.configuration.json/11.0.1 \
	microsoft.extensions.configuration.usersecrets/11.0.1 \
	microsoft.extensions.configuration.xml/11.0.1 \
	microsoft.extensions.dependencyinjection/11.0.1 \
	microsoft.extensions.dependencyinjection.abstractions/11.0.1 \
	microsoft.extensions.diagnostics/11.0.1 \
	microsoft.extensions.diagnostics.abstractions/11.0.1 \
	microsoft.extensions.fileproviders.abstractions/11.0.1 \
	microsoft.extensions.fileproviders.composite/11.0.1 \
	microsoft.extensions.fileproviders.physical/11.0.1 \
	microsoft.extensions.filesystemglobbing/11.0.1 \
	microsoft.extensions.hosting/11.0.1 \
	microsoft.extensions.hosting.abstractions/11.0.1 \
	microsoft.extensions.http/11.0.1 \
	microsoft.extensions.logging/11.0.1 \
	microsoft.extensions.logging.abstractions/11.0.1 \
	microsoft.extensions.logging.configuration/11.0.1 \
	microsoft.extensions.logging.console/11.0.1 \
	microsoft.extensions.logging.debug/11.0.1 \
	microsoft.extensions.logging.eventlog/11.0.1 \
	microsoft.extensions.logging.eventsource/11.0.1 \
	microsoft.extensions.logging.tracesource/11.0.1 \
	microsoft.extensions.options/11.0.1 \
	microsoft.extensions.options.configurationextensions/11.0.1 \
	microsoft.extensions.options.dataannotations/11.0.1 \
	microsoft.extensions.primitives/11.0.1 \
	microsoft.net.illink.tasks/11.0.1 \
	microsoft.net.stringtools/17.12.50 \
	microsoft.netcore.app.crossgen2.linux-x64/11.0.1 \
	microsoft.netcore.app.ref/10.0.16 \
	microsoft.netcore.app.ref/11.0.1 \
	microsoft.netcore.platforms/1.1.0 \
	microsoft.netframework.referenceassemblies/1.0.3 \
	microsoft.netframework.referenceassemblies.net462/1.0.3 \
	microsoft.win32.registry/5.0.0 \
	microsoft.windows.cswin32/0.3.296 \
	microsoft.windows.sdk.win32docs/0.1.42-alpha \
	microsoft.windows.sdk.win32metadata/63.0.31-preview \
	microsoft.windows.sdk.win32metadata/70.0.11-preview \
	microsoft.windows.wdk.win32metadata/0.13.25-experimental \
	netstandard.library/2.0.3 \
	netstandard.library.ref/2.1.0 \
	system.buffers/4.5.1 \
	system.buffers/4.6.1 \
	system.collections.immutable/10.0.10 \
	system.collections.immutable/8.0.0 \
	system.componentmodel.annotations/5.0.0 \
	system.configuration.configurationmanager/8.0.0 \
	system.diagnostics.diagnosticsource/11.0.1 \
	system.diagnostics.eventlog/11.0.1 \
	system.formats.asn1/11.0.1 \
	system.formats.cbor/11.0.1 \
	system.io.pipelines/11.0.1 \
	system.memory/4.5.4 \
	system.memory/4.5.5 \
	system.memory/4.6.3 \
	system.net.sockets/4.3.0 \
	system.numerics.vectors/4.4.0 \
	system.numerics.vectors/4.6.1 \
	system.reflection.metadata/10.0.10 \
	system.runtime.compilerservices.unsafe/4.5.3 \
	system.runtime.compilerservices.unsafe/6.0.0 \
	system.runtime.compilerservices.unsafe/6.1.2 \
	system.runtime.interopservices.runtimeinformation/4.3.0 \
	system.security.accesscontrol/5.0.0 \
	system.security.accesscontrol/6.0.0 \
	system.security.cryptography.cng/5.0.0 \
	system.security.cryptography.pkcs/11.0.1 \
	system.security.cryptography.protecteddata/8.0.0 \
	system.security.cryptography.xml/11.0.1 \
	system.security.principal.windows/5.0.0 \
	system.text.encoding.codepages/7.0.0 \
	system.text.encoding.codepages/8.0.0 \
	system.text.encodings.web/11.0.1 \
	system.text.json/11.0.1 \
	system.threading.ratelimiting/11.0.1 \
	system.threading.tasks.extensions/4.6.3 \
	system.valuetuple/4.6.2

# The runtime pack of the target. When there is no official one, it is
# the one built by dotnet-runtime-src.
ifeq ($(BR2_PACKAGE_DOTNET_RUNTIME_BIN_ARCH_SUPPORTS),y)
ASPNETCORE_RUNTIME_SRC_NUGET_PACKAGES += \
	microsoft.netcore.app.runtime.$(DOTNET_RID)/$(ASPNETCORE_RUNTIME_SRC_VERSION)
else
ASPNETCORE_RUNTIME_SRC_DEPENDENCIES += dotnet-runtime-src
ASPNETCORE_RUNTIME_SRC_LOCAL_NUGET_PACKAGES = \
	$(STAGING_DIR)/usr/share/dotnet/nuget/Microsoft.NETCore.App.Runtime.$(DOTNET_RID).$(ASPNETCORE_RUNTIME_SRC_VERSION).nupkg
endif

# Packages that are only available from the .NET build feeds
ASPNETCORE_RUNTIME_SRC_NUGET_DOTNET_ENG = \
	microsoft.dotnet.arcade.sdk/11.0.0-beta.26562.103 \
	microsoft.dotnet.build.tasks.installers/11.0.0-beta.26562.103 \
	microsoft.dotnet.build.tasks.templating/11.0.0-beta.26562.103 \
	microsoft.dotnet.sharedframework.sdk/11.0.0-beta.26562.103
ASPNETCORE_RUNTIME_SRC_NUGET_DOTNET_TOOLS = \
	microsoft.codeanalysis.analyzers/5.10.0-1.26365.3 \
	microsoft.codeanalysis.common/5.11.0-1.26420.103 \
	microsoft.codeanalysis.csharp/5.11.0-1.26420.103
ASPNETCORE_RUNTIME_SRC_NUGET_DOTNET11_TRANSPORT = \
	microsoft.internal.runtime.aspnetcore.transport/11.0.1-servicing.26562.103 \
	microsoft.netcore.platforms/11.0.1-servicing.26562.103 \
	optimization.linux-x64.mibc.runtime/1.0.0-prerelease.26527.2

# $(1): feed base URL, $(2): packages, as name/version
ASPNETCORE_RUNTIME_SRC_NUGET_URLS = \
	$(foreach p,$(2),$(1)/$(p)/$(subst /,.,$(p)).nupkg)

ASPNETCORE_RUNTIME_SRC_DNCENG = https://pkgs.dev.azure.com/dnceng/public/_packaging

ASPNETCORE_RUNTIME_SRC_EXTRA_DOWNLOADS += \
	$(call ASPNETCORE_RUNTIME_SRC_NUGET_URLS,https://api.nuget.org/v3-flatcontainer,$(ASPNETCORE_RUNTIME_SRC_NUGET_PACKAGES)) \
	$(foreach f,dotnet-eng dotnet-tools dotnet11-transport,\
		$(call ASPNETCORE_RUNTIME_SRC_NUGET_URLS,$(ASPNETCORE_RUNTIME_SRC_DNCENG)/$(f)/nuget/v3/flat2,$(ASPNETCORE_RUNTIME_SRC_NUGET_$(call UPPERCASE,$(f)))))

define ASPNETCORE_RUNTIME_SRC_EXTRACT_MESSAGEPACK
	mkdir -p $(@D)/src/submodules/MessagePack-CSharp
	$(call suitable-extractor,$(ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_SOURCE)) \
		$(ASPNETCORE_RUNTIME_SRC_DL_DIR)/$(ASPNETCORE_RUNTIME_SRC_MESSAGEPACK_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/src/submodules/MessagePack-CSharp $(TAR_OPTIONS) -
endef
ASPNETCORE_RUNTIME_SRC_POST_EXTRACT_HOOKS += ASPNETCORE_RUNTIME_SRC_EXTRACT_MESSAGEPACK

# Use the host .NET SDK, and only the NuGet packages downloaded by
# Buildroot: restoring any other package fails.
define ASPNETCORE_RUNTIME_SRC_CONFIGURE_CMDS
	$(SED) '/"sdk": {/,/}/s/"version": "[^"]*"/"version": "$(DOTNET_SDK_VERSION)"/' \
		$(@D)/global.json
	rm -rf $(@D)/buildroot-nuget
	mkdir -p $(@D)/buildroot-nuget
	cp $(foreach u,$(filter %.nupkg,$(ASPNETCORE_RUNTIME_SRC_EXTRA_DOWNLOADS)),\
		$(ASPNETCORE_RUNTIME_SRC_DL_DIR)/$(notdir $(u))) \
		$(ASPNETCORE_RUNTIME_SRC_LOCAL_NUGET_PACKAGES) \
		$(@D)/buildroot-nuget/
	printf '%s\n' \
		'<?xml version="1.0" encoding="utf-8"?>' \
		'<configuration>' \
		'<packageSources>' \
		'<clear />' \
		'<add key="buildroot" value="$(@D)/buildroot-nuget" />' \
		'</packageSources>' \
		'</configuration>' \
		> $(@D)/NuGet.config
endef

ASPNETCORE_RUNTIME_SRC_DOTNET_BUILD = \
	cd $(@D) && $(HOST_DOTNET_SDK_BIN_ENV) \
		DOTNET_CLI_HOME=$(@D)/buildroot-home \
		NUGET_PACKAGES=$(@D)/buildroot-packages \
		$(HOST_DIR)/bin/dotnet build

# - BuildNodeJS: the JavaScript files are not part of the shared
#   framework
# - DotNetFinalVersionKind: use the release version, without suffix
# - EnableSourceLink, EnableSourceControlManagerQueries: the source is
#   not a Git repository
# - NuGetAudit: needs the network
ASPNETCORE_RUNTIME_SRC_DOTNET_OPTS = \
	-c Release \
	-maxcpucount:$(PARALLEL_JOBS) \
	-nodeReuse:false \
	-verbosity:minimal \
	-p:BuildNodeJS=false \
	-p:DotNetFinalVersionKind=release \
	-p:EnableSourceControlManagerQueries=false \
	-p:EnableSourceLink=false \
	-p:NuGetAudit=false \
	-p:TargetArchitecture=$(DOTNET_ARCH) \
	-p:TargetOsName=$(DOTNET_OS) \
	-p:UseSharedCompilation=false

# The crossgen2 compiler can only precompile the shared framework for
# the architectures that have official binaries.
ifneq ($(BR2_PACKAGE_DOTNET_RUNTIME_BIN_ARCH_SUPPORTS),y)
ASPNETCORE_RUNTIME_SRC_DOTNET_OPTS += -p:CrossgenOutput=false
endif

# The Directory.Build.* files generated by the first project are used by
# all the other ones.
define ASPNETCORE_RUNTIME_SRC_BUILD_CMDS
	$(ASPNETCORE_RUNTIME_SRC_DOTNET_BUILD) \
		eng/tools/GenerateFiles/GenerateFiles.csproj \
		$(ASPNETCORE_RUNTIME_SRC_DOTNET_OPTS) -t:Restore
	$(ASPNETCORE_RUNTIME_SRC_DOTNET_BUILD) \
		eng/tools/GenerateFiles/GenerateFiles.csproj \
		$(ASPNETCORE_RUNTIME_SRC_DOTNET_OPTS) -t:GenerateDirectoryBuildFiles
	$(ASPNETCORE_RUNTIME_SRC_DOTNET_BUILD) \
		src/Framework/App.Runtime/src/Microsoft.AspNetCore.App.Runtime.sfxproj \
		$(ASPNETCORE_RUNTIME_SRC_DOTNET_OPTS)
endef

define ASPNETCORE_RUNTIME_SRC_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/dotnet/shared
	cp -a $(@D)/artifacts/obj/SharedFx.Layout/Release/$(DOTNET_RID)/shared/Microsoft.AspNetCore.App \
		$(TARGET_DIR)/usr/share/dotnet/shared/
endef

$(eval $(generic-package))
