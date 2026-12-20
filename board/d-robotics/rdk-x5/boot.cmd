# Run by the vendor U-Boot in the SPI NAND, to start the U-Boot built by
# Buildroot: u-boot.bin has the header of an arm64 Linux image.
load ${devtype} ${devnum}:${distro_bootpart} ${kernel_addr_r} ${prefix}u-boot.bin
booti ${kernel_addr_r} - ${fdtcontroladdr}
