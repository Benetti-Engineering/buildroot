################################################################################
#
# dotnet-runtime
#
################################################################################

# Files of the Microsoft.NETCore.App shared framework that are not
# installed on the target, for all the variants.

# createdump and the debugger libraries are only used to write core
# dumps and to debug the applications.
ifneq ($(BR2_ENABLE_RUNTIME_DEBUG),y)
DOTNET_RUNTIME_REMOVED_FILES += \
	createdump \
	libmscordaccore.so \
	libmscordbi.so
endif

# libcoreclrtraceptprovider.so is only used for LTTng tracing. When it
# is installed, every application loads lttng-libust at startup.
ifneq ($(BR2_PACKAGE_DOTNET_RUNTIME_LTTNG),y)
DOTNET_RUNTIME_REMOVED_FILES += libcoreclrtraceptprovider.so
endif

$(eval $(virtual-package))
