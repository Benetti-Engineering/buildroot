################################################################################
#
# avalonia-src
#
################################################################################

# Keep in sync with avalonia-bin
AVALONIA_SRC_VERSION = 12.2.1
AVALONIA_SRC_SITE = $(call github,AvaloniaUI,Avalonia,$(AVALONIA_SRC_VERSION))
AVALONIA_SRC_LICENSE = MIT, BSD-3-Clause (Skia), Old-MIT (HarfBuzz), \
	OFL-1.1 (Inter font), others
AVALONIA_SRC_LICENSE_FILES = licence.md LICENSE.txt THIRD-PARTY-NOTICES.txt
AVALONIA_SRC_INSTALL_STAGING = YES
AVALONIA_SRC_PROVIDES = avalonia
AVALONIA_SRC_DEPENDENCIES = host-dotnet-sdk-bin

# Git submodules, not part of the source archive
AVALONIA_SRC_XAMLX_VERSION = f28a1415b91e1161e78f3caeee4705ba38e4f730
AVALONIA_SRC_XAMLX_SOURCE = XamlX-$(AVALONIA_SRC_XAMLX_VERSION).tar.gz
AVALONIA_SRC_DBUS_VERSION = cada3ecfc153a9efbc8d64f530136d737c1a7eec
AVALONIA_SRC_DBUS_SOURCE = Avalonia.DBus-$(AVALONIA_SRC_DBUS_VERSION).tar.gz

