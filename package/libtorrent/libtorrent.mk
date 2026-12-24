################################################################################
#
# libtorrent
#
################################################################################

# When updating the version, please also update rtorrent
LIBTORRENT_VERSION = 0.15.3
LIBTORRENT_SITE = https://github.com/rakshasa/rtorrent/releases/download/v$(LIBTORRENT_VERSION)
LIBTORRENT_DEPENDENCIES = host-pkgconf openssl zlib
LIBTORRENT_CONF_OPTS = --enable-aligned \
	--disable-instrumentation \
	--with-zlib=$(STAGING_DIR)/usr
LIBTORRENT_INSTALL_STAGING = YES
LIBTORRENT_LICENSE = GPL-2.0
LIBTORRENT_LICENSE_FILES = COPYING

ifeq ($(BR2_PACKAGE_LIBEXECINFO),y)
LIBTORRENT_CONF_ENV += LDFLAGS="$(TARGET_LDFLAGS) -lexecinfo"
LIBTORRENT_DEPENDENCIES += libexecinfo
endif

$(eval $(autotools-package))
