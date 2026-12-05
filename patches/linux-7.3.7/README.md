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
