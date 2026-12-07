import os

import infra
import infra.basetest


class TestDotnetRuntimeBase(infra.basetest.BRTest):
    br2_external = [infra.filepath("tests/package/br2-external/dotnet-runtime")]
    config = \
        """
        BR2_PACKAGE_DOTNET_RUNTIME=y
        BR2_PACKAGE_DOTNET_RUNTIME_ICU=y
        BR2_PACKAGE_DOTNET_RUNTIME_OPENSSL=y
        BR2_PACKAGE_DOTNET_RUNTIME_KRB5=y
        BR2_PACKAGE_DOTNET_HELLO=y
        BR2_TARGET_ROOTFS_CPIO=y
        # BR2_TARGET_ROOTFS_TAR is not set
        """

    # Additional options for the emulator, for the tests based on
    # these classes
    emulator_options = []

    bootlin_config = \
        """
        BR2_TOOLCHAIN_EXTERNAL=y
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y
        """

    def check_runtime(self, version):
        self.login()

        # The dotnet host must be in the PATH, and must find the
        # runtime in its default location, without any environment
        # variable or /etc/dotnet/install_location file.
        out, ret = self.emulator.run("dotnet --list-runtimes", timeout=60)
        self.assertEqual(ret, 0)
        self.assertIn(f"Microsoft.NETCore.App {version} "
                      "[/usr/share/dotnet/shared/Microsoft.NETCore.App]",
                      out)
        self.assertRunOk("test ! -e /etc/dotnet/install_location")

        # createdump and the debugger libraries are only installed
        # with BR2_ENABLE_RUNTIME_DEBUG, and the LTTng tracing provider
        # with the LTTng option.
        fw = f"/usr/share/dotnet/shared/Microsoft.NETCore.App/{version}"
        for f in ["createdump", "libmscordaccore.so", "libmscordbi.so"]:
            self.assertRunOk(f"test ! -e {fw}/{f}")
        lttng = "" if "_RUNTIME_LTTNG=y" in self.config else "! "
        self.assertRunOk(f"test {lttng}-e {fw}/libcoreclrtraceptprovider.so")

        # The host must report the RID of the target, including the C
        # library, that it uses to find the native assets of the
        # applications.
        libc = "musl-" if "_MUSL" in self.config else ""
        out, ret = self.emulator.run("dotnet --info", timeout=60)
        self.assertEqual(ret, 0)
        rids = [line.split()[1] for line in out
                if line.strip().startswith("RID:")]
        self.assertEqual(rids, [f"linux-{libc}{self.rid_arch}"])

        # The libraries loaded at runtime by the runtime must be
        # installed.
        self.assertRunOk("ls /usr/lib/libicuuc.so.* /usr/lib/libicui18n.so.*")
        self.assertRunOk("ls /usr/lib/libssl.so.* /usr/lib/libcrypto.so.*")
        self.assertRunOk("ls /usr/lib/libgssapi_krb5.so.2")

        # Run an application built with the .NET SDK, that uses the
        # JIT, the GC, threads, P/Invoke, ICU and OpenSSL.
        out, ret = self.emulator.run("dotnet /opt/dotnet-hello/dotnet-hello.dll",
                                     timeout=120)
        self.assertEqual(ret, 0)
        self.assertEqual(out, [
            f"Hello from .NET {version} on linux-{libc}{self.rid_arch}",
            "getpid: OK",
            "GC: OK",
            "Threads: 23999980",
            "ICU: 1.234.567,89 dicembre",
            "SHA256: e9dc6df8a582eb46f15a2b2384e428d1"
            "060411de8f7b62758d34967f1eb47c9b",
        ])


class TestDotnetRuntimeArm(TestDotnetRuntimeBase):
    rid_arch = "arm"

    # The .NET runtime needs ARMv7-A with the hard-float ABI on ARM,
    # so infra.basetest.BASIC_TOOLCHAIN_CONFIG can't be used.
    config = TestDotnetRuntimeBase.config + \
        TestDotnetRuntimeBase.bootlin_config + \
        """
        BR2_arm=y
        BR2_cortex_a9=y
        BR2_ARM_ENABLE_NEON=y
        BR2_ARM_ENABLE_VFP=y
        BR2_TARGET_GENERIC_GETTY_PORT="ttyAMA0"
        """

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        self.emulator.boot(arch="armv7",
                           kernel="builtin",
                           options=["-m", "512M", "-initrd", img] + self.emulator_options)
        self.emulator.login()


class TestDotnetRuntimeAarch64(TestDotnetRuntimeBase):
    rid_arch = "arm64"

    config = TestDotnetRuntimeBase.config + \
        TestDotnetRuntimeBase.bootlin_config + \
        """
        BR2_aarch64=y
        BR2_TARGET_GENERIC_GETTY_PORT="ttyAMA0"
        BR2_LINUX_KERNEL=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
        BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG=y
        BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE="board/qemu/aarch64-virt/linux.config"
        BR2_LINUX_KERNEL_NEEDS_HOST_OPENSSL=y
        """

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        kernel = os.path.join(self.builddir, "images", "Image")
        self.emulator.boot(arch="aarch64",
                           kernel=kernel,
                           kernel_cmdline=["console=ttyAMA0"],
                           options=["-M", "virt", "-cpu", "cortex-a57",
                                    "-m", "1G", "-initrd", img] + self.emulator_options)
        self.emulator.login()


