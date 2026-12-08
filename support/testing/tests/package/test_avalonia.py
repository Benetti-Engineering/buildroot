import time

import infra
from tests.package.test_dotnet_runtime import (
    TestDotnetRuntimeAarch64,
    TestDotnetRuntimeArm,
    TestDotnetRuntimeLoongarch64,
    TestDotnetRuntimeRiscv64,
    TestDotnetRuntimeX8664,
)


class AvaloniaBase:
    br2_external = [
        infra.filepath("tests/package/br2-external/dotnet-runtime"),
        infra.filepath("tests/package/br2-external/avalonia"),
    ]
    # The default input backend of Avalonia.LinuxFramebuffer uses
    # libinput, that needs udev.
    config = \
        """
        BR2_ROOTFS_DEVICE_CREATION_DYNAMIC_EUDEV=y
        BR2_PACKAGE_LIBINPUT=y
        BR2_PACKAGE_AVALONIA=y
        BR2_PACKAGE_AVALONIA_HELLO=y
        """
    # DRM driver of the virtio GPU, with its framebuffer emulation, and
    # virtio input devices, for the kernels built by the tests
    linux_fragment = infra.filepath("tests/package/test_avalonia/linux.fragment")
    kernel_config = \
        f"""
        BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES="{linux_fragment}"
        """
    # A display, a keyboard and a pointer, like a real device: libinput
    # needs input devices.
    emulator_options = ["-device", "virtio-gpu-pci",
                        "-device", "virtio-keyboard-pci",
                        "-device", "virtio-tablet-pci"]
    # The KMS/DRM output of Avalonia.LinuxFramebuffer renders with
    # OpenGL ES, on GBM and EGL: use the software renderer of Mesa3D,
    # that works on all the display controllers.
    drm_config = \
        """
        BR2_PACKAGE_MESA3D=y
        BR2_PACKAGE_MESA3D_GALLIUM_DRIVER_SOFTPIPE=y
        BR2_PACKAGE_MESA3D_OPENGL_EGL=y
        BR2_PACKAGE_MESA3D_OPENGL_ES=y
        """
    # Use the KMS/DRM output instead of the framebuffer one
    drm = False

    def check_avalonia(self):
        self.login()
        libc = "musl-" if "_MUSL" in self.config else ""

        out, ret = self.emulator.run("cat /sys/class/graphics/fb0/bits_per_pixel "
                                     "/sys/class/graphics/fb0/virtual_size")
        self.assertEqual(ret, 0)
        bpp = int(out[0])
        width, height = out[1].split(",")

        # The application draws on the screen until it is killed. Its
        # error output is apart: Mesa3D reports that it falls back to
        # its software renderer.
        drm = " --drm" if self.drm else ""
        self.assertRunOk(f"dotnet /opt/avalonia-hello/avalonia-hello.dll{drm} "
                         "> /tmp/avalonia.log 2> /tmp/avalonia.err &")
        for attempt in range(60):
            _, ret = self.emulator.run("grep -q rendered /tmp/avalonia.log")
            if ret == 0:
                break
            time.sleep(2 * self.timeout_multiplier)
        self.emulator.run("cat /tmp/avalonia.err")
        out, ret = self.emulator.run("cat /tmp/avalonia.log")
        self.assertEqual(out, ([
            # Rendered on the screen with OpenGL ES, by Mesa3D
            "Backend: OpenGLES 3.0 softpipe",
            # Background color, read back from the GPU
            "Screen: 2050a0",
        ] if self.drm else [
            "Backend: software",
        ]) + [
            # Text layout and shaping with the Inter font
            "Text: True",
            # Background color, rendered off-screen with Skia
            "Pixel: 2050a0 Bgra8888",
            f"Avalonia 12.2.1.0 rendered {width}x{height} on "
            f"linux-{libc}{self.rid_arch}",
        ])

        if not self.drm:
            self.check_framebuffer(bpp, width)

        self.assertRunOk("killall dotnet")

    def check_framebuffer(self, bpp, width):
        # The background color must be on the framebuffer: XRGB8888 or
        # RGB565, little endian. The pixel at the top right corner is
        # read, as the mouse pointer is drawn at the top left one.
        out, ret = self.emulator.run(f"dd if=/dev/fb0 bs={bpp // 8} "
                                     f"skip={int(width) - 1} count=1 "
                                     "2>/dev/null | od -An -tx1")
        self.assertEqual(ret, 0)
        pixel = out[0].split()
        if bpp == 32:
            self.assertEqual(pixel[:3], ["a0", "50", "20"])
        else:
            # Skia rounds 0xa0 to 19 (not 20) on 5 bits
            self.assertEqual(bpp, 16)
            self.assertEqual(pixel[:2], ["93", "22"])


class TestAvaloniaArm(AvaloniaBase, TestDotnetRuntimeArm):
    # The Versatile Express of the builtin kernel has a PL111 display
    # controller, and PS/2 keyboard and mouse. The root filesystem
    # doesn't fit in 512 MB: use the maximum of the Versatile Express.
    emulator_options = ["-m", "1G"]


