#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-mic-spectrum.py - where in frequency a quiet recording's noise sits.
#
# For the microphone hiss rundown (Roadmap, K16 m). It reads a 16-bit WAV
# file, leaves out the first second (start-up sounds), and prints for each
# channel the level in a set of frequency bands, in dB below full scale, so
# two recordings (say with the high-pass corner at 4, 75 and 150 Hz, or raw
# against the voice microphone) can be compared by where their noise lies:
# rumble below 150 Hz, the speech band, or hiss above 3.4 kHz.
#
# Authors: Störm (spoorun), including assistance from Claude.
#
# Plain Python, no extra packages. It only reads the file it is given.
#
# Usage:
#   pdx245-mic-spectrum.py FILE.wav [--from SECONDS] [--for SECONDS]
#   pdx245-mic-spectrum.py --selftest

import cmath
import math
import struct
import sys
import wave

N = 8192
BANDS = ((0, 20), (20, 75), (75, 150), (150, 300), (300, 1000), (1000, 3400),
         (3400, 8000), (8000, 16000), (16000, 24000))


def fft(x):
    n = len(x)
    j = 0
    x = list(x)
    for i in range(1, n):
        bit = n >> 1
        while j & bit:
            j ^= bit
            bit >>= 1
        j ^= bit
        if i < j:
            x[i], x[j] = x[j], x[i]
    length = 2
    while length <= n:
        w_len = cmath.exp(-2j * math.pi / length)
        half = length >> 1
        for start in range(0, n, length):
            w = 1.0
            for k in range(start, start + half):
                u = x[k]
                v = x[k + half] * w
                x[k] = u + v
                x[k + half] = u - v
                w *= w_len
        length <<= 1
    return x


def band_levels(samples, rate):
    """samples: floats in -1..1. Returns (overall dB, [band dB]) by Welch's
    method with a Hann window, half-overlapped frames of N samples."""
    window = [0.5 - 0.5 * math.cos(2 * math.pi * i / N) for i in range(N)]
    wsum = sum(w * w for w in window)
    power = [0.0] * (N // 2 + 1)
    frames = 0
    for start in range(0, len(samples) - N + 1, N // 2):
        frame = samples[start:start + N]
        mean = sum(frame) / N
        spec = fft([(s - mean) * w for s, w in zip(frame, window)])
        for k in range(N // 2 + 1):
            p = (spec[k].real ** 2 + spec[k].imag ** 2) / wsum / N
            power[k] += p if k in (0, N // 2) else 2 * p
        frames += 1
    if not frames:
        raise ValueError("too short: %d samples, %d needed" % (len(samples), N))
    power = [p / frames for p in power]

    def db(p):
        # Power relative to a full-scale sine, whose mean square is 0.5.
        return 10 * math.log10(p / 0.5) if p > 0 else -200.0

    out = []
    for lo, hi in BANDS:
        if lo >= rate / 2:
            out.append(None)
            continue
        k0 = int(math.ceil(lo * N / rate))
        k1 = min(int(math.ceil(hi * N / rate)), N // 2 + 1)
        out.append(db(sum(power[k0:k1])))
    return db(sum(power)), out


def read_wav(path, start_s, length_s):
    with wave.open(path, "rb") as w:
        if w.getsampwidth() != 2:
            raise ValueError("only 16-bit files (this one: %d bytes a sample)"
                             % w.getsampwidth())
        rate, ch = w.getframerate(), w.getnchannels()
        w.setpos(min(int(start_s * rate), w.getnframes()))
        raw = w.readframes(int(length_s * rate))
    vals = struct.unpack("<%dh" % (len(raw) // 2), raw)
    return rate, [[v / 32768.0 for v in vals[c::ch]] for c in range(ch)]


def report(path, start_s, length_s):
    rate, chans = read_wav(path, start_s, length_s)
    print("%s: %d Hz, %d channel(s), %.1f s read from %.1f s"
          % (path, rate, len(chans), len(chans[0]) / rate, start_s))
    head = "  band (Hz)      " + "".join("  ch%d (dB)" % (i + 1)
                                        for i in range(len(chans)))
    print(head)
    res = [band_levels(c, rate) for c in chans]
    for b, (lo, hi) in enumerate(BANDS):
        if res[0][1][b] is None:
            continue
        print("  %5d to %5d " % (lo, hi)
              + "".join("  %8.1f" % r[1][b] for r in res))
    print("  all            " + "".join("  %8.1f" % r[0] for r in res))


def selftest():
    rate = 48000
    n = rate * 2
    # 50 Hz at -20 dB and 5 kHz at -40 dB (below a full-scale sine).
    a1, a2 = 10 ** (-20 / 20), 10 ** (-40 / 20)
    x = [a1 * math.sin(2 * math.pi * 50 * i / rate)
         + a2 * math.sin(2 * math.pi * 5000 * i / rate) for i in range(n)]
    overall, bands = band_levels(x, rate)
    assert abs(bands[1] - (-20)) < 0.5, bands
    assert abs(bands[6] - (-40)) < 0.5, bands
    assert bands[4] < -90 and bands[5] < -90, bands
    assert abs(overall - (-19.96)) < 0.5, overall
    print("selftest passed: 50 Hz at %.1f dB, 5 kHz at %.1f dB, empty bands "
          "below -90 dB" % (bands[1], bands[6]))


def main(argv):
    if "--selftest" in argv:
        selftest()
        return 0
    files = [a for a in argv if not a.startswith("--")]
    start_s, length_s = 1.0, 4.0
    if "--from" in argv:
        start_s = float(argv[argv.index("--from") + 1])
        files.remove(argv[argv.index("--from") + 1])
    if "--for" in argv:
        length_s = float(argv[argv.index("--for") + 1])
        files.remove(argv[argv.index("--for") + 1])
    if not files:
        print(__doc__ or "usage: pdx245-mic-spectrum.py FILE.wav")
        return 1
    for path in files:
        try:
            report(path, start_s, length_s)
        except (OSError, ValueError, wave.Error) as err:
            print("%s: %s" % (path, err))
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
