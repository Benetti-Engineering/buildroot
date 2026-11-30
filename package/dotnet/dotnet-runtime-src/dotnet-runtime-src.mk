################################################################################
#
# dotnet-runtime-src
#
################################################################################

DOTNET_RUNTIME_SRC_VERSION = $(DOTNET_VERSION)
DOTNET_RUNTIME_SRC_SITE = $(call github,dotnet,runtime,v$(DOTNET_RUNTIME_SRC_VERSION))
DOTNET_RUNTIME_SRC_LICENSE = MIT
DOTNET_RUNTIME_SRC_DL_SUBDIR = dotnet-runtime
DOTNET_RUNTIME_SRC_LICENSE_FILES = LICENSE.TXT THIRD-PARTY-NOTICES.TXT
DOTNET_RUNTIME_SRC_CPE_ID_VENDOR = microsoft
DOTNET_RUNTIME_SRC_CPE_ID_PRODUCT = .net
DOTNET_RUNTIME_SRC_PROVIDES = dotnet-runtime
# lttng-libust is needed to build the runtime, even when its LTTng
# tracing provider is not installed: the LTTng support can't be disabled
# in the native code only, because the managed libraries use it.
DOTNET_RUNTIME_SRC_DEPENDENCIES = \
	$(BR2_CMAKE_HOST_DEPENDENCY) \
	host-python3 \
	icu \
	libkrb5 \
	lttng-libust \
	openssl

ifeq ($(BR2_PACKAGE_DOTNET_RUNTIME_BIN_ARCH_SUPPORTS),y)

# Only the native parts of the runtime (CoreCLR, the native libraries
# and the hosts) are built from source, with CMake. The managed
# libraries are built from C# with MSBuild, which needs a .NET SDK, so
# they are taken from the official runtime tarball of the target
# architecture and C library (they are precompiled for it), built from
# the same sources. It is the tarball of dotnet-runtime-bin, so the
# download directory is shared with it.
DOTNET_RUNTIME_SRC_MANAGED_SOURCE = \
	dotnet-runtime-$(DOTNET_RUNTIME_SRC_VERSION)-$(DOTNET_RID).tar.gz
DOTNET_RUNTIME_SRC_EXTRA_DOWNLOADS = \
	$(DOTNET_SITE)/Runtime/$(DOTNET_RUNTIME_SRC_VERSION)/$(DOTNET_RUNTIME_SRC_MANAGED_SOURCE)

else # BR2_PACKAGE_DOTNET_RUNTIME_BIN_ARCH_SUPPORTS

# There is no official runtime tarball for this architecture, so the
# managed libraries are also built from source, with the host .NET SDK.
DOTNET_RUNTIME_SRC_MANAGED_FROM_SOURCE = YES
DOTNET_RUNTIME_SRC_DEPENDENCIES += host-dotnet-sdk-bin

# The build ID of the official binaries of this version, to get the
# same file versions.
DOTNET_RUNTIME_SRC_BUILD_ID = 20261030.18