# NuGet packages only needed by the build, as name/version, in addition
# to AVALONIA_RUNTIME_NUGET_PACKAGES. They are all downloaded (and
# checked) by Buildroot, so that the build doesn't need the network. To
# update the list, build without the NuGet.Config override and look at the
# packages in the NUGET_PACKAGES directory.
AVALONIA_SRC_NUGET_PACKAGES = \
	azure.core/1.46.2 \
	azure.core/1.50.0 \
	azure.identity/1.17.1 \
	azure.security.keyvault.certificates/4.8.0 \
	azure.security.keyvault.keys/4.8.0 \
	azure.security.keyvault.secrets/4.8.0 \
	dotnet-ilrepack/2.0.44 \
	glob/1.1.9 \
	humanizer.core/2.14.1 \
	jetbrains.annotations/2025.2.2 \
	matkoch.microsoft.visualstudio.solutionpersistence/1.0.61 \
	microsoft.applicationinsights/2.23.0 \
	microsoft.aspnetcore.app.ref/10.0.16 \
	microsoft.aspnetcore.app.ref/8.0.34 \
	microsoft.bcl.asyncinterfaces/8.0.0 \
	microsoft.bcl.asyncinterfaces/9.0.0 \
	microsoft.build/18.0.2 \
	microsoft.build.framework/15.1.548 \
	microsoft.build.framework/18.0.2 \
	microsoft.build.locator/1.7.8 \
	microsoft.build.tasks.core/18.0.2 \
	microsoft.build.utilities.core/18.0.2 \
	microsoft.codeanalysis.analyzers/3.11.0 \
	microsoft.codeanalysis.common/4.14.0 \
	microsoft.codeanalysis.csharp/4.14.0 \
	microsoft.codeanalysis.visualbasic/4.14.0 \
	microsoft.codeanalysis.workspaces.common/4.14.0 \
	microsoft.extensions.dependencyinjection.abstractions/8.0.2 \
	microsoft.extensions.dependencymodel/10.0.0 \
	microsoft.extensions.logging.abstractions/8.0.3 \
	microsoft.identity.client/4.78.0 \
	microsoft.identity.client.extensions.msal/4.78.0 \
	microsoft.identitymodel.abstractions/8.14.0 \
	microsoft.netcore.app.ref/10.0.16 \
	microsoft.netcore.app.ref/8.0.34 \
	microsoft.netcore.platforms/1.0.1 \
	microsoft.netcore.platforms/1.1.0 \
	microsoft.netcore.targets/1.0.1 \
	microsoft.net.illink.tasks/10.0.16 \
	microsoft.net.illink.tasks/8.0.34 \
	microsoft.net.stringtools/18.0.2 \
	mono.cecil/0.11.6 \
	namotion.reflection/3.4.3 \
	netstandard.library/2.0.3 \
	newtonsoft.json/13.0.3 \
	newtonsoft.json/13.0.4 \
	njsonschema/11.5.2 \
	njsonschema.annotations/11.5.2 \
	njsonschema.newtonsoftjson/11.5.2 \
	nuget.common/7.9.0 \
	nuget.configuration/7.9.0 \
	nuget.frameworks/7.9.0 \
	nuget.packaging/6.12.1 \
	nuget.packaging/7.9.0 \
	nuget.protocol/7.9.0 \
	nuget.versioning/7.9.0 \
	nuke.build/10.1.0 \
	nuke.build.shared/10.1.0 \
	nuke.common/10.1.0 \
	nuke.projectmodel/10.1.0 \
	nuke.solutionmodel/10.1.0 \
	nuke.tooling/10.1.0 \
	nuke.utilities/10.1.0 \
	nuke.utilities.io.compression/10.1.0 \
	nuke.utilities.io.globbing/10.1.0 \
	nuke.utilities.net/10.1.0 \
	nuke.utilities.text.json/10.1.0 \
	nuke.utilities.text.yaml/10.1.0 \
	numerge/1.0.0 \
	octokit/14.0.0 \
	serilog/4.0.0 \
	serilog/4.2.0 \
	serilog/4.3.0 \
	serilog.formatting.compact/3.0.0 \
	serilog.formatting.compact.reader/4.0.0 \
	serilog.sinks.console/6.1.1 \
	serilog.sinks.file/7.0.0 \
	sharpziplib/1.4.2 \
	system.buffers/4.5.1 \
	system.clientmodel/1.8.0 \
	system.codedom/9.0.0 \
	system.collections/4.0.11 \
	system.collections.immutable/9.0.0 \
	system.composition/9.0.0 \
	system.composition.attributedmodel/9.0.0 \
	system.composition.convention/9.0.0 \
	system.composition.hosting/9.0.0 \
	system.composition.runtime/9.0.0 \
	system.composition.typedparts/9.0.0 \
	system.configuration.configurationmanager/9.0.0 \
	system.diagnostics.debug/4.0.11 \
	system.diagnostics.eventlog/9.0.0 \
	system.formats.nrbf/9.0.0 \
	system.globalization/4.0.11 \
	system.io/4.1.0 \
	system.io.pipelines/9.0.0 \
	system.memory/4.5.5 \
	system.memory.data/8.0.1 \
	system.numerics.vectors/4.4.0 \
	system.numerics.vectors/4.5.0 \
	system.numerics.vectors/4.6.1 \
	system.reflection/4.1.0 \
	system.reflection.metadata/9.0.0 \
	system.reflection.metadataloadcontext/9.0.0 \
	system.reflection.primitives/4.0.1 \
	system.resources.extensions/9.0.0 \
	system.runtime/4.1.0 \
	system.runtime.compilerservices.unsafe/4.5.3 \
	system.runtime.compilerservices.unsafe/6.0.0 \
	system.runtime.handles/4.0.1 \
	system.runtime.interopservices/4.1.0 \
	system.security.cryptography.pkcs/10.0.13 \
	system.security.cryptography.pkcs/8.0.1 \
	system.security.cryptography.pkcs/9.0.6 \
	system.security.cryptography.protecteddata/4.5.0 \
	system.security.cryptography.protecteddata/8.0.0 \
	system.security.cryptography.protecteddata/9.0.0 \
	system.security.cryptography.protecteddata/9.0.6 \
	system.security.cryptography.xml/10.0.13 \
	system.text.encoding/4.0.11 \
	system.text.encoding.codepages/7.0.0 \
	system.threading/4.0.11 \
	system.threading.channels/7.0.0 \
	system.threading.tasks/4.0.11 \
	system.threading.tasks.extensions/4.5.4 \
	system.threading.thread/4.0.0 \
	yamldotnet/16.3.0

AVALONIA_SRC_EXTRA_DOWNLOADS = \
	$(call github,kekekeks,XamlX,$(AVALONIA_SRC_XAMLX_VERSION))/$(AVALONIA_SRC_XAMLX_SOURCE) \
	$(call github,AvaloniaUI,Avalonia.DBus,$(AVALONIA_SRC_DBUS_VERSION))/$(AVALONIA_SRC_DBUS_SOURCE) \
	$(call AVALONIA_NUGET_URLS,$(AVALONIA_SRC_NUGET_PACKAGES)) \
	$(call AVALONIA_NUGET_URLS,$(AVALONIA_RUNTIME_NUGET_PACKAGES))

