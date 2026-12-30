#!/bin/sh

set -e

# Add a console on tty1, for an HDMI display and a USB keyboard
if [ -e "${TARGET_DIR}/etc/inittab" ]; then
	grep -qE '^tty1::' "${TARGET_DIR}/etc/inittab" || \
		sed -i '/GENERIC_SERIAL/a\
tty1::respawn:/sbin/getty -L tty1 0 linux # HDMI console' "${TARGET_DIR}/etc/inittab"
fi
