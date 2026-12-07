# The K15 build set: Linux 7.3.7 with the port's series

Authors of this note: Störm (spoorun), including assistance from Claude,
5 December 2026.

The 76 patches kernel K15 is built from, exported from the work branch on
Linux 7.3.7 (the base Störm agreed on 5 December 2026). They are the
series of `patches/linux-7.3.5/` without 0001-10 (7.3.7 carries mainline's
own form of it), moved onto 7.3.7, followed by the seventeen patches of
`patches/k15-drafts/` (0049 to 0065) under the same numbers.

- `series` lists them in the order they apply.
- `SHA256SUMS` holds each file's checksum; the kernel package
  (`packages/arch/linux-pdx245/`) checks it before applying them.
- Applied in that order to plain v7.3.7, the files give exactly the tree
  of the work branch (checked by tree hash, a2b77c3dc198, on 5 December
  2026). No kernel has been built from them yet, and none has run on the
  phone.

0001-09 is still in the set: 0029 is written on top of it (agreed
5 December 2026; it goes with the panel work).

## K15a (7 December 2026)

Seven more patches, 0066 to 0072, moved here from `patches/k15a-drafts/`:
83 in all. All seven change the device tree only. Applied after the 76 to
plain v7.3.7 they give a device tree of 146,396 bytes, SHA-256
1d17a7832117105d86ee91f04c7cd7cfe43fd5ab2279b1607b4f2c6fcdc8b34a (K15's:
146,047 bytes, d4c3d0cc...8f4c, reproduced in the same build). What each
does and why: `docs/k15a-rundown.md`. The kernel package checks the
device tree against that figure. Not yet built on the laptop or run on
the phone.

0073 (7 December 2026, 01:30) gives K15a a release name of its own,
7.3.7-sm8650-k15a, so its modules never mix with K15's: 84 in all. The
device tree figure above is unchanged by it.
