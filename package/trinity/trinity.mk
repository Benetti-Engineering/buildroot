################################################################################
#
# trinity
#
################################################################################

TRINITY_VERSION = v1.9-82-g294c46522620afffd7b57af7ef743131ff55a488
TRINITY_SITE = $(call github,kernelslacker,trinity,$(TRINITY_VERSION))
TRINITY_LICENSE = GPL-2.0
TRINITY_LICENSE_FILES = COPYING
TRINITY_CPE_ID_VALID = YES

TRINITY_CFLAGS = $(TARGET_CFLAGS)
TRINITY_LDFLAGS = $(TARGET_LDFLAGS)

# syscall32 uses %rbp for the sixth system call argument.
ifeq ($(BR2_x86_64),y)
TRINITY_CFLAGS += -fomit-frame-pointer
endif

ifeq ($(BR2_PACKAGE_LIBEXECINFO),y)
TRINITY_DEPENDENCIES += libexecinfo
TRINITY_LDFLAGS += -lexecinfo
endif

define TRINITY_CONFIGURE_CMDS
	(cd $(@D); $(TARGET_CONFIGURE_OPTS) ./configure)
endef

define TRINITY_BUILD_CMDS
	$(TARGET_CONFIGURE_OPTS) CFLAGS="$(TRINITY_CFLAGS)" \
		$(MAKE) -C $(@D) LDFLAGS="$(TRINITY_LDFLAGS)"
endef

define TRINITY_INSTALL_TARGET_CMDS
	$(TARGET_CONFIGURE_OPTS) CFLAGS="$(TRINITY_CFLAGS)" \
		$(MAKE) -C $(@D) \
		LDFLAGS="$(TRINITY_LDFLAGS)" DESTDIR=$(TARGET_DIR)/usr install
endef

# Install helper scripts
define TRINITY_INSTALL_HELPER_SCRIPTS
	mkdir -p $(TARGET_DIR)/usr/libexec/trinity
	cp -p $(@D)/scripts/* $(TARGET_DIR)/usr/libexec/trinity/
endef
TRINITY_POST_INSTALL_TARGET_HOOKS += TRINITY_INSTALL_HELPER_SCRIPTS

$(eval $(generic-package))