# NuGet packages needed to build the managed libraries, as name/version.
# They are all downloaded (and checked) by Buildroot, so that the build
# doesn't need the network. To update the lists, build without
# NuGet.config override and look at the packages and the sources in the
# .nupkg.metadata files of the NUGET_PACKAGES directory.
DOTNET_RUNTIME_SRC_NUGET_PACKAGES = \
	humanizer.core/2.14.1 \
	humanizer.core/2.2.0 \
	microsoft.aspnetcore.app.ref/10.0.15 \
	microsoft.bcl.asyncinterfaces/10.0.0 \
	microsoft.bcl.asyncinterfaces/5.0.0 \
	microsoft.bcl.asyncinterfaces/6.0.0 \
	microsoft.bcl.asyncinterfaces/9.0.0 \
	microsoft.bcl.memory/10.0.0 \
	microsoft.build.framework/17.11.48 \
	microsoft.build.notargets/3.7.0 \
	microsoft.build.traversal/3.4.0 \
	microsoft.build.utilities.core/17.11.48 \
	microsoft.build/17.11.48 \
	microsoft.codeanalysis.common/3.11.0 \
	microsoft.codeanalysis.common/4.0.1 \
	microsoft.codeanalysis.common/4.4.0 \
	microsoft.codeanalysis.csharp.workspaces/3.11.0 \
	microsoft.codeanalysis.csharp.workspaces/4.0.1 \
	microsoft.codeanalysis.csharp.workspaces/4.4.0 \
	microsoft.codeanalysis.csharp/3.11.0 \
	microsoft.codeanalysis.csharp/4.0.1 \
	microsoft.codeanalysis.csharp/4.4.0 \
	microsoft.codeanalysis.workspaces.common/3.11.0 \
	microsoft.codeanalysis.workspaces.common/4.0.1 \
	microsoft.codeanalysis.workspaces.common/4.4.0 \
	microsoft.extensions.caching.abstractions/10.0.0 \
	microsoft.extensions.configuration.abstractions/10.0.0 \
	microsoft.extensions.dependencyinjection.abstractions/10.0.0 \
	microsoft.extensions.diagnostics.abstractions/10.0.0 \
	microsoft.extensions.fileproviders.abstractions/10.0.0 \
	microsoft.extensions.hosting.abstractions/10.0.0 \
	microsoft.extensions.logging.abstractions/10.0.0 \
	microsoft.extensions.options/10.0.0 \
	microsoft.extensions.primitives/10.0.0 \
	microsoft.net.illink.tasks/10.0.0 \
	microsoft.net.illink.tasks/11.0.0 \
	microsoft.netcore.app.ref/10.0.15 \
	microsoft.netcore.platforms/1.1.0 \
	microsoft.netframework.referenceassemblies.net462/1.0.3 \
	microsoft.netframework.referenceassemblies.net472/1.0.3 \
	microsoft.netframework.referenceassemblies/1.0.3 \
	netstandard.library.ref/2.1.0 \
	netstandard.library/2.0.3 \
	staticcs/0.2.0 \
	stylecop.analyzers.unstable/1.2.0.556 \
	stylecop.analyzers/1.2.0-beta.556 \
	system.buffers/4.5.1 \
	system.buffers/4.6.0 \
	system.buffers/4.6.1 \
	system.collections.immutable/10.0.0 \
	system.collections.immutable/5.0.0 \
	system.collections.immutable/6.0.0 \
	system.collections.immutable/8.0.0 \
	system.collections.immutable/9.0.0 \
	system.componentmodel.annotations/5.0.0 \
	system.composition.attributedmodel/1.0.31 \
	system.composition.attributedmodel/6.0.0 \
	system.composition.attributedmodel/9.0.0 \
	system.composition.convention/1.0.31 \
	system.composition.convention/6.0.0 \
	system.composition.convention/9.0.0 \
	system.composition.hosting/1.0.31 \
	system.composition.hosting/6.0.0 \
	system.composition.hosting/9.0.0 \
	system.composition.runtime/1.0.31 \
	system.composition.runtime/6.0.0 \
	system.composition.runtime/9.0.0 \
	system.composition.typedparts/1.0.31 \
	system.composition.typedparts/6.0.0 \
	system.composition.typedparts/9.0.0 \
	system.composition/1.0.31 \
	system.composition/6.0.0 \
	system.composition/9.0.0 \
	system.diagnostics.diagnosticsource/10.0.0 \
	system.formats.asn1/10.0.0 \
	system.io.pipelines/10.0.0 \
	system.io.pipelines/5.0.1 \
	system.io.pipelines/6.0.3 \
	system.io.pipelines/9.0.0 \
	system.linq.asyncenumerable/10.0.0 \
	system.memory/4.5.4 \
	system.memory/4.5.5 \
	system.memory/4.6.0 \
	system.memory/4.6.3 \
	system.net.http.json/10.0.0 \
	system.net.serversentevents/10.0.0 \
	system.numerics.vectors/4.4.0 \
	system.numerics.vectors/4.5.0 \
	system.numerics.vectors/4.6.0 \
	system.numerics.vectors/4.6.1 \
	system.objectmodel/4.3.0 \
	system.reflection.metadata/10.0.0 \
	system.reflection.metadata/5.0.0 \
	system.reflection.metadata/8.0.0 \
	system.reflection.metadata/9.0.0 \
	system.reflection.metadataloadcontext/8.0.0 \
	system.runtime.compilerservices.unsafe/4.5.2 \
	system.runtime.compilerservices.unsafe/4.5.3 \
	system.runtime.compilerservices.unsafe/5.0.0 \
	system.runtime.compilerservices.unsafe/6.0.0 \
	system.runtime.compilerservices.unsafe/6.1.0 \
	system.runtime.compilerservices.unsafe/6.1.2 \
	system.runtime.serialization.formatters/10.0.0 \
	system.security.accesscontrol/6.0.0 \
	system.security.principal.windows/5.0.0 \
	system.text.encoding.codepages/10.0.0 \
	system.text.encoding.codepages/4.5.1 \
	system.text.encoding.codepages/6.0.0 \
	system.text.encoding.codepages/8.0.0 \
	system.text.encodings.web/10.0.0 \
	system.text.json/10.0.0 \
	system.threading.accesscontrol/10.0.0 \
	system.threading.channels/10.0.0 \
	system.threading.channels/8.0.0 \
	system.threading.tasks.dataflow/10.0.0 \
	system.threading.tasks.extensions/4.5.4 \
	system.threading.tasks.extensions/4.6.0 \
	system.threading.tasks.extensions/4.6.3 \
	system.valuetuple/4.6.2

