import os

import infra.basetest

# There is no Mali GPU in QEMU, so nothing can be rendered. These tests
# check what can go wrong without the hardware: that the selected blob
# is installed with its symlinks, that every library it needs is there
# and that all its symbols, glibc symbol versions included, resolve
# (LD_BIND_NOW makes the dynamic loader bind them all at load time).
# When the library provides what kmscube needs, kmscube is then started
# with LD_BIND_NOW, which runs the library initialization code, so it
# can only fail once it looks for a DRM device.
#
# Where a kernel is built, so is the kernel driver that the library
# needs: check that its module loads, which it does without a GPU.
#
# There is one test per GPU and library version, and the window systems
# are spread over them.

KERNEL_CONFIG = \
    """
    BR2_TARGET_GENERIC_GETTY_PORT="ttyAMA0"
    BR2_LINUX_KERNEL=y
    BR2_LINUX_KERNEL_CUSTOM_VERSION=y
    BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
    BR2_LINUX_KERNEL_NEEDS_HOST_OPENSSL=y
    BR2_TARGET_ROOTFS_CPIO=y
    BR2_TARGET_ROOTFS_CPIO_GZIP=y
    # BR2_TARGET_ROOTFS_TAR is not set
    """

AARCH64_CONFIG = KERNEL_CONFIG + \
    """
    BR2_aarch64=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
    BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG=y
    BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE="board/qemu/aarch64-virt/linux.config"
    BR2_PACKAGE_ROCKCHIP_MALI=y
    """

# The arm Bifrost and Valhall libraries need an ARMv8 CPU in AArch32
# state.
ARMV8_CONFIG = KERNEL_CONFIG + \
    """
    BR2_arm=y
    BR2_cortex_a53=y
    BR2_TOOLCHAIN_EXTERNAL=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
    BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
    BR2_LINUX_KERNEL_USE_ARCH_DEFAULT_CONFIG=y
    BR2_PACKAGE_ROCKCHIP_MALI=y
    """

# The Utgard and Midgard arm libraries need an ARMv7 CPU with NEON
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
    BR2_PACKAGE_ROCKCHIP_MALI=y
    """

# The window system of the library follows the ones that are enabled
GBM = ""

WAYLAND = \
    """
    BR2_PACKAGE_WAYLAND=y
    """

X11 = \
    """
    BR2_PACKAGE_XORG7=y
    """

X11_WAYLAND = WAYLAND + X11

OFFSCREEN = \
    """
    BR2_PACKAGE_ROCKCHIP_MALI_OFFSCREEN=y
    """

OFFSCREEN_WAYLAND = WAYLAND + OFFSCREEN

NO_OPENCL = \
    """
    BR2_PACKAGE_ROCKCHIP_MALI_NO_OPENCL=y
    """

# kmscube needs gbm_device_get_format_modifier_plane_count()
KMSCUBE = \
    """
    BR2_PACKAGE_KMSCUBE=y
    """

VULKAN = \
    """
    BR2_PACKAGE_VULKAN_LOADER=y
    BR2_PACKAGE_ROCKCHIP_MALI_VULKAN=y
    """


class TestRockchipMaliBase(infra.basetest.BRTest):
    __test__ = False
    config = AARCH64_CONFIG + GBM
    # aarch64, armv8 (AArch32) or armv7
    arch = "aarch64"
    # The CPU of the newest SoCs is emulated with "max"
    cpu = "cortex-a53"
    # Window system part of the library name
    platform = "gbm"
    # Kernel module of the driver, if a kernel is built
    module = None
    kmscube = False
    vulkan = False

    def login(self):
        if self.arch == "armv7":
            img = os.path.join(self.builddir, "images", "rootfs.cpio")
            self.emulator.boot(arch="armv7",
                               kernel="builtin",
                               options=["-initrd", img])
        else:
            img = os.path.join(self.builddir, "images", "rootfs.cpio.gz")
            if self.arch == "aarch64":
                kern = os.path.join(self.builddir, "images", "Image")
                arch, cpu = "aarch64", self.cpu
            else:
                kern = os.path.join(self.builddir, "images", "zImage")
                arch, cpu = "armv7", "max"
            self.emulator.boot(arch=arch,
                               kernel=kern,
                               kernel_cmdline=["console=ttyAMA0"],
                               options=["-M", "virt", "-cpu", cpu,
                                        "-m", "512M", "-initrd", img])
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

    def check_platform(self):
        output, exit_code = self.emulator.run("readlink /usr/lib/libmali.so.1")
        self.assertEqual(exit_code, 0, output)
        # libmali-<gpu>-[nocl-]<platform>.so
        words = output[0][:-len(".so")].split("-")
        platform = []
        while words[-1] in ["gbm", "wayland", "x11", "dummy"]:
            platform.insert(0, words.pop())
        self.assertEqual("-".join(platform), self.platform, output)

    def check_module(self):
        self.assertRunOk("modprobe " + self.module)
        self.assertRunOk("grep '^{} ' /proc/modules".format(self.module))

    def test_run(self):
        self.login()
        self.check_platform()

        if self.module:
            self.check_module()

        for lib in ["libmali.so.1", "libEGL.so.1", "libGLESv1_CM.so.1",
                    "libGLESv2.so.2", "libgbm.so.1"]:
            self.check_lib("/usr/lib/" + lib)

        if self.kmscube:
            cmd = "LD_BIND_NOW=1 kmscube -c 1 2>&1"
            output, exit_code = self.emulator.run(cmd, 60)
            # No GPU, so no DRM device: kmscube must get this far.
            self.assertNotEqual(exit_code, 0, output)
            self.assertIn("drm device", "\n".join(output))

        if self.vulkan:
            icd = "/usr/share/vulkan/icd.d/mali.json"
            output, exit_code = self.emulator.run("cat " + icd)
            self.assertEqual(exit_code, 0, output)
            self.assertIn("libmali.so.1", "\n".join(output))


# Utgard

class TestRockchipMaliUtgard400R1p1(TestRockchipMaliBase):
    __test__ = True
    platform = "x11-gbm"
    arch = "armv7"
    kmscube = True
    config = ARMV7_CONFIG + X11 + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_400=y
        BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_400_R1P1=y
        """


