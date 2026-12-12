import os
import re

import infra.basetest

# There is no Vivante GPU in QEMU, so nothing can be rendered. These
# tests check what can go wrong without the hardware: that the libraries
# are installed with their symlinks, that every library they need is
# there and that all their symbols, glibc symbol versions included,
# resolve (LD_BIND_NOW makes the dynamic loader bind them all at load
# time). The imx-gpu-g2d libraries, which use imx-gpu-viv, are checked
# the same way. On aarch64, kmscube is then started with LD_BIND_NOW, so it can
# only fail once it looks for a DRM device.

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
    BR2_PACKAGE_FREESCALE_IMX=y
    BR2_PACKAGE_IMX_GPU_VIV=y
    BR2_PACKAGE_IMX_GPU_G2D=y
    BR2_PACKAGE_KMSCUBE=y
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
    BR2_PACKAGE_FREESCALE_IMX=y
    BR2_PACKAGE_FREESCALE_IMX_PLATFORM_IMX6Q=y
    BR2_PACKAGE_IMX_GPU_VIV=y
    BR2_PACKAGE_IMX_GPU_G2D=y
    """

COMMON_LIBS = [
    "libEGL.so.1", "libGAL.so", "libGLESv1_CM.so.1", "libGLES_CM.so.1",
    "libGLESv1_CL.so.1", "libGLES_CL.so.1", "libGLESv2.so.2",
    "libGLSLC.so", "libVSC.so", "libCLC.so", "libSPIRV_viv.so",
    "libOpenCL.so.1", "libOpenCL.so.3.0.0", "libOpenVG.so.1",
    "libVDK.so.1",
]

ARMV7_LIBS = COMMON_LIBS + ["libOpenVG.3d.so.1.1.0"]

# libvulkan_VSI.so.1 is the library named by the Vulkan ICD file
AARCH64_LIBS = COMMON_LIBS + [
    "libgbm.so.1", "libgbm_viv.so", "libvulkan_VSI.so.1",
    "libOpenCL.so.3", "libOpenVX.so.1", "libOpenVXU.so",
    "libArchModelSw.so", "libNNArchPerf.so",
    "libOvxGPUVXCBinary-evis.so", "libOvxGPUVXCBinary-lite.so",
    "libOvxGPUVXCBinary-nano.so", "libOvxGPUVXCBinary-ulite.so",
]


class TestImxGpuVivBase(infra.basetest.BRTest):
    __test__ = False
    config = AARCH64_CONFIG
    arch = None
    libs = []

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

    def g2d_libs(self):
        # The shared libraries imx-gpu-g2d installed in /usr/lib
        path = os.path.join(self.builddir, "build", "packages-file-list.txt")
        libs = set()
        with open(path) as f:
            for line in f:
                pkg, name = line.rstrip("\n").split(",", 1)
                if pkg == "imx-gpu-g2d" and \
                   re.match(r"\./usr/lib/[^/]+\.so(\.[0-9.]+)?$", name):
                    libs.add(name[1:])
        return sorted(libs)

    def test_run(self):
        g2d_libs = self.g2d_libs()
        self.assertTrue(
            any(os.path.basename(lib).startswith("libg2d.so")
                for lib in g2d_libs),
            "libg2d.so not installed: {}".format(g2d_libs))

        self.login()

        for lib in self.libs:
            self.check_lib("/usr/lib/" + lib)

        for lib in g2d_libs:
            self.check_lib(lib)

        # The library named by the OpenCL ICD file
        output, exit_code = self.emulator.run(
            "cat /etc/OpenCL/vendors/Vivante.icd")
        self.assertEqual(exit_code, 0, output)
        self.assertEqual(len(output), 1, output)
        self.check_lib("/usr/lib/" + output[0])

        if self.arch == "aarch64":
            output, exit_code = self.emulator.run(
                "LD_BIND_NOW=1 kmscube -c 1 2>&1", 60)
            # No GPU, so no DRM device: kmscube must get this far.
            self.assertNotEqual(exit_code, 0, output)
            self.assertIn("drm device", "\n".join(output))


class TestImxGpuVivFbArmv7(TestImxGpuVivBase):
    __test__ = True
    arch = "armv7"
    libs = ARMV7_LIBS
    config = ARMV7_CONFIG + \
        """
        BR2_PACKAGE_IMX_GPU_VIV_OUTPUT_FB=y
        """


class TestImxGpuVivWaylandArmv7(TestImxGpuVivBase):
    __test__ = True
    arch = "armv7"
    libs = ARMV7_LIBS
    config = ARMV7_CONFIG + \
        """
        BR2_PACKAGE_IMX_GPU_VIV_OUTPUT_WL=y
        """


# i.MX8MM has no platform specific libraries
class TestImxGpuVivFbAarch64(TestImxGpuVivBase):
    __test__ = True
    arch = "aarch64"
    libs = AARCH64_LIBS
    config = AARCH64_CONFIG + \
        """
        BR2_PACKAGE_FREESCALE_IMX_PLATFORM_IMX8MM=y
        BR2_PACKAGE_IMX_GPU_VIV_OUTPUT_FB=y
        """


class TestImxGpuVivWaylandAarch64(TestImxGpuVivBase):
    __test__ = True
    arch = "aarch64"
    libs = AARCH64_LIBS + [
        "libNNGPUBinary-evis2.so", "libNNGPUBinary-ulite.so",
        "libNNVXCBinary-evis2.so", "libOvx12VXCBinary-evis2.so",
    ]
    config = AARCH64_CONFIG + \
        """
        BR2_PACKAGE_FREESCALE_IMX_PLATFORM_IMX8MP=y
        BR2_PACKAGE_IMX_GPU_VIV_OUTPUT_WL=y
        """