# Packages that are only available from the .NET build feeds
DOTNET_RUNTIME_SRC_NUGET_DOTNET_ENG = \
	microsoft.dotnet.arcade.sdk/11.0.0-beta.26465.108 \
	microsoft.dotnet.build.tasks.filecatalog/11.0.0-beta.26465.108 \
	microsoft.dotnet.build.tasks.installers/11.0.0-beta.26465.108 \
	microsoft.dotnet.build.tasks.packaging/11.0.0-beta.26465.108 \
	microsoft.dotnet.build.tasks.targetframework/11.0.0-beta.26465.108 \
	microsoft.dotnet.build.tasks.templating/11.0.0-beta.26465.108 \
	microsoft.dotnet.codeanalysis/11.0.0-beta.26465.108 \
	microsoft.dotnet.genapi/11.0.0-beta.26465.108 \
	microsoft.dotnet.genfacades/11.0.0-beta.26465.108 \
	microsoft.dotnet.sharedframework.sdk/11.0.0-beta.26465.108 \
	microsoft.dotnet.xlifftasks/11.0.0-beta.26465.108 \
	microsoft.wix/6.0.3-dotnet.6 \
	microsoft.wixtoolset.bal.wixext/6.0.3-dotnet.6 \
	microsoft.wixtoolset.dependency.wixext/6.0.3-dotnet.6 \
	microsoft.wixtoolset.heat/6.0.3-dotnet.6 \
	microsoft.wixtoolset.ui.wixext/6.0.3-dotnet.6 \
	microsoft.wixtoolset.util.wixext/6.0.3-dotnet.6
DOTNET_RUNTIME_SRC_NUGET_DOTNET_LIBRARIES_TRANSPORT = \
	microsoft.private.intellisense/10.0.0-preview-20251006.1
DOTNET_RUNTIME_SRC_NUGET_DOTNET_TOOLS = \
	microsoft.codeanalysis.analyzers/5.12.0-1.26465.108 \
	microsoft.codeanalysis.bannedapianalyzers/5.12.0-1.26465.108 \
	microsoft.codeanalysis.common/5.0.0-2.26070.104 \
	microsoft.codeanalysis.csharp.codestyle/5.0.0-2.26070.104 \
	microsoft.codeanalysis.csharp.workspaces/5.0.0-2.26070.104 \
	microsoft.codeanalysis.csharp/5.0.0-2.26070.104 \
	microsoft.codeanalysis.visualbasic.workspaces/5.0.0-2.26070.104 \
	microsoft.codeanalysis.visualbasic/5.0.0-2.26070.104 \
	microsoft.codeanalysis.workspaces.common/5.0.0-2.26070.104 \
	microsoft.codeanalysis/5.0.0-2.26070.104 \
	microsoft.net.compilers.toolset/5.12.0-1.26465.108