class TestRockchipMaliUtgard400R3p0(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland-gbm"
    arch = "armv7"
    config = ARMV7_CONFIG + WAYLAND + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_400=y
        BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_400_R3P0=y
        """


class TestRockchipMaliUtgard450Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "gbm"
    arch = "armv7"
    kmscube = True
    config = ARMV7_CONFIG + GBM + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_450=y
        """


class TestRockchipMaliUtgard450(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland-gbm"
    module = "mali"
    kmscube = True
    config = AARCH64_CONFIG + WAYLAND + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_UTGARD_450=y
        """


# Midgard

class TestRockchipMaliMidgardT76xR18p0(TestRockchipMaliBase):
    __test__ = True
    platform = "x11-gbm"
    arch = "armv7"
    config = ARMV7_CONFIG + X11 + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T76X=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R18P0=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T76X_R0P0=y
        """


class TestRockchipMaliMidgardT76xR14p0(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland"
    arch = "armv7"
    config = ARMV7_CONFIG + WAYLAND + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T76X=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R14P0=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T76X_R1P0=y
        """


class TestRockchipMaliMidgardT86xR18p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "gbm"
    arch = "armv7"
    config = ARMV7_CONFIG + GBM + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T86X=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R18P0=y
        """


class TestRockchipMaliMidgardT86xR14p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "x11"
    arch = "armv7"
    config = ARMV7_CONFIG + X11 + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T86X=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R14P0=y
        """


class TestRockchipMaliMidgardT86xR18p0(TestRockchipMaliBase):
    __test__ = True
    platform = "x11-gbm"
    module = "midgard_kbase"
    config = AARCH64_CONFIG + X11 + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T86X=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R18P0=y
        """


class TestRockchipMaliMidgardT86xR14p0(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland"
    module = "midgard_kbase"
    config = AARCH64_CONFIG + WAYLAND + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_T86X=y
        BR2_PACKAGE_ROCKCHIP_MALI_MIDGARD_R14P0=y
        """


# Bifrost Mali-G31

class TestRockchipMaliBifrostG31Rxp0(TestRockchipMaliBase):
    __test__ = True
    platform = "gbm"
    module = "mali_kbase"
    config = AARCH64_CONFIG + GBM + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_RXP0=y
        """


class TestRockchipMaliBifrostG31Rxp0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland"
    module = "mali_kbase"
    arch = "armv8"
    config = ARMV8_CONFIG + WAYLAND + NO_OPENCL + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_RXP0=y
        """


class TestRockchipMaliBifrostG31G2p0(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland"
    module = "bifrost_kbase"
    kmscube = True
    config = AARCH64_CONFIG + WAYLAND + NO_OPENCL + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G2P0=y
        """


class TestRockchipMaliBifrostG31G2p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "x11"
    module = "bifrost_kbase"
    arch = "armv8"
    kmscube = True
    config = ARMV8_CONFIG + X11 + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G2P0=y
        """


class TestRockchipMaliBifrostG31G24p0(TestRockchipMaliBase):
    __test__ = True
    platform = "x11-gbm"
    module = "bifrost_kbase"
    kmscube = True
    config = AARCH64_CONFIG + X11 + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G24P0=y
        """


class TestRockchipMaliBifrostG31G24p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland-gbm"
    module = "bifrost_kbase"
    arch = "armv8"
    kmscube = True
    config = ARMV8_CONFIG + WAYLAND + NO_OPENCL + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G31_G24P0=y
        """


# Bifrost Mali-G52

class TestRockchipMaliBifrostG52G24p0(TestRockchipMaliBase):
    __test__ = True
    platform = "x11-wayland-gbm"
    module = "bifrost_kbase"
    cpu = "max"
    kmscube = True
    config = AARCH64_CONFIG + X11_WAYLAND + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G24P0=y
        """


class TestRockchipMaliBifrostG52G24p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "dummy-gbm"
    module = "bifrost_kbase"
    arch = "armv8"
    kmscube = True
    config = ARMV8_CONFIG + OFFSCREEN + NO_OPENCL + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G24P0=y
        """


class TestRockchipMaliBifrostG52G13p0(TestRockchipMaliBase):
    __test__ = True
    platform = "dummy-gbm"
    module = "bifrost_kbase"
    cpu = "max"
    kmscube = True
    # Only offscreen, whatever the window systems
    config = AARCH64_CONFIG + WAYLAND + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G13P0=y
        """


class TestRockchipMaliBifrostG52G2p0(TestRockchipMaliBase):
    __test__ = True
    platform = "dummy-gbm"
    module = "bifrost_kbase"
    cpu = "max"
    kmscube = True
    config = AARCH64_CONFIG + OFFSCREEN + NO_OPENCL + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G2P0=y
        """


class TestRockchipMaliBifrostG52G2p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "gbm"
    module = "bifrost_kbase"
    arch = "armv8"
    kmscube = True
    config = ARMV8_CONFIG + GBM + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_G2P0=y
        """


class TestRockchipMaliBifrostG52R25p0(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland"
    module = "bifrost_kbase"
    cpu = "max"
    kmscube = True
    config = AARCH64_CONFIG + WAYLAND + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52=y
        BR2_PACKAGE_ROCKCHIP_MALI_BIFROST_G52_R25P0=y
        """


# Valhall

class TestRockchipMaliValhallG310(TestRockchipMaliBase):
    __test__ = True
    platform = "dummy-wayland-gbm"
    module = "valhall_kbase"
    cpu = "max"
    kmscube = True
    vulkan = True
    config = AARCH64_CONFIG + OFFSCREEN_WAYLAND + KMSCUBE + VULKAN + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G310=y
        """


class TestRockchipMaliValhallG310Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "x11-gbm"
    module = "valhall_kbase"
    arch = "armv8"
    kmscube = True
    config = ARMV8_CONFIG + X11 + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G310=y
        """


class TestRockchipMaliValhallG610G24p0(TestRockchipMaliBase):
    __test__ = True
    platform = "wayland-gbm"
    module = "valhall_kbase"
    cpu = "max"
    kmscube = True
    vulkan = True
    config = AARCH64_CONFIG + WAYLAND + KMSCUBE + VULKAN + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610=y
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610_G24P0=y
        """


class TestRockchipMaliValhallG610G24p0Arm(TestRockchipMaliBase):
    __test__ = True
    platform = "dummy-gbm"
    module = "valhall_kbase"
    arch = "armv8"
    kmscube = True
    config = ARMV8_CONFIG + OFFSCREEN + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610=y
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610_G24P0=y
        """


class TestRockchipMaliValhallG610G6p0(TestRockchipMaliBase):
    __test__ = True
    platform = "x11"
    module = "valhall_kbase"
    cpu = "max"
    kmscube = True
    config = AARCH64_CONFIG + X11 + KMSCUBE + \
        """
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610=y
        BR2_PACKAGE_ROCKCHIP_MALI_VALHALL_G610_G6P0=y
        """
