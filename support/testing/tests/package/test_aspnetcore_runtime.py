import time

import infra
from tests.package.test_dotnet_runtime import (
    TestDotnetRuntimeAarch64,
    TestDotnetRuntimeArm,
    TestDotnetRuntimeLoongarch64,
    TestDotnetRuntimeRiscv64,
    TestDotnetRuntimeX8664,
)


class AspnetcoreRuntimeBase:
    br2_external = [
        infra.filepath("tests/package/br2-external/dotnet-runtime"),
        infra.filepath("tests/package/br2-external/aspnetcore-runtime"),
    ]
    config = \
        """
        BR2_PACKAGE_ASPNETCORE_RUNTIME=y
        BR2_PACKAGE_ASPNETCORE_HELLO=y
        """

    def check_aspnetcore(self, version):
        self.check_runtime(version)

        out, ret = self.emulator.run("dotnet --list-runtimes", timeout=60)
        self.assertEqual(ret, 0)
        self.assertIn(f"Microsoft.AspNetCore.App {version} "
                      "[/usr/share/dotnet/shared/Microsoft.AspNetCore.App]",
                      out)

        # Run a web application built with the .NET SDK
        url = "http://127.0.0.1:5000"
        self.assertRunOk("cd /opt/aspnetcore-hello")
        self.assertRunOk(f"dotnet aspnetcore-hello.dll --urls {url} "
                         "> /tmp/hello.log 2>&1 &")
        for attempt in range(60):
            out, ret = self.emulator.run(f"wget -q -O - {url}/", timeout=60)
            if ret == 0:
                break
            time.sleep(2 * self.timeout_multiplier)
        else:
            self.emulator.run("cat /tmp/hello.log")
            self.fail("The web application did not start")
        self.assertEqual(out, ["Hello from ASP.NET Core"])

        # Routing, parameters binding and JSON serialization
        out, ret = self.emulator.run(f"wget -q -O - {url}/add/2/40", timeout=60)
        self.assertEqual(ret, 0)
        self.assertEqual(out, ['{"sum":42}'])

        # The application must use the installed runtimes
        out, ret = self.emulator.run(f"wget -q -O - {url}/version", timeout=60)
        self.assertEqual(ret, 0)
        self.assertEqual(out, [
            f"{version} .NET {version} /usr/share/dotnet/shared/"
            f"Microsoft.AspNetCore.App/{version}/Microsoft.AspNetCore.dll"])


class TestAspnetcoreRuntimeBinArmGlibc(AspnetcoreRuntimeBase, TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


class TestAspnetcoreRuntimeBinArmMusl(AspnetcoreRuntimeBase, TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


class TestAspnetcoreRuntimeBinAarch64Glibc(AspnetcoreRuntimeBase, TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


class TestAspnetcoreRuntimeBinAarch64Musl(AspnetcoreRuntimeBase, TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


class TestAspnetcoreRuntimeBinX8664Glibc(AspnetcoreRuntimeBase, TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


class TestAspnetcoreRuntimeBinX8664Musl(AspnetcoreRuntimeBase, TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_MUSL_STABLE=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcArmGlibc(AspnetcoreRuntimeBase, TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcArmMusl(AspnetcoreRuntimeBase, TestDotnetRuntimeArm):
    config = TestDotnetRuntimeArm.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_ARMV7_EABIHF_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcAarch64Glibc(AspnetcoreRuntimeBase, TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcAarch64Musl(AspnetcoreRuntimeBase, TestDotnetRuntimeAarch64):
    config = TestDotnetRuntimeAarch64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_AARCH64_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcX8664Glibc(AspnetcoreRuntimeBase, TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcX8664Musl(AspnetcoreRuntimeBase, TestDotnetRuntimeX8664):
    config = TestDotnetRuntimeX8664.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_64_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcRiscv64Glibc(AspnetcoreRuntimeBase, TestDotnetRuntimeRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_GLIBC_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcRiscv64Musl(AspnetcoreRuntimeBase, TestDotnetRuntimeRiscv64):
    config = TestDotnetRuntimeRiscv64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_RISCV64_LP64D_MUSL_STABLE=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcLoongarch64Glibc(AspnetcoreRuntimeBase, TestDotnetRuntimeLoongarch64):
    config = TestDotnetRuntimeLoongarch64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_GLIBC=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")


# gitlab-runner: large
class TestAspnetcoreRuntimeSrcLoongarch64Musl(AspnetcoreRuntimeBase, TestDotnetRuntimeLoongarch64):
    config = TestDotnetRuntimeLoongarch64.config + \
        AspnetcoreRuntimeBase.config + \
        """
        BR2_TOOLCHAIN_BUILDROOT_MUSL=y
        BR2_PACKAGE_DOTNET_RUNTIME_SRC=y
        BR2_PACKAGE_ASPNETCORE_RUNTIME_SRC=y
        """

    def test_run(self):
        self.check_aspnetcore("11.0.1")
