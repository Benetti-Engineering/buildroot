import os
import re

import infra.basetest

# There is no Vivante GPU in QEMU, so nothing can be rendered. These
# tests check what can go wrong without the hardware: that every library
# the package installs finds the libraries it needs and that all its
# symbols, glibc symbol versions included, resolve (LD_BIND_NOW makes
# the dynamic loader bind them all at load time). kmscube is then
# started with LD_BIND_NOW, so it can only fail once it looks for a DRM
# device.
#
# The package needs a kernel, to build its galcore module, which is not
# loaded. The galcore driver of ST's GCnano 6.4.21 release
# (gcnano-binaries 7c181cacf89f) is meant for ST's 6.6 kernel: it does
# not build with later kernels, and its stm32mp2 (aarch64) part needs
# dev_pm_domain_attach_list(), which ST backported to its 6.6 kernel.
# So armv7 uses 6.6, and aarch64 uses ST's kernel.

ARMV7_CONFIG = \
    """
    BR2_arm=y
    BR2_cortex_a9=y
    BR2_ARM_ENABLE_NEON=y
    BR2_ARM_ENABLE_VFP=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
    BR2_TARGET_GENERIC_GETTY_PORT="ttyAMA0"
    BR2_LINUX_KERNEL=y
    BR2_LINUX_KERNEL_CUSTOM_VERSION=y
    BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.6.164"
    BR2_LINUX_KERNEL_DEFCONFIG="vexpress"
    BR2_LINUX_KERNEL_DTS_SUPPORT=y
    BR2_LINUX_KERNEL_INTREE_DTS_NAME="arm/vexpress-v2p-ca9"
    BR2_TARGET_ROOTFS_CPIO=y
    # BR2_TARGET_ROOTFS_TAR is not set
    BR2_PACKAGE_GCNANO_BINARIES=y
    BR2_PACKAGE_KMSCUBE=y
    """

ST_KERNEL_TAG = "v6.6-stm32mp-r3.1"
ST_KERNEL_URL = \
    "$(call github,STMicroelectronics,linux,{0})/linux-{0}.tar.gz".format(
        ST_KERNEL_TAG)

AARCH64_CONFIG = \
    """
    BR2_aarch64=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
    BR2_TARGET_GENERIC_GETTY_PORT="ttyAMA0"
    BR2_LINUX_KERNEL=y
    BR2_LINUX_KERNEL_CUSTOM_TARBALL=y
    BR2_LINUX_KERNEL_CUSTOM_TARBALL_LOCATION="{}"
    BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG=y
    BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE="board/qemu/aarch64-virt/linux.config"
    BR2_LINUX_KERNEL_NEEDS_HOST_OPENSSL=y
    BR2_TARGET_ROOTFS_CPIO=y
    BR2_TARGET_ROOTFS_CPIO_GZIP=y
    # BR2_TARGET_ROOTFS_TAR is not set
    BR2_PACKAGE_GCNANO_BINARIES=y
    BR2_PACKAGE_KMSCUBE=y
    """.format(ST_KERNEL_URL)


class TestGcnanoBinariesBase(infra.basetest.BRTest):
    __test__ = False
    config = AARCH64_CONFIG
    package = "gcnano-binaries"
    arch = None
    # Libraries that must be installed, by name prefix
    required = ["libEGL.so", "libGLESv1_CM.so", "libGLESv2.so",
                "libgbm.so"]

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
            kern = os.path.join(self.builddir, "images", "zImage")
            dtb = os.path.join(self.builddir, "images",
                               "vexpress-v2p-ca9.dtb")
            self.emulator.boot(arch="armv7",
                               kernel=kern,
                               kernel_cmdline=["console=ttyAMA0"],
                               options=["-M", "vexpress-a9", "-m", "256M",
                                        "-dtb", dtb, "-initrd", img])
        self.emulator.login()

    def ldso(self):
        if self.arch == "aarch64":
            return "/lib/ld-linux-aarch64.so.1"
        return "/lib/ld-linux-armhf.so.3"

    def package_libs(self):
        # The shared libraries the package installed in /usr/lib
        path = os.path.join(self.builddir, "build", "packages-file-list.txt")
        libs = set()
        with open(path) as f:
            for line in f:
                pkg, name = line.rstrip("\n").split(",", 1)
                if pkg == self.package and \
                   re.match(r"\./usr/lib/[^/]+\.so(\.[0-9.]+)?$", name):
                    libs.add(name[1:])
        return sorted(libs)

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
        libs = self.package_libs()
        for prefix in self.required:
            self.assertTrue(
                any(os.path.basename(lib).startswith(prefix) for lib in libs),
                "{} not installed: {}".format(prefix, libs))

        self.login()
        for lib in libs:
            self.check_lib(lib)

        output, exit_code = self.emulator.run(
            "LD_BIND_NOW=1 kmscube -c 1 2>&1", 60)
        # No GPU, so no DRM device: kmscube must get this far.
        self.assertNotEqual(exit_code, 0, output)
        self.assertIn("drm device", "\n".join(output))


class TestGcnanoBinariesArmv7(TestGcnanoBinariesBase):
    __test__ = True
    arch = "armv7"
    config = ARMV7_CONFIG


class TestGcnanoBinariesAarch64(TestGcnanoBinariesBase):
    __test__ = True
    arch = "aarch64"
    config = AARCH64_CONFIG
