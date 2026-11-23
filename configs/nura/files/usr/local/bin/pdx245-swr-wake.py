#!/usr/bin/python3
# Sony Xperia 1 VI: mark main pin 166 wake-capable (bit 7 at 0xf1a6008)
# so that plugging in headphones wakes the sleeping sound bus.
import mmap, os, struct
f = os.open('/dev/mem', os.O_RDWR | os.O_SYNC)
m = mmap.mmap(f, 4096, mmap.MAP_SHARED, mmap.PROT_READ | mmap.PROT_WRITE, offset=0xf1a6000)
v = struct.unpack('<I', m[8:12])[0]
m[8:12] = struct.pack('<I', v | 0x80)
print(hex(v), '->', hex(struct.unpack('<I', m[8:12])[0]))