define AVALONIA_SRC_EXTRACT_SUBMODULES
	$(foreach m,XAMLX:XamlX DBUS:Avalonia.DBus,
		mkdir -p $(@D)/external/$(lastword $(subst :, ,$(m)))
		$(call suitable-extractor,$(AVALONIA_SRC_$(firstword $(subst :, ,$(m)))_SOURCE)) \
			$(AVALONIA_SRC_DL_DIR)/$(AVALONIA_SRC_$(firstword $(subst :, ,$(m)))_SOURCE) | \
			$(TAR) --strip-components=1 \
				-C $(@D)/external/$(lastword $(subst :, ,$(m))) $(TAR_OPTIONS) -
	)
	$(call AVALONIA_EXTRACT_SKIASHARP_LICENSES,AVALONIA_SRC)
endef
AVALONIA_SRC_POST_EXTRACT_HOOKS += AVALONIA_SRC_EXTRACT_SUBMODULES

# - use the host .NET SDK, and only the NuGet packages downloaded by
#   Buildroot: restoring any other package fails
# - only merge the Avalonia package, the Windows ones are not built
# - don't download the tools of the build script that are not used
#   (API compatibility and SBOM)
define AVALONIA_SRC_CONFIGURE_CMDS
	$(SED) '/"sdk": {/,/}/s/"version": "[^"]*"/"version": "$(DOTNET_SDK_VERSION)"/' \
		$(@D)/global.json
	cp $(AVALONIA_SRC_PKGDIR)/numerge.json $(@D)/nukebuild/numerge.json
	$(SED) '/<PackageDownload Include="\(CycloneDX\|Microsoft\.DotNet\.ApiCompat\.Tool\|Microsoft\.DotNet\.ApiDiff\.Tool\)"/d' \
		$(@D)/nukebuild/_build.csproj
	rm -rf $(@D)/buildroot-nuget
	mkdir -p $(@D)/buildroot-nuget
	cp $(foreach f,$(call AVALONIA_NUGET_FILES,$(AVALONIA_SRC_NUGET_PACKAGES) \
			$(AVALONIA_RUNTIME_NUGET_PACKAGES)),\
		$(AVALONIA_SRC_DL_DIR)/$(f)) \
		$(@D)/buildroot-nuget/
	printf '%s\n' \
		'<?xml version="1.0" encoding="utf-8"?>' \
		'<configuration>' \
		'<packageSources>' \
		'<clear />' \
		'<add key="buildroot" value="$(@D)/buildroot-nuget" />' \
		'</packageSources>' \
		'</configuration>' \
		> $(@D)/NuGet.Config
endef

AVALONIA_SRC_DOTNET_ENV = \
	$(HOST_DOTNET_SDK_BIN_ENV) \
	AVALONIA_TELEMETRY_OPTOUT=1 \
	DOTNET_CLI_HOME=$(@D)/buildroot-home \
	NUGET_PACKAGES=$(@D)/buildroot-packages

AVALONIA_SRC_DOTNET = \
	cd $(@D) && $(AVALONIA_SRC_DOTNET_ENV) $(HOST_DIR)/bin/dotnet

# - EnableSourceLink, EnableSourceControlManagerQueries: the source is
#   not a Git repository
# - NuGetAudit: needs the network
# - UseAppHost: the native launchers of the tools are not needed
AVALONIA_SRC_DOTNET_OPTS = \
	-maxcpucount:$(PARALLEL_JOBS) \
	-nodeReuse:false \
	-verbosity:minimal \
	-p:EnableSourceControlManagerQueries=false \
	-p:EnableSourceLink=false \
	-p:NuGetAudit=false \
	-p:UseAppHost=false

AVALONIA_SRC_INTERMEDIATE = $(@D)/build-intermediate/nuget

# Projects packed after building the Avalonia package, that builds them,
# and merged in it
AVALONIA_SRC_MERGED_PROJECTS = \
	src/Avalonia.Base/Avalonia.Base.csproj \
	src/Avalonia.Build.Tasks/Avalonia.Build.Tasks.csproj \
	src/Avalonia.Controls/Avalonia.Controls.csproj \
	src/Avalonia.DesignerSupport/Avalonia.DesignerSupport.csproj \
	src/Avalonia.Dialogs/Avalonia.Dialogs.csproj \
	src/Avalonia.Metal/Avalonia.Metal.csproj \
	src/Avalonia.MicroCom/Avalonia.MicroCom.csproj \
	src/Avalonia.OpenGL/Avalonia.OpenGL.csproj \
	src/Avalonia.Vulkan/Avalonia.Vulkan.csproj \
	src/Markup/Avalonia.Markup/Avalonia.Markup.csproj \
	src/Markup/Avalonia.Markup.Xaml/Avalonia.Markup.Xaml.csproj \
	src/tools/Avalonia.Analyzers.CodeFixes.CSharp/Avalonia.Analyzers.CodeFixes.CSharp.csproj \
	src/tools/Avalonia.Analyzers.CSharp/Avalonia.Analyzers.CSharp.csproj \
	src/tools/Avalonia.Analyzers.VisualBasic/Avalonia.Analyzers.VisualBasic.csproj \
	src/tools/Avalonia.Generators/Avalonia.Generators.csproj

