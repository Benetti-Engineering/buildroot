import os
import re

import infra.basetest


# There is no SGX GPU in QEMU, so nothing can be rendered. This test
# checks what can go wrong without the hardware: that every library the
# package installs finds the libraries it needs and that all its
# symbols, glibc symbol versions included, resolve (LD_BIND_NOW makes
# the dynamic loader bind them all at load time).
class TestTiSgxUm(infra.basetest.BRTest):
    config = \
        """
        BR2_arm=y
        BR2_cortex_a9=y
        BR2_ARM_ENABLE_NEON=y
        BR2_ARM_ENABLE_VFP=y
        BR2_TOOLCHAIN_EXTERNAL=y
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        BR2_ROOTFS_DEVICE_CREATION_DYNAMIC_EUDEV=y
        BR2_TARGET_ROOTFS_CPIO=y
        # BR2_TARGET_ROOTFS_TAR is not set
        BR2_PACKAGE_TI_SGX_UM=y
        """
    package = "ti-sgx-um"
    ldso = "/lib/ld-linux-armhf.so.3"
    # Libraries that must be installed, by name prefix
    required = ["libEGL.so", "libGLES_CM.so", "libGLESv2.so",
                "libgbm.so"]

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        self.emulator.boot(arch="armv7",
                           kernel="builtin",
                           options=["-initrd", img])
        self.emulator.login()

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
            self.ldso, lib)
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
