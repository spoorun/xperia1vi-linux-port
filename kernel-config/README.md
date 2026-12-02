# Kernel settings of the port, as one file

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

`pdx245_defconfig` is the kernel settings file the patches in
`patches/linux-7.3.5/` produce (in the kernel tree:
`arch/arm64/configs/pdx245_defconfig`; 9,250 lines), as used for kernel
K14d on Linux 7.3.5. It is a copy for reading and comparing; the patches are
the source. The file began as the settings of the kernel package of
13 November 2026 (patch 0002) and was changed by patches 0014, 0023, 0025,
0026, 0027 and 0038.