# The other packages needed to build an application
AVALONIA_SRC_PROJECTS = \
	src/Avalonia.Fonts.Inter/Avalonia.Fonts.Inter.csproj \
	src/Avalonia.Remote.Protocol/Avalonia.Remote.Protocol.csproj \
	src/Avalonia.Themes.Fluent/Avalonia.Themes.Fluent.csproj \
	src/HarfBuzz/Avalonia.HarfBuzz/Avalonia.HarfBuzz.csproj \
	src/Linux/Avalonia.LinuxFramebuffer/Avalonia.LinuxFramebuffer.csproj \
	src/Skia/Avalonia.Skia/Avalonia.Skia.csproj

# Like the build script of Avalonia (nukebuild), the projects are first
# packed in intermediate packages, then the build script merges them in
# the Avalonia package, merges the dependencies of its MSBuild tasks
# assembly in it, and generates its reference assemblies.
# - the designer host application is built when packing Avalonia, but
#   not restored
# - the merged projects are packed without building them again: packing
#   Avalonia.DesignerSupport alone would also build the web application
#   of the HTML previewer, which needs Bun, and is not used on the
#   target
# - the build script targets an older .NET version
define AVALONIA_SRC_BUILD_CMDS
	rm -rf $(AVALONIA_SRC_INTERMEDIATE) $(@D)/artifacts/nuget
	$(AVALONIA_SRC_DOTNET) restore $(AVALONIA_SRC_DOTNET_OPTS) \
		src/tools/Avalonia.Designer.HostApp/Avalonia.Designer.HostApp.csproj
	$(AVALONIA_SRC_DOTNET) pack -c Release $(AVALONIA_SRC_DOTNET_OPTS) \
		-o $(AVALONIA_SRC_INTERMEDIATE) packages/Avalonia/Avalonia.csproj
	$(foreach p,$(AVALONIA_SRC_MERGED_PROJECTS),
		$(AVALONIA_SRC_DOTNET) pack -c Release $(AVALONIA_SRC_DOTNET_OPTS) \
			--no-build -o $(AVALONIA_SRC_INTERMEDIATE) $(p)
	)
	$(foreach p,$(AVALONIA_SRC_PROJECTS),
		$(AVALONIA_SRC_DOTNET) pack -c Release $(AVALONIA_SRC_DOTNET_OPTS) \
			-o $(AVALONIA_SRC_INTERMEDIATE) $(p)
	)
	$(AVALONIA_SRC_DOTNET) build $(AVALONIA_SRC_DOTNET_OPTS) \
		nukebuild/_build.csproj
	cd $(@D) && $(AVALONIA_SRC_DOTNET_ENV) DOTNET_ROLL_FORWARD=Major \
		$(HOST_DIR)/bin/dotnet nukebuild/bin/Debug/_build.dll \
		CreateNugetPackages --skip --configuration Release \
		--force-nuget-version $(AVALONIA_SRC_VERSION)
endef

define AVALONIA_SRC_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/share/dotnet/nuget
	$(INSTALL) -m 0644 $(@D)/artifacts/nuget/*.nupkg \
		$(STAGING_DIR)/usr/share/dotnet/nuget/
	$(foreach f,$(call AVALONIA_NUGET_FILES,$(AVALONIA_RUNTIME_NUGET_PACKAGES)),\
		$(INSTALL) -m 0644 $(AVALONIA_SRC_DL_DIR)/$(f) \
			$(STAGING_DIR)/usr/share/dotnet/nuget/$(f)
	)
endef

define AVALONIA_SRC_INSTALL_TARGET_CMDS
	$(AVALONIA_INSTALL_MUSL_LIBC_LINK)
endef

$(eval $(generic-package))
