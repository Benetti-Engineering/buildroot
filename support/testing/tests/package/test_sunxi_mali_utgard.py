import os

import infra.basetest

# There is no Mali GPU in QEMU, so nothing can be rendered. These tests
# check what can go wrong without the hardware: that the blob is
# installed with its symlinks, that every library it needs is there and
# that all its symbols, glibc symbol versions included, resolve
# (LD_BIND_NOW makes the dynamic loader bind them all at load time).

AARCH64_CONFIG = \
    """
    BR2_aarch64=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
    BR2_TARGET_GENERIC_GETTY_PORT="ttyAMA0"
    BR2_LINUX_KERNEL=y
    BR2_LINUX_KERNEL_CUSTOM_VERSION=y
    BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
    BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG=y
    BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE="board/qemu/aarch64-virt/linux.config"
    BR2_LINUX_KERNEL_NEEDS_HOST_OPENSSL=y
    BR2_TARGET_ROOTFS_CPIO=y
    BR2_TARGET_ROOTFS_CPIO_GZIP=y
    # BR2_TARGET_ROOTFS_TAR is not set
    BR2_PACKAGE_SUNXI_MALI_UTGARD=y
    """

ARMV7_CONFIG = \
    """
    BR2_arm=y
    BR2_cortex_a9=y
    BR2_ARM_ENABLE_NEON=y
    BR2_ARM_ENABLE_VFP=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
    BR2_TARGET_ROOTFS_CPIO=y
    # BR2_TARGET_ROOTFS_TAR is not set
    BR2_PACKAGE_SUNXI_MALI_UTGARD=y
    """

R6P2_FBDEV_CONFIG = \
    """
    BR2_PACKAGE_SUNXI_MALI_UTGARD_R6P2=y
    BR2_PACKAGE_SUNXI_MALI_UTGARD_FBDEV=y
    """

R6P2_WAYLAND_CONFIG = \
    """
    BR2_PACKAGE_SUNXI_MALI_UTGARD_R6P2=y
    BR2_PACKAGE_SUNXI_MALI_UTGARD_WAYLAND=y
    """

R8P1_FBDEV_CONFIG = \
    """
    BR2_PACKAGE_SUNXI_MALI_UTGARD_R8P1=y
    BR2_PACKAGE_SUNXI_MALI_UTGARD_FBDEV=y
    """

FBDEV_LIBS = ["libMali.so", "libEGL.so.1", "libGLESv1_CM.so.1",
              "libGLESv2.so.2"]
WAYLAND_LIBS = FBDEV_LIBS + ["libgbm.so.1", "libwayland-egl.so"]


class TestSunxiMaliUtgardBase(infra.basetest.BRTest):
    __test__ = False
    config = AARCH64_CONFIG
    arch = None
    libs = FBDEV_LIBS

    def login(self):
        if self.arch == "aarch64":
            img = os.path.join(self.builddir, "images", "rootfs.cpio.gz")
            kern = os.path.join(self.builddir, "images", "Image")
            self.emulator.boot(arch="aarch64",
                               kernel=kern,
                               kernel_cmdline=["console=ttyAMA0"],
                               options=["-M", "virt", "-cpu", "cortex-a53",
                                        "-m", "512M", "-initrd", img])
        else:
            img = os.path.join(self.builddir, "images", "rootfs.cpio")
            self.emulator.boot(arch="armv7",
                               kernel="builtin",
                               options=["-initrd", img])
        self.emulator.login()

    def ldso(self):
        if self.arch == "aarch64":
            return "/lib/ld-linux-aarch64.so.1"
        return "/lib/ld-linux-armhf.so.3"

    def check_lib(self, lib):
        # This is what "ldd -r" does: LD_WARN reports every symbol, or
        # symbol version, that cannot be resolved.
        cmd = "LD_WARN=yes LD_BIND_NOW=1 {} --list {} 2>&1".format(
            self.ldso(), lib)
        output, exit_code = self.emulator.run(cmd, 60)
        self.assertEqual(exit_code, 0, output)
        for line in output:
            self.assertNotIn("not found", line, output)
            self.assertNotIn("undefined symbol", line, output)

    def test_run(self):
        self.login()
        for lib in self.libs:
            self.check_lib("/usr/lib/" + lib)


class TestSunxiMaliUtgardR6p2FbdevAarch64(TestSunxiMaliUtgardBase):
    __test__ = True
    arch = "aarch64"
    config = AARCH64_CONFIG + R6P2_FBDEV_CONFIG


class TestSunxiMaliUtgardR6p2WaylandAarch64(TestSunxiMaliUtgardBase):
    __test__ = True
    arch = "aarch64"
    libs = WAYLAND_LIBS
    config = AARCH64_CONFIG + R6P2_WAYLAND_CONFIG


class TestSunxiMaliUtgardR8p1FbdevAarch64(TestSunxiMaliUtgardBase):
    __test__ = True
    arch = "aarch64"
    config = AARCH64_CONFIG + R8P1_FBDEV_CONFIG


class TestSunxiMaliUtgardR6p2FbdevArmv7(TestSunxiMaliUtgardBase):
    __test__ = True
    arch = "armv7"
    config = ARMV7_CONFIG + R6P2_FBDEV_CONFIG


class TestSunxiMaliUtgardR6p2WaylandArmv7(TestSunxiMaliUtgardBase):
    __test__ = True
    arch = "armv7"
    libs = WAYLAND_LIBS
    config = ARMV7_CONFIG + R6P2_WAYLAND_CONFIG


class TestSunxiMaliUtgardR8p1FbdevArmv7(TestSunxiMaliUtgardBase):
    __test__ = True
    arch = "armv7"
    config = ARMV7_CONFIG + R8P1_FBDEV_CONFIG
