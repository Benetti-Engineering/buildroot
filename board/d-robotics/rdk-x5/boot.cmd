# The factory U-Boot treats the second U-Boot as an arm64 Linux image.
if load ${devtype} ${devnum}:${distro_bootpart} ${kernel_addr_r} ${prefix}u-boot.bin; then
	if load ${devtype} ${devnum}:${distro_bootpart} ${fdt_addr_r} ${prefix}x5-rdk-x5.dtb; then
		booti ${kernel_addr_r} - ${fdt_addr_r}
	fi
fi