DOTNET_RUNTIME_SRC_NUGET_DOTNET11 = \
	microsoft.codeanalysis.netanalyzers/11.0.100-rc.2.26465.108 \
	microsoft.diasymreader.native/18.9.0-beta1.26405.2 \
	microsoft.dotnet.apicompat.task/11.0.100-rc.2.26465.108
DOTNET_RUNTIME_SRC_NUGET_DOTNET11_TRANSPORT = \
	microsoft.dotnet.cecil/0.11.5-preview.26465.108 \
	optimization.linux-x64.mibc.runtime/1.0.0-prerelease.26502.1

# $(1): feed base URL, $(2): packages, as name/version
DOTNET_RUNTIME_SRC_NUGET_URLS = \
	$(foreach p,$(2),$(1)/$(p)/$(subst /,.,$(p)).nupkg)

DOTNET_RUNTIME_SRC_DNCENG = https://pkgs.dev.azure.com/dnceng/public/_packaging

DOTNET_RUNTIME_SRC_EXTRA_DOWNLOADS = \
	$(call DOTNET_RUNTIME_SRC_NUGET_URLS,https://api.nuget.org/v3-flatcontainer,$(DOTNET_RUNTIME_SRC_NUGET_PACKAGES)) \
	$(foreach f,dotnet-eng dotnet-libraries-transport dotnet-tools dotnet11 dotnet11-transport,\
		$(call DOTNET_RUNTIME_SRC_NUGET_URLS,$(DOTNET_RUNTIME_SRC_DNCENG)/$(f)/nuget/v3/flat2,$(DOTNET_RUNTIME_SRC_NUGET_$(call UPPERCASE,$(f)))))

endif # BR2_PACKAGE_DOTNET_RUNTIME_BIN_ARCH_SUPPORTS

# The tools are looked up from the compiler target tuple, that the
# Buildroot toolchain file doesn't set. tryrun.cmake provides the
# results of the checks that can't be run when cross-compiling.
DOTNET_RUNTIME_SRC_CMAKE_ENV = \
	PATH=$(BR_PATH) \
	CLR_AR="$(TARGET_AR)" \
	CLR_NM="$(TARGET_NM)" \
	CLR_RANLIB="$(TARGET_RANLIB)" \
	CLR_STRINGS="$(TARGET_CROSS)strings" \
	CLR_OBJDUMP="$(TARGET_OBJDUMP)" \
	CLR_READELF="$(TARGET_READELF)" \
	CLR_OBJCOPY="$(TARGET_OBJCOPY)" \
	TARGET_BUILD_ARCH=$(DOTNET_ARCH) \
	ROOTFS_DIR=$(STAGING_DIR)

# The hosts report and use the OS part of the RID as their own RID (the
# fallback OS), like the dotnet/runtime build scripts do.
DOTNET_RUNTIME_SRC_CMAKE_OPTS = \
	-C $(@D)/eng/native/tryrun.cmake \
	-DCMAKE_TOOLCHAIN_FILE=$(HOST_DIR)/share/buildroot/toolchainfile.cmake \
	-DCMAKE_COLOR_MAKEFILE=OFF \
	-DCLR_CMAKE_PGO_INSTRUMENT=0 \
	-DCLR_CMAKE_PGO_OPTIMIZE=0 \
	-DFEATURE_DISTRO_AGNOSTIC_SSL=0 \
	-DCLI_CMAKE_PKG_RID=$(DOTNET_RID) \
	-DCLI_CMAKE_FALLBACK_OS=$(DOTNET_OS) \
	-DCLI_CMAKE_COMMIT_HASH=N/A

ifeq ($(BR2_arm),y)
# CLR_ARM_FPU_CAPABILITY is 0x7 with 32 double-precision registers,
# 0x3 with only 16 of them.
ifeq ($(BR2_ARM_FPU_VFPV3D16)$(BR2_ARM_FPU_VFPV4D16),y)
DOTNET_RUNTIME_SRC_CMAKE_OPTS += -DCLR_ARM_FPU_CAPABILITY=0x3
else
DOTNET_RUNTIME_SRC_CMAKE_OPTS += -DCLR_ARM_FPU_CAPABILITY=0x7
endif
DOTNET_RUNTIME_SRC_CMAKE_OPTS += \
	-DCLR_ARM_FPU_TYPE=$(call qstrip,$(BR2_GCC_TARGET_FPU))
endif

# Options that build.sh and the MSBuild scripts normally set:
# - the JIT related features (tiered compilation, ReJIT, PGO) are only
#   enabled with FEATURE_DYNAMIC_CODE_COMPILED, that the MSBuild scripts
#   set by default
# - the static apphost is linked with $<LINK_LIBRARY:WHOLE_ARCHIVE>.
#   CMake only defines WHOLE_ARCHIVE when it can identify the linker,
#   which it can't do from the "gcc -v" output of all the toolchains
#   (only collect2 is shown), so define it like
#   eng/native/configurecompiler.cmake does for Haiku.
DOTNET_RUNTIME_SRC_CMAKE_OPTS += \
	-DFEATURE_DYNAMIC_CODE_COMPILED=1 \
	-DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE="LINKER:--push-state,--whole-archive;<LINK_ITEM>;LINKER:--pop-state" \
	-DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE_SUPPORTED=TRUE \
	-DCMAKE_LINK_LIBRARY_WHOLE_ARCHIVE_ATTRIBUTES="LIBRARY_TYPE=STATIC;DEDUPLICATION=YES;OVERRIDE=DEFAULT"

# Some unused template code doesn't build with gcc >= 14
ifeq ($(BR2_TOOLCHAIN_GCC_AT_LEAST_14),y)
DOTNET_RUNTIME_SRC_CMAKE_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -Wno-template-body"
endif

# The version files are normally generated with MSBuild. Generate them
# like build.sh does when MSBuild is not available, but with the real
# version, that the hosts report and use.
DOTNET_RUNTIME_SRC_VERSION_LIST = $(subst ., ,$(DOTNET_RUNTIME_SRC_VERSION))
DOTNET_RUNTIME_SRC_VERSION_MAJOR = $(word 1,$(DOTNET_RUNTIME_SRC_VERSION_LIST))
DOTNET_RUNTIME_SRC_VERSION_MINOR = $(word 2,$(DOTNET_RUNTIME_SRC_VERSION_LIST))
DOTNET_RUNTIME_SRC_VERSION_PATCH = $(word 3,$(DOTNET_RUNTIME_SRC_VERSION_LIST))

# $(1): runtime_version.h path
define DOTNET_RUNTIME_SRC_RUNTIME_VERSION_H
	printf '#define %s %s\n' \
		RuntimeAssemblyMajorVersion $(DOTNET_RUNTIME_SRC_VERSION_MAJOR) \
		RuntimeAssemblyMinorVersion $(DOTNET_RUNTIME_SRC_VERSION_MINOR) \
		RuntimeFileMajorVersion $(DOTNET_RUNTIME_SRC_VERSION_MAJOR) \
		RuntimeFileMinorVersion $(DOTNET_RUNTIME_SRC_VERSION_MINOR) \
		RuntimeFileBuildVersion $(DOTNET_RUNTIME_SRC_VERSION_PATCH) \
		RuntimeFileRevisionVersion 0 \
		RuntimeProductMajorVersion $(DOTNET_RUNTIME_SRC_VERSION_MAJOR) \
		RuntimeProductMinorVersion $(DOTNET_RUNTIME_SRC_VERSION_MINOR) \
		RuntimeProductPatchVersion $(DOTNET_RUNTIME_SRC_VERSION_PATCH) \
		RuntimeProductVersion $(DOTNET_RUNTIME_SRC_VERSION) \
		> $(1)
endef

define DOTNET_RUNTIME_SRC_VERSION_FILES
	mkdir -p $(@D)/artifacts/obj
	cd $(@D) && $(SHELL) ./eng/native/version/copy_version_files.sh
	$(call DOTNET_RUNTIME_SRC_RUNTIME_VERSION_H,$(@D)/artifacts/obj/runtime_version.h)
endef
DOTNET_RUNTIME_SRC_PRE_CONFIGURE_HOOKS += DOTNET_RUNTIME_SRC_VERSION_FILES

# $(1): component name, $(2): CMake source directory
define DOTNET_RUNTIME_SRC_CMAKE_CONFIGURE
	mkdir -p $(@D)/buildroot-build/$(1)
	cd $(@D)/buildroot-build/$(1) && rm -f CMakeCache.txt && \
		$(DOTNET_RUNTIME_SRC_CMAKE_ENV) $(BR2_CMAKE) $(@D)/$(2) \
		$(DOTNET_RUNTIME_SRC_CMAKE_OPTS) \
		-DCMAKE_INSTALL_PREFIX=$(@D)/buildroot-install/$(1)
endef

define DOTNET_RUNTIME_SRC_CONFIGURE_CMDS
	$(call DOTNET_RUNTIME_SRC_CMAKE_CONFIGURE,coreclr,src/coreclr)
	$(call DOTNET_RUNTIME_SRC_CMAKE_CONFIGURE,libs,src/native/libs)
	$(call DOTNET_RUNTIME_SRC_CMAKE_CONFIGURE,corehost,src/native/corehost)
endef

# $(1): component name, $(2): CMake targets
define DOTNET_RUNTIME_SRC_CMAKE_BUILD
	$(DOTNET_RUNTIME_SRC_CMAKE_ENV) $(BR2_CMAKE) \
		--build $(@D)/buildroot-build/$(1) -j$(PARALLEL_JOBS) \
		$(if $(2),--target $(2))
endef

# $(1): component name, $(2): CMake install components
define DOTNET_RUNTIME_SRC_CMAKE_INSTALL
	$(if $(2),$(foreach c,$(2),\
		$(BR2_CMAKE) --install $(@D)/buildroot-build/$(1) --component $(c)$(sep)),\
		$(BR2_CMAKE) --install $(@D)/buildroot-build/$(1))
endef

define DOTNET_RUNTIME_SRC_BUILD_CMDS
	$(call DOTNET_RUNTIME_SRC_CMAKE_BUILD,coreclr,runtime)
	$(call DOTNET_RUNTIME_SRC_CMAKE_INSTALL,coreclr,jit runtime debug)
	$(call DOTNET_RUNTIME_SRC_CMAKE_BUILD,libs)
	$(call DOTNET_RUNTIME_SRC_CMAKE_INSTALL,libs)
	$(call DOTNET_RUNTIME_SRC_CMAKE_BUILD,corehost)
	$(call DOTNET_RUNTIME_SRC_CMAKE_INSTALL,corehost)
	$(DOTNET_RUNTIME_SRC_BUILD_MANAGED)
endef

ifeq ($(DOTNET_RUNTIME_SRC_MANAGED_FROM_SOURCE),YES)

# Use the host .NET SDK, and only the NuGet packages downloaded by
# Buildroot: restoring any other package fails. The .NET tools of the
# repository are only used by the tests.
define DOTNET_RUNTIME_SRC_CONFIGURE_MANAGED
	$(SED) 's/"\(version\|dotnet\)": "[^"]*-rc[^"]*"/"\1": "$(DOTNET_SDK_VERSION)"/' \
		$(@D)/global.json
	rm -rf $(@D)/buildroot-nuget $(@D)/.config/dotnet-tools.json
	mkdir -p $(@D)/buildroot-nuget
	cp $(foreach u,$(filter %.nupkg,$(DOTNET_RUNTIME_SRC_EXTRA_DOWNLOADS)),\
		$(DOTNET_RUNTIME_SRC_DL_DIR)/$(notdir $(u))) \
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
DOTNET_RUNTIME_SRC_POST_CONFIGURE_HOOKS += DOTNET_RUNTIME_SRC_CONFIGURE_MANAGED

# The directories where the build scripts of dotnet/runtime install,
# and look for, the native binaries
DOTNET_RUNTIME_SRC_TFM = \
	net$(DOTNET_RUNTIME_SRC_VERSION_MAJOR).$(DOTNET_RUNTIME_SRC_VERSION_MINOR)
DOTNET_RUNTIME_SRC_ARTIFACTS_CORECLR = \
	$(@D)/artifacts/bin/coreclr/linux.$(DOTNET_ARCH).Release
DOTNET_RUNTIME_SRC_ARTIFACTS_LIBS = \
	$(@D)/artifacts/bin/native/$(DOTNET_RUNTIME_SRC_TFM)-linux-Release-$(DOTNET_ARCH)
DOTNET_RUNTIME_SRC_ARTIFACTS_COREHOST = \
	$(@D)/artifacts/bin/$(DOTNET_RID).Release

# - DotNetFinalVersionKind, OfficialBuildId: use the release version,
#   without suffix, and the file versions of the official binaries
# - EnableSourceLink, EnableSourceControlManagerQueries: the source is
#   not a Git repository
# - NuGetAudit: needs the network
# - PublishReadyToRun: precompiling the managed libraries needs the
#   CoreCLR JIT built for the host
# - warnAsError, TreatWarningsAsErrors: without ICU, the host SDK warns
#   about the localized resources of the NuGet packages
DOTNET_RUNTIME_SRC_DOTNET_BUILD = \
	cd $(@D) && $(HOST_DOTNET_SDK_BIN_ENV) \
		DOTNET_INSTALL_DIR=$(HOST_DIR)/share/dotnet-sdk \
		DOTNET_CLI_HOME=$(@D)/buildroot-home \
		NUGET_PACKAGES=$(@D)/buildroot-packages \
		./build.sh \
		-arch $(DOTNET_ARCH) \
		-os $(DOTNET_OS) \
		-c Release \
		-nodeReuse false \
		-warnAsError false \
		-maxcpucount:$(PARALLEL_JOBS) \
		-p:DotNetFinalVersionKind=release \
		-p:EnableSourceControlManagerQueries=false \
		-p:EnableSourceLink=false \
		-p:IncludeSymbols=false \
		-p:NuGetAudit=false \
		-p:OfficialBuildId=$(DOTNET_RUNTIME_SRC_BUILD_ID) \
		-p:PublishReadyToRun=false \
		-p:TreatWarningsAsErrors=false

# Build System.Private.CoreLib and the managed libraries of the shared
# framework, then the runtime pack, that puts them together with the
# native binaries and generates the metadata files. The interpreter is
# not part of the release builds of the runtime.
define DOTNET_RUNTIME_SRC_BUILD_MANAGED
	mkdir -p $(DOTNET_RUNTIME_SRC_ARTIFACTS_CORECLR) \
		$(DOTNET_RUNTIME_SRC_ARTIFACTS_LIBS) \
		$(DOTNET_RUNTIME_SRC_ARTIFACTS_COREHOST)
	cp -a $(@D)/buildroot-install/coreclr/. $(DOTNET_RUNTIME_SRC_ARTIFACTS_CORECLR)/
	rm -f $(DOTNET_RUNTIME_SRC_ARTIFACTS_CORECLR)/sharedFramework/libclrinterpreter.so*
	cp -a $(@D)/buildroot-install/libs/. $(DOTNET_RUNTIME_SRC_ARTIFACTS_LIBS)/
	cp -a $(@D)/buildroot-install/corehost/. $(DOTNET_RUNTIME_SRC_ARTIFACTS_COREHOST)/
	$(DOTNET_RUNTIME_SRC_DOTNET_BUILD) -s clr.corelib+libs.sfx
	$(DOTNET_RUNTIME_SRC_DOTNET_BUILD) -projects \
		$(@D)/src/installer/pkg/sfx/Microsoft.NETCore.App/Microsoft.NETCore.App.Runtime.CoreCLR.sfxproj
endef

DOTNET_RUNTIME_SRC_RUNTIME_PACK = \
	$(@D)/artifacts/packages/Release/Shipping/Microsoft.NETCore.App.Runtime.$(DOTNET_RID).$(DOTNET_RUNTIME_SRC_VERSION).nupkg

# The runtime pack is needed to build other shared frameworks for the
# target, like aspnetcore-runtime-src does.
DOTNET_RUNTIME_SRC_INSTALL_STAGING = YES
define DOTNET_RUNTIME_SRC_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 -t $(STAGING_DIR)/usr/share/dotnet/nuget \
		$(DOTNET_RUNTIME_SRC_RUNTIME_PACK)
endef

# /usr/share/dotnet is the default install location, where both the
# dotnet host and the application hosts find the runtime. The same
# files as the ones of the official runtime tarballs are installed.
define DOTNET_RUNTIME_SRC_INSTALL_TARGET_CMDS
	rm -rf $(@D)/buildroot-pack
	$(UNZIP) -q $(DOTNET_RUNTIME_SRC_RUNTIME_PACK) \
		'runtimes/$(DOTNET_RID)/lib/*.dll' \
		'runtimes/$(DOTNET_RID)/lib/*.json' \
		'runtimes/$(DOTNET_RID)/native/*' \
		-d $(@D)/buildroot-pack
	mkdir -p $(TARGET_DIR)/usr/bin \
		$(TARGET_DIR)/usr/share/dotnet/host/fxr/$(DOTNET_RUNTIME_SRC_VERSION) \
		$(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_SRC_VERSION)
	$(INSTALL) -m 0755 $(@D)/buildroot-install/corehost/corehost/dotnet \
		$(TARGET_DIR)/usr/share/dotnet/dotnet
	$(INSTALL) -m 0644 \
		$(@D)/buildroot-pack/runtimes/$(DOTNET_RID)/lib/$(DOTNET_RUNTIME_SRC_TFM)/* \
		$(@D)/artifacts/obj/coreclr-pack/Release/$(DOTNET_RUNTIME_SRC_TFM)/$(DOTNET_RID)/.version \
		$(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_SRC_VERSION)/
	$(INSTALL) -m 0755 $(@D)/buildroot-pack/runtimes/$(DOTNET_RID)/native/* \
		$(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_SRC_VERSION)/
	mv $(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_SRC_VERSION)/libhostfxr.so \
		$(TARGET_DIR)/usr/share/dotnet/host/fxr/$(DOTNET_RUNTIME_SRC_VERSION)/
	rm -f $(addprefix $(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_SRC_VERSION)/,$(DOTNET_RUNTIME_REMOVED_FILES))
	ln -sf ../share/dotnet/dotnet $(TARGET_DIR)/usr/bin/dotnet
endef

else # DOTNET_RUNTIME_SRC_MANAGED_FROM_SOURCE

DOTNET_RUNTIME_SRC_INSTALL_DIRS = \
	$(@D)/buildroot-install/coreclr/sharedFramework \
	$(@D)/buildroot-install/libs \
	$(@D)/buildroot-install/corehost/corehost

# /usr/share/dotnet is the default install location, where both the
# dotnet host and the application hosts find the runtime. Only the
# managed libraries and the metadata files are kept from the official
# runtime tarball: each of its native binaries is replaced by the one
# built from source, so that the same set of files is installed.
define DOTNET_RUNTIME_SRC_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/dotnet $(TARGET_DIR)/usr/bin
	$(call suitable-extractor,$(DOTNET_RUNTIME_SRC_MANAGED_SOURCE)) \
		$(DOTNET_RUNTIME_SRC_DL_DIR)/$(DOTNET_RUNTIME_SRC_MANAGED_SOURCE) | \
		$(TAR) -C $(TARGET_DIR)/usr/share/dotnet $(TAR_OPTIONS) - \
		./dotnet ./host ./shared
	rm -f $(addprefix $(TARGET_DIR)/usr/share/dotnet/shared/Microsoft.NETCore.App/$(DOTNET_RUNTIME_SRC_VERSION)/,$(DOTNET_RUNTIME_REMOVED_FILES))
	cd $(TARGET_DIR)/usr/share/dotnet && \
	for f in dotnet $$(find host shared -type f \
		\( -name '*.so' -o -name createdump \)); do \
		src=$$(for d in $(DOTNET_RUNTIME_SRC_INSTALL_DIRS); do \
			ls $$d/$${f##*/} 2>/dev/null; done | head -n 1); \
		if [ -z "$$src" ]; then \
			echo "$${f} was not built" >&2; exit 1; \
		fi; \
		$(INSTALL) -m 0755 $$src $$f || exit 1; \
	done
	ln -sf ../share/dotnet/dotnet $(TARGET_DIR)/usr/bin/dotnet
endef

endif # DOTNET_RUNTIME_SRC_MANAGED_FROM_SOURCE

$(eval $(generic-package))
