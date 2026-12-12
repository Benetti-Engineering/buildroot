import os
import re

import infra.basetest


# There is no NVIDIA GPU in QEMU, so nothing can be rendered. This test
# checks what can go wrong without the hardware: that every library the
# package installs in /usr/lib finds the libraries it needs and that all
# its symbols, glibc symbol versions included, resolve (LD_BIND_NOW
# makes the dynamic loader bind them all at load time). The X.org
# modules are not checked: they use symbols of the X server.
class TestNvidiaDriver(infra.basetest.BRTest):
    config = \
        """
        BR2_x86_64=y
        BR2_x86_nehalem=y
        BR2_TOOLCHAIN_EXTERNAL=y
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        BR2_LINUX_KERNEL=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
        BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG=y
        BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE="board/qemu/x86_64/linux.config"
        BR2_LINUX_KERNEL_NEEDS_HOST_LIBELF=y
        BR2_TARGET_ROOTFS_CPIO=y
        BR2_TARGET_ROOTFS_CPIO_GZIP=y
        # BR2_TARGET_ROOTFS_TAR is not set
        BR2_PACKAGE_XORG7=y
        BR2_PACKAGE_XSERVER_XORG_SERVER=y
        BR2_PACKAGE_NVIDIA_DRIVER=y
        BR2_PACKAGE_NVIDIA_DRIVER_PRIVATE_LIBS=y
        BR2_PACKAGE_NVIDIA_DRIVER_CUDA=y
        BR2_PACKAGE_NVIDIA_DRIVER_OPENCL=y
        """
    package = "nvidia-driver"
    ldso = "/lib64/ld-linux-x86-64.so.2"
    # Libraries that must be installed, by name prefix
    required = ["libGL.so", "libEGL.so", "libGLESv1_CM.so",
                "libGLESv2.so", "libOpenCL.so", "libcuda.so"]

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio.gz")
        kern = os.path.join(self.builddir, "images", "bzImage")
        self.emulator.boot(arch="x86_64",
                           kernel=kern,
                           kernel_cmdline=["console=ttyS0"],
                           options=["-cpu", "Nehalem", "-m", "1G",
                                    "-initrd", img])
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