class TestAvaloniaAarch64(AvaloniaBase, TestDotnetRuntimeAarch64):
    pass


class TestAvaloniaX8664(AvaloniaBase, TestDotnetRuntimeX8664):
    # Only the virtio GPU, without the standard VGA
    emulator_options = ["-vga", "none"] + AvaloniaBase.emulator_options


class TestAvaloniaRiscv64(AvaloniaBase, TestDotnetRuntimeRiscv64):
    pass


class TestAvaloniaLoongarch64(AvaloniaBase, TestDotnetRuntimeLoongarch64):
    # The kernel also needs the configuration fragment of the .NET
    # runtime test
    kernel_config = \
        f"""
        BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES="{TestDotnetRuntimeLoongarch64.linux_fragment} {AvaloniaBase.linux_fragment}"
        """


class TestAvaloniaBinArmGlibc(TestAvaloniaArm):
    config = TestDotnetRuntimeArm.config + \
        AvaloniaBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaBinAarch64Glibc(TestAvaloniaAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaBinAarch64Musl(TestAvaloniaAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaBinX8664Glibc(TestAvaloniaX8664):
    config = TestDotnetRuntimeX8664.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaBinX8664Musl(TestAvaloniaX8664):
    config = TestDotnetRuntimeX8664.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcArmGlibc(TestAvaloniaArm):
    config = TestDotnetRuntimeArm.config + \
        AvaloniaBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcAarch64Glibc(TestAvaloniaAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcAarch64Musl(TestAvaloniaAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcX8664Glibc(TestAvaloniaX8664):
    config = TestDotnetRuntimeX8664.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcX8664Musl(TestAvaloniaX8664):
    config = TestDotnetRuntimeX8664.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcRiscv64Glibc(TestAvaloniaRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcRiscv64Musl(TestAvaloniaRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcLoongarch64Glibc(TestAvaloniaLoongarch64):
    config = TestDotnetRuntimeLoongarch64.base_config + \
        AvaloniaBase.config + \
        TestAvaloniaLoongarch64.kernel_config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_GLIBC=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaSrcLoongarch64Musl(TestAvaloniaLoongarch64):
    config = TestDotnetRuntimeLoongarch64.base_config + \
        AvaloniaBase.config + \
        TestAvaloniaLoongarch64.kernel_config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_MUSL=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# Avalonia built from source (avalonia-src). The managed assemblies are
# the same for all the architectures: they are tested on ARM, on which
# the pre-built Avalonia doesn't work with musl, with both variants of
# the .NET runtime, on aarch64, and on the architectures that only have
# the .NET runtime built from source.
class TestAvaloniaFromSrcBinArmGlibc(TestAvaloniaArm):
    config = TestDotnetRuntimeArm.config + \
        AvaloniaBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaFromSrcBinArmMusl(TestAvaloniaArm):
    config = TestDotnetRuntimeArm.config + \
        AvaloniaBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaFromSrcBinAarch64Glibc(TestAvaloniaAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaFromSrcSrcArmMusl(TestAvaloniaArm):
    config = TestDotnetRuntimeArm.config + \
        AvaloniaBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaFromSrcSrcRiscv64Glibc(TestAvaloniaRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaFromSrcSrcRiscv64Musl(TestAvaloniaRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaFromSrcSrcLoongarch64Glibc(TestAvaloniaLoongarch64):
    config = TestDotnetRuntimeLoongarch64.base_config + \
        AvaloniaBase.config + \
        TestAvaloniaLoongarch64.kernel_config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_GLIBC=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# gitlab-runner: large
class TestAvaloniaFromSrcSrcLoongarch64Musl(TestAvaloniaLoongarch64):
    config = TestDotnetRuntimeLoongarch64.base_config + \
        AvaloniaBase.config + \
        TestAvaloniaLoongarch64.kernel_config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_MUSL=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_AVALONIA_SRC=y
        """

    def test_run(self):
        self.check_avalonia()


# KMS/DRM output, rendered with OpenGL ES (Mesa3D softpipe): the
# rendering path doesn't depend on the architecture, so it is tested on
# 32-bit ARM with musl (pl111 display controller, Avalonia built from
# source) and on aarch64 with glibc (virtio GPU, pre-built Avalonia).
class TestAvaloniaDrmArmMusl(TestAvaloniaArm):
    drm = True
    config = TestDotnetRuntimeArm.config + \
        AvaloniaBase.config + \
        AvaloniaBase.drm_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()


class TestAvaloniaDrmAarch64Glibc(TestAvaloniaAarch64):
    drm = True
    config = TestDotnetRuntimeAarch64.config + \
        AvaloniaBase.config + \
        AvaloniaBase.drm_config + \
        AvaloniaBase.kernel_config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_avalonia()
