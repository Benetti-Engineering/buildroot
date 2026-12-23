################################################################################
#
# luasyslog
#
################################################################################

LUASYSLOG_VERSION = 2.2.2
LUASYSLOG_SITE = $(call github,ntd,luasyslog,$(LUASYSLOG_VERSION))
LUASYSLOG_DEPENDENCIES = host-luarocks luainterpreter
LUASYSLOG_LICENSE = MIT
LUASYSLOG_LICENSE_FILES = COPYING
# fetching from github
# 0001-remove-AX_LUA_LIBS.patch touches configure.ac
LUASYSLOG_AUTORECONF = YES

# The bundled Lua compatibility code does not detect strerror_r on musl
# and tries to use the optional C11 strerror_s instead.
ifeq ($(BR2_TOOLCHAIN_USES_MUSL),y)
LUASYSLOG_CONF_ENV = CPPFLAGS="$(TARGET_CPPFLAGS) -DCOMPAT53_HAVE_STRERROR_R=1"
endif

$(eval $(autotools-package))
