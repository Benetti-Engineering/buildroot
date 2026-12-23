import os

import infra.basetest

# There is no Mali GPU in QEMU, so nothing can be rendered. These tests
# check what can go wrong without the hardware: that the blob is
# installed with its symlinks, that every library it needs is there and
# that all its symbols, glibc symbol versions included, resolve
# (LD_BIND_NOW makes the dynamic loader bind them all at load time).
#
# Where a kernel is built, so is the kernel driver that the library
# needs: check that its module loads, which it does without a GPU.
#
# There is one test per library that the package can install.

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
    BR2_PACKAGE_SUNXI_MALI=y
    """

# armv7 with the builtin kernel, so without the Mali kernel driver
ARMV7_CONFIG = \
    """
    BR2_arm=y
    BR2_cortex_a9=y
    BR2_ARM_ENABLE_NEON=y
    BR2_ARM_ENABLE_VFP=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TARGET_ROOTFS_CPIO=y
    # BR2_TARGET_ROOTFS_TAR is not set
    BR2_PACKAGE_SUNXI_MALI=y
    BR2_PACKAGE_SUNXI_MALI_UTGARD_400=y
    """

G31_CONFIG = AARCH64_CONFIG + \
    """
    BR2_PACKAGE_SUNXI_MALI_BIFROST_G31=y
    """

G57_CONFIG = AARCH64_CONFIG + \
    """
    BR2_PACKAGE_SUNXI_MALI_VALHALL_G57=y
    BR2_PACKAGE_SUNXI_MALI_OPENCL=y
    """

VULKAN_CONFIG = \
    """
    BR2_PACKAGE_VULKAN_LOADER=y
    BR2_PACKAGE_SUNXI_MALI_VULKAN=y
    """

GLES_LIBS = ["libmali.so", "libEGL.so.1", "libGLESv1_CM.so.1",
             "libGLESv2.so.2"]
KBASE_LIBS = GLES_LIBS + ["libmali.so.0"]


class TestSunxiMaliBase(infra.basetest.BRTest):
    __test__ = False
    config = AARCH64_CONFIG
    libs = KBASE_LIBS
    # Kernel module of the driver, if a kernel is built
    module = "bifrost_kbase"
    vulkan = False

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio.gz")
        kern = os.path.join(self.builddir, "images", "Image")
        self.emulator.boot(arch="aarch64",
                           kernel=kern,
                           kernel_cmdline=["console=ttyAMA0"],
                           options=["-M", "virt", "-cpu", "cortex-a53",
                                    "-m", "512M", "-initrd", img])
        self.emulator.login()

    ldso = "/lib/ld-linux-aarch64.so.1"

    def check_lib(self, lib):
        # This is what "ldd -r" does: LD_WARN reports every symbol, or
        # symbol version, that cannot be resolved.
        cmd = "LD_WARN=yes LD_BIND_NOW=1 {} --list {} 2>&1".format(
            self.ldso, lib)
        output, exit_code = self.emulator.run(cmd, 60)
        self.assertEqual(exit_code, 0, output)
        for line in output:
            self.assertNotIn("not found", line, output)
            self.assertNotIn("undefined symbol", line, output)

    def test_run(self):
        self.login()
        for lib in self.libs:
            self.check_lib("/usr/lib/" + lib)

        if self.module:
            self.assertRunOk("modprobe " + self.module)
            self.assertRunOk("grep '^{} ' /proc/modules".format(self.module))

        if self.vulkan:
            icd = "/usr/share/vulkan/icd.d/mali.json"
            output, exit_code = self.emulator.run("cat " + icd)
            self.assertEqual(exit_code, 0, output)
            self.assertIn("libmali.so.0", "\n".join(output))


class TestSunxiMaliUtgard400Base(TestSunxiMaliBase):
    __test__ = False
    libs = GLES_LIBS
    module = None

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        self.emulator.boot(arch="armv7",
                           kernel="builtin",
                           options=["-initrd", img])
        self.emulator.login()


class TestSunxiMaliUtgard400Eabihf(TestSunxiMaliUtgard400Base):
    __test__ = True
    ldso = "/lib/ld-linux-armhf.so.3"
    config = ARMV7_CONFIG + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        """


class TestSunxiMaliBifrostG31Fbdev(TestSunxiMaliBase):
    __test__ = True
    libs = KBASE_LIBS + ["libOpenCL.so.1"]
    config = G31_CONFIG + \
        """
        BR2_PACKAGE_SUNXI_MALI_FBDEV=y
        BR2_PACKAGE_SUNXI_MALI_OPENCL=y
        """


class TestSunxiMaliBifrostG31Wayland(TestSunxiMaliBase):
    __test__ = True
    libs = KBASE_LIBS + ["libgbm.so.1"]
    config = G31_CONFIG + \
        """
        BR2_PACKAGE_SUNXI_MALI_WAYLAND=y
        """


class TestSunxiMaliValhallG57Fbdev(TestSunxiMaliBase):
    __test__ = True
    libs = KBASE_LIBS + ["libOpenCL.so.1"]
    config = G57_CONFIG + \
        """
        BR2_PACKAGE_SUNXI_MALI_FBDEV=y
        """


class TestSunxiMaliValhallG57Gbm(TestSunxiMaliBase):
    __test__ = True
    libs = KBASE_LIBS + ["libOpenCL.so.1", "libgbm.so.1"]
    vulkan = True
    config = G57_CONFIG + VULKAN_CONFIG + \
        """
        BR2_PACKAGE_SUNXI_MALI_GBM=y
        """


class TestSunxiMaliValhallG57Wayland(TestSunxiMaliBase):
    __test__ = True
    libs = KBASE_LIBS + ["libOpenCL.so.1", "libgbm.so.1",
                         "libwayland-egl.so.1"]
    vulkan = True
    config = G57_CONFIG + VULKAN_CONFIG + \
        """
        BR2_PACKAGE_SUNXI_MALI_WAYLAND=y
        """


class TestSunxiMaliValhallG57X11(TestSunxiMaliBase):
    __test__ = True
    libs = KBASE_LIBS + ["libOpenCL.so.1", "libgbm.so.1"]
    vulkan = True
    config = G57_CONFIG + VULKAN_CONFIG + \
        """
        BR2_PACKAGE_XORG7=y
        BR2_PACKAGE_SUNXI_MALI_X11=y
        """
