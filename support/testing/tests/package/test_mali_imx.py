import os

import infra.basetest


# There is no Mali GPU in QEMU, so nothing can be rendered. This test
# checks what can go wrong without the hardware: that the libraries are
# installed with their symlinks, that every library they need is there
# and that all their symbols, glibc symbol versions included, resolve
# (LD_BIND_NOW makes the dynamic loader bind them all at load time).
# kmscube is then started with LD_BIND_NOW, so it can only fail once it
# looks for a DRM device.
class TestMaliImx(infra.basetest.BRTest):
    config = \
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
        BR2_PACKAGE_FREESCALE_IMX=y
        BR2_PACKAGE_FREESCALE_IMX_PLATFORM_IMX95=y
        BR2_PACKAGE_MALI_IMX=y
        BR2_PACKAGE_KMSCUBE=y
        """

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio.gz")
        kern = os.path.join(self.builddir, "images", "Image")
        self.emulator.boot(arch="aarch64",
                           kernel=kern,
                           kernel_cmdline=["console=ttyAMA0"],
                           options=["-M", "virt", "-cpu", "max",
                                    "-m", "512M", "-initrd", img])
        self.emulator.login()

    def check_lib(self, lib):
        # This is what "ldd -r" does: LD_WARN reports every symbol, or
        # symbol version, that cannot be resolved.
        cmd = "LD_WARN=yes LD_BIND_NOW=1 /lib/ld-linux-aarch64.so.1 " \
              "--list {} 2>&1".format(lib)
        output, exit_code = self.emulator.run(cmd, 60)
        self.assertEqual(exit_code, 0, output)
        for line in output:
            self.assertNotIn("not found", line, output)
            self.assertNotIn("undefined symbol", line, output)

    def test_run(self):
        self.login()

        # libmali.so is the library named by the OpenCL ICD file
        for lib in ["libmali.so.0", "libmali.so", "libEGL.so.1",
                    "libGLESv1_CM.so.1", "libGLESv2.so.2", "libgbm.so.1"]:
            self.check_lib("/usr/lib/" + lib)

        output, exit_code = self.emulator.run(
            "cat /etc/OpenCL/vendors/mali-imx.icd")
        self.assertEqual(exit_code, 0, output)
        self.assertEqual(output, ["libmali.so"])

        output, exit_code = self.emulator.run("LD_BIND_NOW=1 kmscube -c 1 2>&1",
                                              60)
        # No GPU, so no DRM device: kmscube must get this far.
        self.assertNotEqual(exit_code, 0, output)
        self.assertIn("drm device", "\n".join(output))