class TestDotnetRuntimeX8664(TestDotnetRuntimeBase):
    rid_arch = "x64"

    config = TestDotnetRuntimeBase.config + \
        TestDotnetRuntimeBase.bootlin_config + \
        """
        BR2_x86_64=y
        BR2_x86_corei7=y
        BR2_TARGET_GENERIC_GETTY_PORT="ttyS0"
        BR2_LINUX_KERNEL=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
        BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG=y
        BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE="board/qemu/x86_64/linux.config"
        BR2_LINUX_KERNEL_NEEDS_HOST_LIBELF=y
        """

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        kernel = os.path.join(self.builddir, "images", "bzImage")
        self.emulator.boot(arch="x86_64",
                           kernel=kernel,
                           kernel_cmdline=["console=ttyS0"],
                           # A CPU with AVX2 and without AVX-512, like many
                           # real ones: the runtime has code paths for both.
                           options=["-cpu", "Haswell",
                                    "-m", "1G", "-initrd", img] + self.emulator_options)
        self.emulator.login()


class TestDotnetRuntimeRiscv64(TestDotnetRuntimeBase):
    rid_arch = "riscv64"

    # The .NET runtime needs RV64GC. There is no system QEMU for this
    # architecture in the reference Docker image.
    config = TestDotnetRuntimeBase.config + \
        TestDotnetRuntimeBase.bootlin_config + \
        """
        BR2_riscv=y
        BR2_RISCV_ISA_RVC=y
        BR2_TARGET_GENERIC_GETTY_PORT="ttyS0"
        BR2_LINUX_KERNEL=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
        BR2_LINUX_KERNEL_USE_ARCH_DEFAULT_CONFIG=y
        BR2_TARGET_OPENSBI=y
        BR2_TARGET_OPENSBI_CUSTOM_VERSION=y
        BR2_TARGET_OPENSBI_CUSTOM_VERSION_VALUE="1.6"
        BR2_TARGET_OPENSBI_PLAT="generic"
        BR2_PACKAGE_HOST_QEMU=y
        BR2_PACKAGE_HOST_QEMU_SYSTEM_MODE=y
        """

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        kernel = os.path.join(self.builddir, "images", "Image")
        bios = os.path.join(self.builddir, "images", "fw_jump.bin")
        self.emulator.boot(arch="riscv64",
                           kernel=kernel,
                           kernel_cmdline=["console=ttyS0"],
                           options=["-M", "virt", "-bios", bios,
                                    "-m", "1G", "-initrd", img] + self.emulator_options)
        self.emulator.login()


class TestDotnetRuntimeLoongarch64(TestDotnetRuntimeBase):
    rid_arch = "loongarch64"

    # There is neither a Bootlin toolchain nor a system QEMU in the
    # reference Docker image for this architecture.
    base_config = TestDotnetRuntimeBase.config + \
        """
        BR2_loongarch64=y
        BR2_TOOLCHAIN_BUILDROOT_CXX=y
        BR2_PACKAGE_HOST_LINUX_HEADERS_CUSTOM_6_18=y
        BR2_TARGET_GENERIC_GETTY_PORT="ttyS0"
        BR2_LINUX_KERNEL=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION=y
        BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="6.18.21"
        BR2_LINUX_KERNEL_USE_ARCH_DEFAULT_CONFIG=y
        BR2_LINUX_KERNEL_VMLINUX=y
        BR2_LINUX_KERNEL_NEEDS_HOST_OPENSSL=y
        BR2_LINUX_KERNEL_NEEDS_HOST_LIBELF=y
        BR2_PACKAGE_ZSTD=y
        BR2_PACKAGE_HOST_KMOD_ZSTD=y
        BR2_PACKAGE_HOST_QEMU=y
        BR2_PACKAGE_HOST_QEMU_SYSTEM_MODE=y
        """
    # Apart, for the tests that need more kernel configuration fragments
    linux_fragment = infra.filepath("tests/package/test_dotnet_runtime/linux-loongarch64.fragment")
    kernel_config = \
        f"""
        BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES="{linux_fragment}"
        """
    config = base_config + kernel_config

    def login(self):
        img = os.path.join(self.builddir, "images", "rootfs.cpio")
        kernel = os.path.join(self.builddir, "images", "vmlinux")
        self.emulator.boot(arch="loongarch64",
                           kernel=kernel,
                           kernel_cmdline=["console=ttyS0"],
                           options=["-M", "virt", "-m", "1G",
                                    "-initrd", img] + self.emulator_options)
        self.emulator.login()


class TestDotnetRuntimeBinArmGlibc(TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


class TestDotnetRuntimeBinArmMusl(TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


class TestDotnetRuntimeBinAarch64Glibc(TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


class TestDotnetRuntimeBinAarch64Musl(TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


class TestDotnetRuntimeBinX8664Glibc(TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


class TestDotnetRuntimeBinX8664Musl(TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcArmGlibc(TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcArmMusl(TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcAarch64Glibc(TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcAarch64Musl(TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcX8664Glibc(TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcX8664Musl(TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcRiscv64Glibc(TestDotnetRuntimeRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcRiscv64Musl(TestDotnetRuntimeRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcLoongarch64Glibc(TestDotnetRuntimeLoongarch64):
    config = TestDotnetRuntimeLoongarch64.config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_GLIBC=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")


# gitlab-runner: large
class TestDotnetRuntimeSrcLoongarch64Musl(TestDotnetRuntimeLoongarch64):
    config = TestDotnetRuntimeLoongarch64.config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_MUSL=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_DOTNET_RUNTIME_LTTNG=y
        """

    def test_run(self):
        self.check_runtime("11.0.1")
