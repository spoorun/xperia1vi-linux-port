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

## K16 (9 December 2026)

Fourteen more patches, moved here from `patches/k16-drafts/k16-image/`
under their draft numbers on Störm's decision of 9 December 2026, 11:47:
0075, 0076, 0077, 0083, 0084 and 0086 to 0094; 98 in all. What each does
and why: `patches/k16-drafts/README.md`, `docs/k16-rundown.md` and
`docs/blockers-rundown.md`. They were exported from a branch built for
this set, so their context lines fit without the drafts left for later
(0074, 0078 to 0082, 0085).

Checked here on 9 December 2026: the 98 files, applied in `series` order
with `patch -Np1 -F0` to plain v7.3.7 (archive checksum as in the kernel
package), give exactly that branch's tree (tree hash 3bdf3e646bad); the
device tree they give is 146,990 bytes, SHA-256
634575a06a3ffc3b8190c1f7cdef37c61f52392e85d736474ad40b85d71d5a9a (K15a's
figure reproduced in the same build); resolved under one compiler, the
settings differ from K15a's in the release name alone. The kernel
package's prepare() and its settings check ran here against them
("98 patches applied", "settings against K15a's: 2 differing lines, 0 of
them not expected"). No whole kernel built yet; nothing run on the phone.
