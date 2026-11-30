################################################################################
#
# dotnet
#
################################################################################

# All the .NET packages have the same version
DOTNET_VERSION = 11.0.1

# The .NET SDK that contains this version of the runtime
DOTNET_SDK_VERSION = 11.0.101

DOTNET_SITE = https://builds.dotnet.microsoft.com/dotnet

# The .NET runtime identifier (RID) of the target, <OS>-<architecture>
ifeq ($(BR2_TOOLCHAIN_USES_MUSL),y)
DOTNET_OS = linux-musl
else
DOTNET_OS = linux
endif

ifeq ($(BR2_aarch64),y)
DOTNET_ARCH = arm64
else ifeq ($(BR2_arm),y)
DOTNET_ARCH = arm
else ifeq ($(BR2_loongarch64),y)
DOTNET_ARCH = loongarch64
else ifeq ($(BR2_riscv),y)
DOTNET_ARCH = riscv64
else ifeq ($(BR2_x86_64),y)
DOTNET_ARCH = x64
endif

DOTNET_RID = $(DOTNET_OS)-$(DOTNET_ARCH)

include $(sort $(wildcard package/dotnet/*/*.mk))
