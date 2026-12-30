# Defaults for when the script is started by hand
test -n "${devtype}" || setenv devtype mmc
test -n "${devnum}" || setenv devnum 0
test -n "${distro_bootpart}" || setenv distro_bootpart 1
test -n "${kernel_addr_r}" || setenv kernel_addr_r 0x40080000
test -n "${fdt_addr_r}" || setenv fdt_addr_r 0x4fa00000

load ${devtype} ${devnum}:${distro_bootpart} ${kernel_addr_r} Image
load ${devtype} ${devnum}:${distro_bootpart} ${fdt_addr_r} sun55i-t536-myir-myd-lt536.dtb

# Keep Linux out of the memory of Allwinner's TF-A and OP-TEE
fdt addr ${fdt_addr_r}
fdt resize 8192
fdt mknode / reserved-memory
fdt set /reserved-memory "#address-cells" <2>
fdt set /reserved-memory "#size-cells" <2>
fdt set /reserved-memory ranges
fdt mknode /reserved-memory bl31@48000000
fdt set /reserved-memory/bl31@48000000 reg <0x0 0x48000000 0x0 0x400000>
fdt set /reserved-memory/bl31@48000000 no-map
fdt mknode /reserved-memory optee@48600000
fdt set /reserved-memory/optee@48600000 reg <0x0 0x48600000 0x0 0x100000>
fdt set /reserved-memory/optee@48600000 no-map

setenv bootargs console=ttyS0,115200 earlycon
booti ${kernel_addr_r} - ${fdt_addr_r}
